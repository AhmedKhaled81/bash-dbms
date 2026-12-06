#!/bin/bash

select_data() {
    local table_name table_path column_count
    local line rest col row total_width
    local choice input token idx
    local data_started=false
    local record_count=0
    local i j

    local -a lines=() columns=() values=() widths=() rows=() selected=() tokens=()
    local -A seen=()

    print_header "Select From Table"

    # 1. Check database connection
    if [[ -z "$CURRENT_DB_PATH" || ! -d "$CURRENT_DB_PATH" ]]; then
        print_error "No database is connected."
        return 1
    fi

    # 2. Get table name
    read -r -p "Enter table name: " table_name || return 1

    if ! is_valid_name "$table_name"; then
        print_error "Invalid table name."
        return 1
    fi

    # 3. Check table existence
    table_path="$CURRENT_DB_PATH/$table_name"

    if [[ ! -f "$table_path" ]]; then
        print_error "Table '$table_name' does not exist."
        return 1
    fi

    # 4. Read metadata
    mapfile -t lines < "$table_path"

    if [[ "${lines[0]}" != "TABLE_NAME=$table_name" ]]; then
        print_error "Invalid table metadata."
        return 1
    fi

    column_count="${lines[1]#COLUMN_COUNT=}"

    if ! is_positive_integer "$column_count"; then
        print_error "Invalid column count."
        return 1
    fi

    if (( ${#lines[@]} < column_count + 2 )); then
        print_error "Incomplete table structure."
        return 1
    fi

    # 5. Extract column names (mark the primary key)
    for ((i = 0; i < column_count; i++)); do
        line="${lines[i + 2]}"

        if [[ "$line" != *":"* ]]; then
            print_error "Invalid column definition."
            return 1
        fi

        col="${line%%:*}"
        rest="${line#*:}"

        if [[ "$rest" == *:PK ]]; then
            col+=" (PK)"
        fi

        columns+=("$col")
        widths+=("${#col}")
    done

    # 6. Choose which columns to display
    echo
    echo "1) All columns"
    echo "2) Specific columns"
    read -r -p "Choose an option: " choice || return 1

    case "$choice" in
        1)
            for ((i = 0; i < column_count; i++)); do
                selected+=("$i")
            done
            ;;

        2)
            echo
            echo "Available columns:"
            for ((i = 0; i < column_count; i++)); do
                echo "$((i + 1))) ${columns[i]}"
            done

            echo
            read -r -p "Enter column numbers separated by commas (e.g. 1,3): " input || return 1

            # Commas and spaces both work as separators
            read -r -a tokens <<< "${input//,/ }"

            if (( ${#tokens[@]} == 0 )); then
                print_error "No columns selected."
                return 1
            fi

            for token in "${tokens[@]}"; do
                if (( ${#token} > 6 )) || ! is_positive_integer "$token" \
                   || (( 10#$token > column_count )); then
                    print_error "Invalid column number: '$token'."
                    return 1
                fi

                idx=$((10#$token - 1))

                if [[ -n "${seen[$idx]:-}" ]]; then
                    print_error "Column $((idx + 1)) was selected more than once."
                    return 1
                fi

                seen[$idx]=1
                selected+=("$idx")      # keeps the order the user typed
            done
            ;;

        *)
            print_error "Invalid choice."
            return 1
            ;;
    esac

    # 7. Collect records and measure the width of each column
    for ((i = column_count + 2; i < ${#lines[@]}; i++)); do
        line="${lines[i]}"

        if [[ "$data_started" == false ]]; then
            if [[ "$line" == "DATA" ]]; then
                data_started=true
            fi
            continue
        fi

        [[ -n "$line" ]] || continue

        # The extra "|" keeps a trailing empty value from being dropped
        IFS='|' read -r -a values <<< "$line|"

        if (( ${#values[@]} != column_count )); then
            print_warning "Skipping malformed record."
            continue
        fi

        rows+=("$line")
        ((record_count++))

        for ((j = 0; j < column_count; j++)); do
            if (( ${#values[j]} > widths[j] )); then
                widths[j]=${#values[j]}
            fi
        done
    done

    # 8. Display header (selected columns only)
    echo
    total_width=0

    for idx in "${selected[@]}"; do
        printf '%-*s  ' "${widths[idx]}" "${columns[idx]}"
        ((total_width += widths[idx] + 2))
    done

    echo
    printf '%*s\n' "$total_width" '' | tr ' ' '-'

    # 9. Display records (selected columns only)
    for row in "${rows[@]}"; do
        IFS='|' read -r -a values <<< "$row|"

        for idx in "${selected[@]}"; do
            printf '%-*s  ' "${widths[idx]}" "${values[idx]}"
        done

        echo
    done

    # 10. Display result
    echo
    if (( record_count == 0 )); then
        print_warning "No records found."
    else
        print_success "Total records: $record_count"
    fi
}