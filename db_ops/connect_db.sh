
#!/bin/bash

connect_db() {
    local db_name
    local db_path

    # Get database name
    read -r -p "Enter database name: " db_name || return 1

    # Validate database name
    if ! is_valid_name "$db_name"; then
        print_error "Invalid database name."
        return 1
    fi

    # Get database path
    db_path=$(get_db_path "$db_name")

    # Check if database exists
    if [[ ! -d "$db_path" ]]; then
        print_error "Database '$db_name' does not exist."
        return 1
    fi

    # Set current database
    export CURRENT_DB="$db_name"
    export CURRENT_DB_PATH="$db_path"

    print_success "Connected to database '$db_name' successfully."

    # Open database menu
    db_menu
}
