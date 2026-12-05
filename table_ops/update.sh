#!/bin/bash

update_data() {
    local table_name table_path column_count
    local data_index=-1 pk_index=-1
    local row_number column_number col_idx
    local current_row=0
    local column_name data_type new_value old_value
    local line rest record temp_file value
    local i j

    local -a lines=() columns=() types=() values=() rows=()

    print_header "Update Record"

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

    # 5. Extract column names, types and the PK position
    for ((i = 0; i < column_count; i++)); do
        line="${lines[i + 2]}"

        if [[ "$line" != *":"* ]]; then
            print_error "Invalid column definition."
            return 1
        fi

        rest="${line#*:}"                 # TYPE:PK  or  TYPE:
        columns+=("${line%%:*}")
        types+=("${rest%%:*}")

        if [[ "$rest" == *:PK ]]; then
            pk_index=$i
        fi
    done

    # 6. Find DATA section (a table with no rows has none)
    for ((i = column_count + 2; i < ${#lines[@]}; i++)); do
        if [[ "${lines[i]}" == "DATA" ]]; then
            data_index=$i
            break
        fi
    done

    if (( data_index == -1 )); then
        print_warning "No records available to update."
        return 0
    fi

    # 7. Display existing records
    echo
    printf "%-10s" "Row"

    for ((i = 0; i < column_count; i++)); do
        printf "%-20s" "${columns[i]}"
    done

    echo
    print_separator

    for ((i = data_index + 1; i < ${#lines[@]}; i++)); do
        line="${lines[i]}"
        [[ -n "$line" ]] || continue

        # The extra "|" keeps a trailing empty value from being dropped
        IFS='|' read -r -a values <<< "$line|"

        if (( ${#values[@]} != column_count )); then
            print_warning "Skipping malformed record."
            continue
        fi

        ((current_row++))
        rows[current_row]="$line"

        printf "%-10s" "$current_row"

        for value in "${values[@]}"; do
            printf "%-20s" "$value"
        done

        echo
    done

    if (( current_row == 0 )); then
        print_warning "No records available to update."
        return 0
    fi

    # 8. Choose record
    echo
    read -r -p "Enter record number to update: " row_number || return 1

    if ! is_positive_integer "$row_number"; then
        print_error "Invalid record number."
        return 1
    fi

    if (( row_number > current_row )); then
        print_error "Record number does not exist."
        return 1
    fi

    # 9. Choose column
    echo
    echo "Available columns:"

    for ((i = 0; i < column_count; i++)); do
        if (( i == pk_index )); then
            echo "$((i + 1))) ${columns[i]} (${types[i]}) [PRIMARY KEY]"
        else
            echo "$((i + 1))) ${columns[i]} (${types[i]})"
        fi
    done

    echo
    read -r -p "Enter column number to update: " column_number || return 1

    if ! is_positive_integer "$column_number"; then
        print_error "Invalid column number."
        return 1
    fi

    if (( column_number > column_count )); then
        print_error "Column number does not exist."
        return 1
    fi

    # 10. Get and validate new value
    col_idx=$((column_number - 1))
    column_name="${columns[col_idx]}"
    data_type="${types[col_idx]}"

    read -r -p "Enter new value for '$column_name' ($data_type): " new_value || return 1

    if ! is_valid_value "$new_value" "$data_type"; then
        print_error "Invalid value for '$column_name'."
        return 1
    fi

    # Primary key rules: not empty, and unique unless it did not change
    if (( col_idx == pk_index )); then
        if ! is_not_empty "$new_value"; then
            print_error "Primary key '$column_name' cannot be empty."
            return 1
        fi

        IFS='|' read -r -a values <<< "${rows[row_number]}|"
        old_value="${values[col_idx]}"

        if [[ "$new_value" != "$old_value" ]] &&
           ! is_unique_pk "$table_path" "$column_number" "$new_value"; then
            print_error "Duplicate primary key '$new_value'."
            return 1
        fi
    fi

    # 11. Confirm update
    if ! confirm "Update record $row_number, column '$column_name'?"; then
        print_info "Update cancelled."
        return 0
    fi

    # 12. Create temporary file (same permissions as the table)
    temp_file=$(mktemp "$CURRENT_DB_PATH/.${table_name}.XXXXXX") || {
        print_error "Could not create temporary file."
        return 1
    }
    chmod --reference="$table_path" "$temp_file" 2>/dev/null

    # Preserve metadata and DATA marker
    for ((i = 0; i <= data_index; i++)); do
        printf '%s\n' "${lines[i]}" >> "$temp_file"
    done

    # 13. Rewrite records
    current_row=0

    for ((i = data_index + 1; i < ${#lines[@]}; i++)); do
        line="${lines[i]}"
        [[ -n "$line" ]] || continue

        IFS='|' read -r -a values <<< "$line|"

        if (( ${#values[@]} != column_count )); then
            rm -f -- "$temp_file"
            print_error "Malformed record found. Update cancelled."
            return 1
        fi

        ((current_row++))

        if (( current_row == row_number )); then
            values[col_idx]="$new_value"
        fi

        # Rebuild record (j is only used here)
        record=""

        for ((j = 0; j < column_count; j++)); do
            if (( j > 0 )); then
                record+="|"
            fi

            record+="${values[j]}"
        done

        printf '%s\n' "$record" >> "$temp_file"
    done

    # 14. Replace original file
    if mv -- "$temp_file" "$table_path"; then
        print_success "Record updated successfully."
    else
        rm -f -- "$temp_file"
        print_error "Failed to update record."
        return 1
    fi
}