
#!/bin/bash

drop_table() {
    local table_name
    local table_path

    print_header "Drop Table"

    # 1. Check database connection
    if [[ -z "$CURRENT_DB_PATH" || ! -d "$CURRENT_DB_PATH" ]]; then
        print_error "No database is currently connected."
        return 1
    fi

    # 2. Get table name
    read -r -p "Enter table name: " table_name

    # 3. Validate table name
    if ! is_valid_name "$table_name"; then
        print_error "Invalid table name."
        return 1
    fi

    # 4. Get table path
    table_path="$CURRENT_DB_PATH/$table_name"

    # 5. Check if table exists
    if [[ ! -f "$table_path" ]]; then
        print_error "Table '$table_name' does not exist."
        return 1
    fi

    # 6. Confirm deletion
    if confirm "Are you sure you want to drop table '$table_name'?"; then

        # 7. Delete table
        if rm -- "$table_path"; then
            print_success "Table '$table_name' dropped successfully."
        else
            print_error "Failed to drop table '$table_name'."
            return 1
        fi

    else
        print_info "Drop table operation cancelled."
    fi
}
