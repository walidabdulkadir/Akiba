import os
import sys
from pathlib import Path

import psycopg2
import sqlparse

from dotenv import load_dotenv
from tabulate import tabulate
from psycopg2 import Error

# 1. PROJECT PATH CONFIGURATION
BASE_DIR = Path(__file__).resolve().parent.parent
ENV_FILE = BASE_DIR / ".env"
QUERIES_FILE = BASE_DIR / "database" / "queries.sql"

# 2. LOAD ENVIRONMENT VARIABLES
load_dotenv(ENV_FILE)
DB_CONFIG = {
    "host": os.getenv("DB_HOST"),
    "port": os.getenv("DB_PORT", "5432"),
    "database": os.getenv("DB_NAME"),
    "user": os.getenv("DB_USER"),
    "password": os.getenv("DB_PASSWORD"),
}


# 3. VALIDATE CONFIGURATION
def validate_config():

    missing = [
        key for key, value in DB_CONFIG.items()
        if not value
    ]

    if missing:
        raise ValueError(
            f"Missing database configuration: {', '.join(missing)}"
        )

# 4. CONNECT TO POSTGRESQL
def connect_database():

    try:

        validate_config()

        connection = psycopg2.connect(
            host=DB_CONFIG["host"],
            port=int(DB_CONFIG["port"]),
            database=DB_CONFIG["database"],
            user=DB_CONFIG["user"],
            password=DB_CONFIG["password"],
            connect_timeout=10
        )

        # Each analytical query runs independently.
        connection.autocommit = True

        print("\nSuccessfully connected to PostgreSQL!")

        return connection

    except (Error, ValueError) as error:

        print(f"\nDatabase connection failed: {error}")

        return None

# 5. READ SQL QUERIES
def read_queries():

    try:

        if not QUERIES_FILE.exists():
            raise FileNotFoundError(
                f"SQL file not found: {QUERIES_FILE}"
            )

        sql_content = QUERIES_FILE.read_text(
            encoding="utf-8"
        )

        queries = sqlparse.split(sql_content)

        # Remove empty statements and comments-only entries.
        return [
            query.strip()
            for query in queries
            if query.strip()
            and sqlparse.format(query, strip_comments=True).strip()
        ]

    except (OSError, UnicodeError) as error:

        print(f"\nError reading SQL file: {error}")

        return []

# 6. EXECUTE SQL QUERIES
def execute_queries(connection):

    queries = read_queries()

    if not queries:
        print("\nNo SQL queries found.")
        return

    print(f"\nFound {len(queries)} SQL queries.")

    for index, query in enumerate(queries, start=1):

        print("\n" + "=" * 60)
        print(f"QUERY {index}")
        print("=" * 60)

        try:

            with connection.cursor() as cursor:

                cursor.execute(query)

                if cursor.description:

                    columns = [
                        column[0]
                        for column in cursor.description
                    ]

                    rows = cursor.fetchall()

                    if rows:
                        print(
                            tabulate(
                                rows,
                                headers=columns,
                                tablefmt="grid"
                            )
                        )

                        print(
                            f"\nTotal records: {len(rows)}"
                        )

                    else:
                        print("No records found.")

                else:

                    print("Query executed successfully.")

        except Error as error:

            print(f"\nQuery execution failed: {error}")

# 7. MAIN FUNCTION
def main():

    connection = None

    try:

        connection = connect_database()

        if connection is None:
            sys.exit(1)

        execute_queries(connection)

    except KeyboardInterrupt:

        print("\nProgram interrupted by user.")

    finally:

        # Always close the database connection.
        if connection is not None and not connection.closed:

            connection.close()

            print("\nPostgreSQL connection closed.")

# 8. RUN APPLICATION
if __name__ == "__main__":
    main()