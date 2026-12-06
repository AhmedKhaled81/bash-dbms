
#!/bin/bash

# ==========================================
# Name Validation
# ==========================================

# Validate database, table, and column names.
# Rules:
# - Must start with a letter.
# - Can contain letters, numbers, and underscores.
# - No spaces or special characters.
is_valid_name() {
    local name="$1"

    [[ "$name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]
}


# ==========================================
# Empty Input Validation
# ==========================================

is_not_empty() {
    local value="$1"

    [[ -n "$value" && "$value" =~ [^[:space:]] ]]
}


# ==========================================
# Positive Integer Validation
# ==========================================

is_positive_integer() {
    local value="$1"

    [[ "$value" =~ ^[0-9]+$ ]] && (( 10#$value > 0 ))
}


# ==========================================
# Data Type Validation
# ==========================================

is_valid_data_type() {
    local type
    type=$(echo "$1" | tr '[:lower:]' '[:upper:]')

    case "$type" in
        INT|FLOAT|STRING|DATE)
            return 0
            ;;
        VARCHAR*)
            [[ "$type" =~ ^VARCHAR\([1-9][0-9]*\)$ ]]
            ;;
        *)
            return 1
            ;;
    esac
}


# Insert value validation
is_valid_value() {
    local value="$1"
    local type="${2^^}"
    local max_length

    # Reject empty values and our record delimiter
    [[ "$value" != *"|"* ]] || return 1
    [[ -z "$value" ]] && return 0
        case "$type" in
        INT)
            [[ "$value" =~ ^-?[0-9]+$ ]]
            ;;

        FLOAT)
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

        STRING)
            return 0
            ;;

        DATE)
            [[ "$value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] \
                && [[ "$(date -d "$value" +%F 2>/dev/null)" == "$value" ]]
            ;;

        *)
            return 1
            ;;
    esac
}


# ==========================================
# Yes / No Validation
# ==========================================

is_valid_yes_no() {
    local answer
    answer=$(echo "$1" | tr '[:upper:]' '[:lower:]')

    [[ "$answer" == "y" || "$answer" == "yes" ||
       "$answer" == "n" || "$answer" == "no" ]]
}


# Prints the 1-based column position of the PK (empty if the table has none)
get_pk_index() {
    awk -F: 'NR<=2 {next} /^DATA$/ {exit} $3=="PK" {print NR-2; exit}' "$1"
}

# is_unique_pk <table_path> <pk_index> <value>
# returns 0 if value is NOT already in that column, 1 if duplicate
is_unique_pk() {
    V="$3" awk -F'|' -v idx="$2" '
        /^DATA$/ {data=1; next}
        data && ($idx "") == ENVIRON["V"] {exit 1}
    ' "$1"
}
