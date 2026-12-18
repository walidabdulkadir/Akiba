# Knowledge Base Database Project

## Project overview

This project implements a PostgreSQL knowledge-base database for storing
users, categories, documents, tags, and document-tag relationships. It
includes:

- A normalized relational schema in `database/schema.sql`
- Demo records in `database/seed.sql`
- Five analytical queries in `database/queries.sql`
- A Python command-line runner in `scripts/connect_db.py`
- An ERD at `docs/erd.png`

The Python script loads database credentials from `.env`, reads every SQL
statement in `database/queries.sql`, executes each statement, and prints
query results as tables.

## Database design

The database uses five tables:

| Table | Purpose |
| --- | --- |
| `users` | Authors and account roles |
| `categories` | Top-level document categories |
| `documents` | Knowledge-base articles and their status |
| `tags` | Reusable labels |
| `document_tags` | Junction table for the many-to-many document/tag relationship |

Relationships:

- One user writes many documents.
- One category contains many documents.
- One document can have many tags.
- One tag can belong to many documents.
- `document_tags` has a composite primary key and cascades deletes to its
  parent rows.

The schema also adds check constraints for usernames, email case, roles,
category slugs, document slugs/statuses, and valid deletion timestamps.
Foreign-key indexes are created for `documents.user_id`,
`documents.category_id`, and `document_tags.tag_id`.

## ERD

![Knowledge Base ERD](docs/erd.png)

The ERD shows the primary keys, foreign keys, field types, and cardinalities
for all five tables.

## Prerequisites

- Git
- PostgreSQL 14 or later
- Python 3.10 or later
- `psql` available on your `PATH`

## Clone the repository

```bash
git clone https://github.com/walidabdulkadir/Akiba.git
cd Akiba/Phase-2/week1-Schema-Design-&-Raw-SQL
```

## Database setup

### 1. Create a virtual environment and install Python packages

On Windows PowerShell:

```powershell
python -m venv .venv
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

On macOS or Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

### 2. Create the database

Create an empty database named `knowledge_base`:

```bash
createdb -U postgres knowledge_base
```

If `createdb` is unavailable or the database already exists, use `psql`:

```bash
psql -U postgres -d postgres -c "CREATE DATABASE knowledge_base;"
```

If the database already exists, skip the create command.

### 3. Configure `.env`

Copy the template:

On Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

On macOS or Linux:

```bash
cp .env.example .env
```

Edit `.env` and replace the example values with your PostgreSQL credentials:

```dotenv
DB_HOST=localhost
DB_PORT=5432
DB_NAME=knowledge_base
DB_USER=postgres
DB_PASSWORD=your_postgres_password
```

The `.env` file is intentionally ignored by Git.

### 4. Run `schema.sql`

Run the schema against the new database:

```bash
psql -U postgres -d knowledge_base -f database/schema.sql
```

This creates the tables, constraints, and foreign-key indexes. The command
must be run against `knowledge_base`, not the default `postgres` database.

### 5. Run `seed.sql`

Load the demo users, categories, tags, documents, and document-tag links:

```bash
psql -U postgres -d knowledge_base -f database/seed.sql
```

The seed script uses `ON CONFLICT DO NOTHING`, so it can be run again without
creating duplicate records.

## Execute analytical queries

To run the queries directly with PostgreSQL:

```bash
psql -U postgres -d knowledge_base -f database/queries.sql
```

The file contains five analytical queries:

1. Documents created by each user
2. Documents in each category
3. Most frequently used tags
4. Users with more than three documents
5. Documents associated with each tag

The queries are separated by comments and semicolons, so `psql` prints each
result in sequence.

## Run the Python script

With the virtual environment activated and `.env` configured, run:

```bash
python scripts/connect_db.py
```

The script:

1. Loads `.env`.
2. Validates the database settings.
3. Connects to PostgreSQL.
4. Parses `database/queries.sql`.
5. Executes each query and prints its result.
6. Closes the database connection.

If the script reports a missing configuration value, check `.env`. If it
reports a connection failure, verify that PostgreSQL is running and that the
host, port, database, username, and password are correct.

## Index analysis

`schema.sql` creates `idx_documents_user_id`, which supports filtering
documents by `user_id`. The following example compares the query plan before
and after that index is created.

### Before: no index

Remove the index temporarily:

```bash
psql -U postgres -d knowledge_base -c "DROP INDEX IF EXISTS idx_documents_user_id;"
```

Inspect the query plan:

```bash
psql -U postgres -d knowledge_base -c "EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM documents WHERE user_id = 1;"
```

Representative output for a larger populated table:

```text
Seq Scan on documents  (cost=0.00..1250.00 rows=500 width=...) (actual time=0.050..4.200 rows=500 loops=1)
  Filter: (user_id = 1)
  Rows Removed by Filter: 9500
  Buffers: shared hit=100 read=0
Planning Time: 0.150 ms
Execution Time: 4.350 ms
```

Without the index, PostgreSQL scans the table and filters rows.

### After: index created

Recreate the index:

```bash
psql -U postgres -d knowledge_base -c "CREATE INDEX idx_documents_user_id ON documents(user_id);"
```

Inspect the same query again:

```bash
psql -U postgres -d knowledge_base -c "EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM documents WHERE user_id = 1;"
```

Representative output:

```text
Bitmap Heap Scan on documents  (cost=4.40..111.50 rows=500 width=...) (actual time=0.080..0.350 rows=500 loops=1)
  Recheck Cond: (user_id = 1)
  Heap Blocks: exact=20
  Buffers: shared hit=25 read=0
  -> Bitmap Index Scan on idx_documents_user_id  (cost=0.00..4.40 rows=500 width=0) (actual time=0.030..0.030 rows=500 loops=1)
        Index Cond: (user_id = 1)
        Buffers: shared hit=5 read=0
Planning Time: 0.120 ms
Execution Time: 0.430 ms
```

The index plan accesses only rows matching `user_id = 1`. PostgreSQL may
still choose a sequential scan for the small demo dataset because the
planner considers that cheaper. The improvement is most visible with a
larger table or a selective filter.

## Reset the database

To recreate the database from scratch:

```bash
dropdb -U postgres --if-exists knowledge_base
createdb -U postgres knowledge_base
psql -U postgres -d knowledge_base -f database/schema.sql
psql -U postgres -d knowledge_base -f database/seed.sql
```