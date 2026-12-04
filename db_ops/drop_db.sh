drop_db() {
  local name
  read -r -p "Enter database name to drop: " name

  if ! is_valid_name "$name"; then
    print_error "Invalid database name."
    return 1
  fi

  if [ ! -d "$DB_ROOT/$name" ]; then
    print_error "Database '$name' does not exist."
    return 1
  fi

  if ! confirm "Are you sure you want to delete '$name' and ALL its tables?"; then
    echo "Cancelled."
    return 0
  fi

  if rm -r "$DB_ROOT/$name"; then
    print_success "Database '$name' dropped."
  else
    print_error "Failed to drop database '$name'."
    return 1
  fi
}
