connect_db() {
  local name
  read -r -p "Enter database name to connect: " name

  if ! is_valid_name "$name"; then
    print_error "Invalid database name."
    return 1
  fi

  if [ ! -d "$DB_ROOT/$name" ]; then
    print_error "Database '$name' does not exist."
    return 1
  fi

  CURRENT_DB="$DB_ROOT/$name"
  print_success "Connected to '$name'."
  db_menu

  CURRENT_DB=""
}