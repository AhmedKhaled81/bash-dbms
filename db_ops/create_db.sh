#!/bin/bash

create_db() {
  local name db_path

  read -r -p "Enter database name: " name || return 1

  if ! is_valid_name "$name"; then
    print_error "Invalid name. Use letters, digits and _ only, and start with a letter."
    return 1
  fi

  db_path=$(get_db_path "$name")

  if [[ -d "$db_path" ]]; then
    print_error "Database '$name' already exists."
    return 1
  fi

  if mkdir "$db_path"; then
    print_success "Database '$name' created."
  else
    print_error "Failed to create database '$name'."
    return 1
  fi
}