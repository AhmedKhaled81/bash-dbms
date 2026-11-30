#!/bin/bash

main_menu() {
    while true; do
        clear
        echo "Main Menu"
        echo "1. Create Database"
        echo "2. List Databases"
        echo "3. Connect To Database"
        echo "4. Drop Database"
        echo "5. Exit"
        read -r -p "Enter your choice: " choice
        case $choice in
            1) echo "Database created !" ;;
            2) echo "Databases list" ;;
            3) echo "Connection to database" ;;
            4) echo "Drop database" ;;
            5) exit 0 ;;
            *) echo "Invalid choice!" ;;
        esac
        read -r -p "Press any key to return to the main menu..." -n1 -s
    done
}


# Start the main menu
main_menu
