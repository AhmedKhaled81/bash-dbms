#!/bin/bash

list_db() {
    local d name count=0

    print_header "Databases"

    for d in "$DB_ROOT"/*/; do
        [[ -d "$d" ]] || continue

        name="${d%/}"
        echo "${name##*/}"
        ((count++))
    done

    if (( count == 0 )); then
        print_warning "No databases found."
    else
        print_separator
        print_success "Total databases: $count"
    fi
}