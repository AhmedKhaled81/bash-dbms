
#!/bin/bash

# ==========================================
# Printing Functions
# ==========================================

print_error() {
    printf '\033[0;31m[ERROR] %s\033[0m\n' "$1" >&2
}

print_success() {
    printf '\033[0;32m[SUCCESS] %s\033[0m\n' "$1"
}

print_info() {
    printf '\033[0;34m[INFO] %s\033[0m\n' "$1"
}

print_warning() {
    printf '\033[0;33m[WARNING] %s\033[0m\n' "$1"
}


# ==========================================
# Confirmation Function
# ==========================================

confirm() {
    local message="${1:-Are you sure?}"
    local answer

    while true; do
        read -r -p "$message (y/n): " answer || return 1

        case "${answer,,}" in
            y|yes) return 0 ;;
            n|no)  return 1 ;;
            *)     print_error "Please enter y or n." ;;
        esac
    done
}


# ==========================================
# Path Helper Functions
# ==========================================

get_db_path() {
    local db_name="$1"
    echo "$DB_ROOT/$db_name"
}



# ==========================================
# Display Helpers
# ==========================================

print_separator() {
    echo "----------------------------------------"
}

print_header() {
    echo
    print_separator
    echo "$1"
    print_separator
}

