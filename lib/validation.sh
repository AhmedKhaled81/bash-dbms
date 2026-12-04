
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
        INT|INTEGER|FLOAT|REAL|DOUBLE|TEXT|STRING|DATE)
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


# ==========================================
# Yes / No Validation
# ==========================================

is_valid_yes_no() {
    local answer
    answer=$(echo "$1" | tr '[:upper:]' '[:lower:]')

    [[ "$answer" == "y" || "$answer" == "yes" ||
       "$answer" == "n" || "$answer" == "no" ]]
}
