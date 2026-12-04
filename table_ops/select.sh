
#!/bin/bash

select_data() {
    local table_name
    local table_path
    local column_count
    local line
    local data_started=false
    local record_count=0
    local i
    local col_name
    local -a columns=()
    local -a values=()

    print_header "Select From Table"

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

    # 4. Read metadata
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

    # 5. Extract column names
    for ((i = 0; i < column_count; i++)); do
        line="${lines[i + 2]}"

        if [[ "$line" != *":"* ]]; then
            print_error "Invalid column definition."
            return 1
        fi

        col_name="${line%%:*}"
        columns+=("$col_name")
    done

    # 6. Display header
    echo
    printf '%-20s' "${columns[0]}"

    for ((i = 1; i < column_count; i++)); do
        printf '%-20s' "${columns[i]}"
    done

    echo
    printf '%*s\n' "$((column_count * 20))" '' | tr ' ' '-'

    # 7. Display records
    for ((i = column_count + 2; i < ${#lines[@]}; i++)); do

        line="${lines[i]}"

        if [[ "$line" == "DATA" ]]; then
            data_started=true
            continue
        fi

        [[ "$data_started" == true ]] || continue

        IFS='|' read -r -a values <<< "$line"

        if (( ${#values[@]} != column_count )); then
            print_warning "Skipping malformed record."
            continue
        fi

        for value in "${values[@]}"; do
            printf '%-20s' "$value"
        done

        echo
        ((record_count++))
    done

    # 8. Display result
    echo
    if (( record_count == 0 )); then
        print_warning "No records found."
    else
        print_success "Total records: $record_count"
    fi
}
