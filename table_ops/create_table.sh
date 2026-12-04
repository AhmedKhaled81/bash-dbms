
#!/bin/bash

create_table() {
    local table_name
    local table_path
    local num_columns
    local column_name
    local data_type
    local i

    print_header "Create Table"

    # 1. Get table name
    read -r -p "Enter table name: " table_name

    # 2. Validate table name
    if ! is_valid_name "$table_name"; then
        print_error "Invalid table name."
        return 1
    fi

    # 3. Get table path
    table_path="$CURRENT_DB_PATH/$table_name"

    # 4. Check if table already exists
    if [[ -f "$table_path" ]]; then
        print_error "Table '$table_name' already exists."
        return 1
    fi

    # 5. Get number of columns
    read -r -p "Enter number of columns: " num_columns

    if ! is_positive_integer "$num_columns"; then
        print_error "Number of columns must be a positive integer."
        return 1
    fi

    # 6. Create table structure
    local -a columns=()

    for ((i = 1; i <= num_columns; i++)); do
        echo
        echo "Column $i"

        read -r -p "Enter column name: " column_name

        if ! is_valid_name "$column_name"; then
            print_error "Invalid column name."
            return 1
        fi

        # Check duplicate column names
        for existing in "${columns[@]}"; do
            if [[ "$existing" == "$column_name" ]]; then
                print_error "Duplicate column name."
                return 1
            fi
        done

        read -r -p "Enter data type (INT, FLOAT, TEXT, VARCHAR(n), DATE): " data_type

        if ! is_valid_data_type "$data_type"; then
            print_error "Invalid data type."
            return 1
        fi

        columns+=("$column_name:$data_type")
    done

    # 7. Save table structure
    {
        echo "TABLE_NAME=$table_name"
        echo "COLUMN_COUNT=$num_columns"

        for column in "${columns[@]}"; do
            echo "$column"
        done
    } > "$table_path"

    print_success "Table '$table_name' created successfully."
}
