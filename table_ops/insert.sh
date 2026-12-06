#!/bin/bash

insert() {
    local table_name table_path column_count
    local column_name data_type value rest is_pk
    local record="" payload line
    local i

    local -a lines=()

    print_header "Insert Into Table"

    # 1. Check database connection
    if [[ -z "$CURRENT_DB_PATH" || ! -d "$CURRENT_DB_PATH" ]]; then
        print_error "No database is connected."
        return 1
    fi

    # 2. Get table name
    read -r -p "Enter table name: " table_name || return 1

    if ! is_valid_name "$table_name"; then
        print_error "Invalid table name."
        return 1
    fi

    # 3. Check table existence
    table_path="$CURRENT_DB_PATH/$table_name"

    if [[ ! -f "$table_path" ]]; then
        print_error "Table '$table_name' does not exist."
        return 1
    fi

    # 4. Read table metadata
    mapfile -t lines < "$table_path"

    if [[ "${lines[0]}" != "TABLE_NAME=$table_name" ]]; then
        print_error "Invalid table metadata."
        return 1
    fi

    column_count="${lines[1]#COLUMN_COUNT=}"

    if ! is_positive_integer "$column_count"; then
        print_error "Invalid column count."
        return 1
    fi

    if (( ${#lines[@]} < column_count + 2 )); then
        print_error "Incomplete table structure."
        return 1
    fi

    # 5. Collect values (ask again on the same column until valid)
    for ((i = 0; i < column_count; i++)); do
        line="${lines[i + 2]}"

        if [[ "$line" != *":"* ]]; then
            print_error "Invalid column definition."
            return 1
        fi

        column_name="${line%%:*}"
        rest="${line#*:}"              # TYPE  or  TYPE:PK  or  TYPE:
        data_type="${rest%%:*}"
        is_pk=0
        [[ "$rest" == *:PK ]] && is_pk=1

        while true; do
            if (( is_pk )); then
                read -r -p "Enter value for '$column_name' ($data_type) [PRIMARY KEY]: " value || return 1
            else
                read -r -p "Enter value for '$column_name' ($data_type): " value || return 1
            fi

            if (( is_pk )) && ! is_not_empty "$value"; then
                print_error "Primary key '$column_name' cannot be empty."
                continue
            fi

            if ! is_valid_value "$value" "$data_type"; then
                print_error "Invalid value for column '$column_name'."
                continue
            fi

            if (( is_pk )) && ! is_unique_pk "$table_path" "$((i + 1))" "$value"; then
                print_error "Duplicate primary key '$value'."
                continue
            fi

            break
        done

        if (( i > 0 )); then
            record+="|"
        fi

        record+="$value"
    done

    # 6. Write the record (and the DATA marker too if this is the first row)
    payload="$record"
    if [[ "${lines[column_count + 2]:-}" != "DATA" ]]; then
        payload=$'DATA\n'"$record"
    fi

    if printf '%s\n' "$payload" >> "$table_path"; then
        print_success "Record inserted successfully."
    else
        print_error "Failed to insert record."
        return 1
    fi
}