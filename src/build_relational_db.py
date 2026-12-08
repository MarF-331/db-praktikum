from pathlib import Path

import psycopg

BASE_DIR = Path(__file__).resolve().parent.parent
SQL_SCRIPT_BUILD_SCHEMA_PATH = (
    BASE_DIR / "sql" / "queries_a2" / "build_relational_schema.sql"
)
SQL_SCRIPT_FILL_TABLES_PATH = (
    BASE_DIR / "sql" / "queries_a2" / "fill_relational_tables.sql"
)


def main():
    try:
        connection = psycopg.connect(
            dbname="",
            user="postgres",
            password="postgres",
            host="127.0.0.1",
            port=5432,
            connect_timeout=5,
        )
    except psycopg.OperationalError as error:
        raise SystemExit(
            "Could not connect to PostgreSQL on 127.0.0.1:5432. "
            "Is Docker Desktop running and the container started "
            "(cd docker; docker compose up -d)?\n"
            f"Details: {error}"
        )

    with connection.transaction(), connection.cursor() as cursor:
        print("Building relational schema...")
        cursor.execute(SQL_SCRIPT_BUILD_SCHEMA_PATH.read_text(encoding="utf-8"))
        print("Done!")
        print("Filling relational tables...")
        cursor.execute(SQL_SCRIPT_FILL_TABLES_PATH.read_text(encoding="utf-8"))
        print("Done!")


if __name__ == "__main__":
    main()
