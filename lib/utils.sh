
#!/bin/bash

# ==========================================
# Printing Functions
# ==========================================

print_error() {
    echo -e "\033[0;31m[ERROR] $1\033[0m" >&2
}

print_success() {
    echo -e "\033[0;32m[SUCCESS] $1\033[0m"
}

print_info() {
    echo -e "\033[0;34m[INFO] $1\033[0m"
}

print_warning() {
    echo -e "\033[0;33m[WARNING] $1\033[0m"
}


# ==========================================
# Confirmation Function
# ==========================================

confirm() {
    local message="${1:-Are you sure?}"
    local answer

    while true; do
        read -r -p "$message (y/n): " answer

        case "${answer,,}" in
            y|yes)
                return 0
                ;;
            n|no)
                return 1
                ;;
            *)
                print_error "Please enter y or n."
                ;;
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

get_table_path() {
    local db_name="$1"
    local table_name="$2"
    echo "$(get_db_path "$db_name")/$table_name"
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

# Insert value validation
is_valid_value() {
    local value="$1"
    local type="${2^^}"
    local max_length

    # Reject empty values and our record delimiter
    [[ -n "$value" && "$value" != *"|"* ]] || return 1

    case "$type" in
        INT|INTEGER)
            [[ "$value" =~ ^-?[0-9]+$ ]]
            ;;

        FLOAT|REAL|DOUBLE)
            [[ "$value" =~ ^-?([0-9]+([.][0-9]*)?|[.][0-9]+)$ ]]
            ;;

        VARCHAR*)
            if [[ "$type" =~ ^VARCHAR\(([1-9][0-9]*)\)$ ]]; then
                max_length="${BASH_REMATCH[1]}"
                (( ${#value} <= max_length ))
            else
                return 1
            fi
            ;;

        TEXT|STRING)
            return 0
            ;;

        DATE)
            [[ "$value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]
            ;;

        *)
            return 1
            ;;
    esac
}
