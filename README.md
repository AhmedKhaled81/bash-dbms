# Bash Scripting DBMS

A lightweight Database Management System (DBMS) implemented using Bash
scripting. The project is organized into separate scripts for database
operations, table operations, validation, and shared helper functions.

## Project Structure

``` text
dbms/
├── main.sh                 # Entry point, main menu, and module loader
├── db_menu.sh              # Table menu displayed after connecting to a database
├── lib/
│   ├── validation.sh       # Input and data validation functions
│   └── utils.sh            # Shared helper functions (printing, confirmation, paths)
├── db_ops/
│   ├── create_db.sh        # Create a database
│   ├── list_db.sh          # List databases
│   ├── connect_db.sh       # Connect to a database
│   └── drop_db.sh          # Delete a database
├── table_ops/
│   ├── create_table.sh     # Create a table
│   ├── list_tables.sh      # List tables
│   ├── drop_table.sh       # Delete a table
│   ├── insert.sh           # Insert records
│   ├── select.sh           # Retrieve records
│   ├── delete.sh           # Delete records
│   └── update.sh           # Update records
└── databases/              # Stores all databases created by the application
```

## Features

### Database operations

-   Create a database.
-   List existing databases.
-   Connect to a database.
-   Drop a database.

### Table operations

-   Create a table.
-   List tables in the connected database.
-   Drop a table.
-   Insert records.
-   Select records.
-   Delete records.
-   Update records.

### Shared utilities

-   Validation functions are kept in `lib/validation.sh`.
-   Common helper functions are kept in `lib/utils.sh`.
-   The main script loads the required modules.

## Requirements

-   Linux or a Bash-compatible shell.
-   Bash.

The project can be used in a Linux environment or through Windows
Subsystem for Linux (WSL).

## Getting Started

1.  Clone the repository:

    ``` bash
    git clone [<repository-url>](https://github.com/AhmedKhaled81/bash-dbms.git)
    ```

2.  Move into the project directory:

    ``` bash
    cd dbms
    ```

3.  Make the main script executable:

    ``` bash
    chmod +x main.sh
    ```

4.  Run the application:

    ``` bash
    ./main.sh
    ```

## Data Storage

Databases created by the application are stored inside the `databases/`
directory.

This directory contains runtime data, not application source code. It is
intended to be ignored by Git so that locally created databases are not
committed to the repository.

## Project Organization

The scripts are separated by responsibility:

-   `main.sh` starts the application, displays the main menu, and loads
    modules.
-   `db_menu.sh` handles the menu shown after connecting to a database.
-   `lib/` contains reusable validation and utility functions.
-   `db_ops/` contains database-level operations.
-   `table_ops/` contains table-level operations.
-   `databases/` stores the databases created while using the
    application.
