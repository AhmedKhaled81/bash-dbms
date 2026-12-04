
#!/bin/bash

insert() {
    local table_name
    local table_path
    local column_count
    local column_name
    local data_type
    local value
    local record=""
    local i
    local line

    print_header "Insert Into Table"

    # 1. Check database connection
    if [[ -z "$CURRENT_DB_PATH" || ! -d "$CURRENT_DB_PATH" ]]; then
        print_error "No database is connected."
        return 1
    fi

    # 2. Get table name
    read -r -p "Enter table name: " table_name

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
    local -a lines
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

    # 5. Collect values
    for ((i = 0; i < column_count; i++)); do

        line="${lines[i + 2]}"

        if [[ "$line" != *":"* ]]; then
            print_error "Invalid column definition."
            return 1
        fi

        column_name="${line%%:*}"
        data_type="${line#*:}"

        read -r -p "Enter value for '$column_name' ($data_type): " value

        if ! is_valid_value "$value" "$data_type"; then
            print_error "Invalid value for column '$column_name'."
            return 1
        fi

        if (( i > 0 )); then
            record+="|"
        fi

        record+="$value"
    done

    # 6. Ensure the data section exists
    if [[ "${lines[column_count + 2]:-}" != "DATA" ]]; then
        echo "DATA" >> "$table_path"
    fi

    # 7. Insert the record
    if printf '%s\n' "$record" >> "$table_path"; then
        print_success "Record inserted successfully."
    else
        print_error "Failed to insert record."
        return 1
    fi
}
