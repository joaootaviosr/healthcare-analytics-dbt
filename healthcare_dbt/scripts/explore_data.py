from pathlib import Path
import duckdb

project = Path(__file__).resolve().parent.parent
database = project / "healthcare.duckdb"

tables = [
    "patients",
    "encounters",
    "providers",
    "organizations",
    "payers",
    "payer_transitions",
]

con = duckdb.connect(str(database), read_only=True)

# Step 1: Inspect the columns in every dataset
for table in tables:
    print(f"\n{'=' * 50}")
    print(f"TABLE: {table.upper()}")
    print(f"{'=' * 50}")

    columns = con.execute(
        f"DESCRIBE SELECT * FROM raw.{table}"
    ).fetchall()

    for column in columns:
        print(f"{column[0]:35} {column[1]}")

# Step 2: Preview actual patient records
print("\nPATIENTS - SAMPLE RECORDS")

result = con.execute(
    "SELECT * FROM raw.patients LIMIT 2"
)

names = [col[0] for col in result.description]

for record in result.fetchall():
    print("\n--- Patient record ---")
    for name, value in zip(names, record):
        print(f"{name}: {value}")

con.close()