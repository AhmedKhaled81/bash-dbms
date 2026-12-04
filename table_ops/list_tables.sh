
#!/bin/bash

list_tables() {
    print_header "List Tables"

    # Check database connection
    if [[ -z "$CURRENT_DB_PATH" || ! -d "$CURRENT_DB_PATH" ]]; then
        print_error "No database is currently connected."
        return 1
    fi

    # Get all table files
    local -a tables=()

    for file in "$CURRENT_DB_PATH"/*; do
        if [[ -f "$file" ]]; then
            tables+=("$(basename "$file")")
        fi
    done

    # Check if there are tables
    if [[ ${#tables[@]} -eq 0 ]]; then
        print_warning "No tables found in database '$CURRENT_DB'."
        return 0
    fi

    # Display tables
    echo "Database: $CURRENT_DB"
    print_separator

    local i=1

    for table in "${tables[@]}"; do
        echo "$i) $table"
        ((i++))
    done

    print_separator
    print_success "Total tables: ${#tables[@]}"
}
