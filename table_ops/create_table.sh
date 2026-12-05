#!/bin/bash

create_table() {
    local table_name table_path num_columns
    local column_name data_type pk_name existing found i
    local -a col_names=() col_types=()

    print_header "Create Table"

    read -r -p "Enter table name: " table_name || return 1

    if ! is_valid_name "$table_name"; then
        print_error "Invalid table name."
        return 1
    fi

    table_path="$CURRENT_DB_PATH/$table_name"

    if [[ -f "$table_path" ]]; then
        print_error "Table '$table_name' already exists."
        return 1
    fi

    read -r -p "Enter number of columns: " num_columns || return 1

    if ! is_positive_integer "$num_columns"; then
        print_error "Number of columns must be a positive integer."
        return 1
    fi

    for ((i = 1; i <= num_columns; i++)); do
        echo
        echo "Column $i"

        # Column name: ask again until valid and unique
        while true; do
            read -r -p "Enter column name: " column_name || return 1

            if ! is_valid_name "$column_name"; then
                print_error "Invalid column name."
                continue
            fi

            found=0
            for existing in "${col_names[@]}"; do
                if [[ "$existing" == "$column_name" ]]; then
                    found=1
                    break
                fi
            done

            if (( found )); then
                print_error "Column '$column_name' already exists. Choose another name."
                continue
            fi
            break
        done

        # Data type: ask again until valid
        while true; do
            read -r -p "Enter data type (INT, FLOAT, VARCHAR(n), DATE): " data_type || return 1
            if is_valid_data_type "$data_type"; then
                break
            fi
            print_error "Invalid data type."
        done

        col_names+=("$column_name")
        col_types+=("${data_type^^}")
    done

    # Primary key: must be one of the columns
    echo
    echo "Columns: ${col_names[*]}"
    while true; do
        read -r -p "Enter primary key column name: " pk_name || return 1

        found=0
        for existing in "${col_names[@]}"; do
            if [[ "$existing" == "$pk_name" ]]; then
                found=1
                break
            fi
        done

        if (( found )); then
            break
        fi
        print_error "'$pk_name' is not one of the columns."
    done

    # Write the file only at the end, so Ctrl+C never leaves a half-written table
    {
        echo "TABLE_NAME=$table_name"
        echo "COLUMN_COUNT=$num_columns"
        for ((i = 0; i < num_columns; i++)); do
            if [[ "${col_names[i]}" == "$pk_name" ]]; then
                echo "${col_names[i]}:${col_types[i]}:PK"
            else
                echo "${col_names[i]}:${col_types[i]}:"
            fi
        done
    } > "$table_path"

    print_success "Table '$table_name' created successfully."
}