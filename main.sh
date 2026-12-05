#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB_ROOT="$SCRIPT_DIR/databases"
mkdir -p "$DB_ROOT"

for f in "$SCRIPT_DIR"/lib/*.sh "$SCRIPT_DIR"/db_ops/*.sh "$SCRIPT_DIR"/table_ops/*.sh "$SCRIPT_DIR"/db_menu.sh; do
  [ -f "$f" ] && source "$f"
done

PS3="Choose an option: "

while true; do
  echo
  echo "===== Main Menu ====="
  select choice in "Create Database" "List Databases" "Connect To Database" "Drop Database" "Exit"; do
    case $REPLY in
      1) create_db ;;
      2) list_db ;;
      3) connect_db ;;
      4) drop_db ;;
      5) echo "Goodbye!"; exit 0 ;;
      *) echo "Invalid choice, try again." ;;
    esac
    break
  done || exit 0
done
