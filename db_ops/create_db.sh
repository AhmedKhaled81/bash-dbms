# db_ops/zz_stubs.sh
is_valid_name()  { [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; }
print_error()    { echo "[ERROR] $1"; }
print_success()  { echo "[OK] $1"; }

create_db() {
  local name
  read -r -p "Enter database name: " name

  if ! is_valid_name "$name"; then
    print_error "Invalid name. Use letters, digits and _ only, and don't start with a digit."
    return 1
  fi

  if [ -d "$DB_ROOT/$name" ]; then
    print_error "Database '$name' already exists."
    return 1
  fi

  if mkdir "$DB_ROOT/$name"; then
    print_success "Database '$name' created."
  else
    print_error "Failed to create database '$name'."
    return 1
  fi
}



