#!/bin/bash

db_menu() {
    local PS3="Choose an option: "

    while true; do
        echo
        echo "===== Database: $CURRENT_DB ====="

        select choice in \
            "Create Table" \
            "List Tables" \
            "Drop Table" \
            "Insert" \
            "Select" \
            "Delete" \
            "Update" \
            "Disconnect"
        do
            case $REPLY in
                1) create_table ;;
                2) list_tables ;;
                3) drop_table ;;
                4) insert ;;
                5) select_data ;;
                6) delete_data ;;
                7) update_data ;;
                8)
                    disconnect_db
                    return 0
                    ;;
                *)
                    print_error "Invalid choice."
                    ;;
            esac
            break
        done || return 0
    done
}
