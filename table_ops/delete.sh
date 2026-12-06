#!/bin/bash

delete_data() {
    local table_name table_path column_count
    local data_index=-1
    local choice row_number
    local current_row=0
    local deleted=false
    local temp_file line value
    local i

    local -a lines=() columns=() values=()

    print_header "Delete From Table"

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

    for ((i = 0; i < column_count; i++)); do
        columns+=("${lines[i + 2]%%:*}")
    done

    # 5. Find DATA section (a table with no rows has none)
    for ((i = column_count + 2; i < ${#lines[@]}; i++)); do
        if [[ "${lines[i]}" == "DATA" ]]; then
            data_index=$i
            break
        fi
    done

    if (( data_index == -1 )); then
        print_warning "No records available to delete."
        return 0
    fi

    # 6. Display records (same numbering as update)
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

        ((current_row++))

        IFS='|' read -r -a values <<< "$line|"
        printf "%-10s" "$current_row"
        for value in "${values[@]}"; do
            printf "%-20s" "$value"
        done
        echo
    done

    if (( current_row == 0 )); then
        print_warning "No records available to delete."
        return 0
    fi

    # 7. Display deletion options
    echo
    echo "1) Delete a specific record"
    echo "2) Delete all records"
    echo "3) Cancel"

    read -r -p "Choose an option: " choice || return 1

    case "$choice" in
        1)
            read -r -p "Enter record number to delete: " row_number || return 1

            if ! is_positive_integer "$row_number"; then
                print_error "Invalid record number."
                return 1
            fi

            if (( row_number > current_row )); then
                print_error "Record number does not exist."
                return 1
            fi

            if ! confirm "Delete record number $row_number?"; then
                print_info "Operation cancelled."
                return 0
            fi
            ;;

        2)
            if ! confirm "Delete ALL records from '$table_name'?"; then
                print_info "Operation cancelled."
                return 0
            fi
            ;;

        3)
            print_info "Operation cancelled."
            return 0
            ;;

        *)
            print_error "Invalid choice."
            return 1
            ;;
    esac

    # 8. Create temporary file (same permissions as the table)
    temp_file=$(mktemp "$CURRENT_DB_PATH/.${table_name}.XXXXXX") || {
        print_error "Could not create temporary file."
        return 1
    }
    chmod --reference="$table_path" "$temp_file" 2>/dev/null

    # Preserve metadata and DATA marker
    for ((i = 0; i <= data_index; i++)); do
        printf '%s\n' "${lines[i]}" >> "$temp_file"
    done

    # 9. Copy remaining records
    current_row=0

    if [[ "$choice" == "1" ]]; then
        for ((i = data_index + 1; i < ${#lines[@]}; i++)); do
            line="${lines[i]}"
            [[ -n "$line" ]] || continue

            ((current_row++))

            if (( current_row == row_number )); then
                deleted=true
                continue
            fi

            printf '%s\n' "$line" >> "$temp_file"
        done
    else
        # Delete all: keep metadata and DATA only
        deleted=true
    fi

    # 10. Replace original table file
    if [[ "$deleted" == true ]] && mv -- "$temp_file" "$table_path"; then
        if [[ "$choice" == "1" ]]; then
            print_success "Record deleted successfully."
        else
            print_success "All records deleted successfully."
        fi
    else
        rm -f -- "$temp_file"
        print_error "Failed to delete records."
        return 1
    fi
}