#!/bin/bash

list_tables() {
    local file name i=1
    local -a tables=()

    print_header "List Tables"

    # Check database connection
    if [[ -z "$CURRENT_DB_PATH" || ! -d "$CURRENT_DB_PATH" ]]; then
        print_error "No database is currently connected."
        return 1
    fi

    # Get all table files (hidden temp files are skipped by the glob)
    for file in "$CURRENT_DB_PATH"/*; do
        [[ -f "$file" ]] || continue

        # A table file starts with its TABLE_NAME header
        if [[ "$(head -n 1 "$file")" == TABLE_NAME=* ]]; then
            tables+=("${file##*/}")
        fi
    done

    # Check if there are tables
    if (( ${#tables[@]} == 0 )); then
        print_warning "No tables found in database '$CURRENT_DB'."
        return 0
    fi

    # Display tables
    echo "Database: $CURRENT_DB"
    print_separator

    for name in "${tables[@]}"; do
        echo "$i) $name"
        ((i++))
    done

    print_separator
    print_success "Total tables: ${#tables[@]}"
}