from pathlib import Path
import duckdb

project = Path(__file__).resolve().parent.parent
raw_dir = project / "data" / "raw"

tables = [
    "patients",
    "encounters",
    "providers",
    "organizations",
    "payers",
    "payer_transitions",
    "claims",
    "conditions",
    "medications",
    "procedures",
]

con = duckdb.connect(str(project / "healthcare.duckdb"))
con.execute("CREATE SCHEMA IF NOT EXISTS raw")

for table in tables:
    path = raw_dir / f"{table}.parquet"

    if not path.exists():
        raise FileNotFoundError(f"Missing file: {path}")

    file_path = path.resolve().as_posix().replace("'", "''")

    con.execute(f"""
        CREATE OR REPLACE VIEW raw.{table} AS
        SELECT * FROM read_parquet('{file_path}')
    """)

    count = con.execute(
        f"SELECT COUNT(*) FROM raw.{table}"
    ).fetchone()[0]

    print(f"{table}: {count:,} rows")

con.close()