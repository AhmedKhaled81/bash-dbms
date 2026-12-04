
#!/bin/bash

disconnect_db() {
    if [[ -z "$CURRENT_DB" ]]; then
        print_error "No database is currently connected."
        return 1
    fi

    print_success "Disconnected from database '$CURRENT_DB'."

    # Clear current database information
    unset CURRENT_DB
    unset CURRENT_DB_PATH

    return 0
}
