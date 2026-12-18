"""Build the project against isolated synthetic Parquet inputs and check known answers."""

import json
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

import duckdb


DEMO = Path(__file__).resolve().parent
PROJECT = DEMO.parent / "healthcare_dbt"


def prepare_demo(workspace):
    shutil.copyfile(PROJECT / "dbt_project.yml", workspace / "dbt_project.yml")
    shutil.copyfile(PROJECT / "profiles.example.yml", workspace / "profiles.yml")
    for folder in ("models", "tests", "macros", "scripts"):
        shutil.copytree(PROJECT / folder, workspace / folder)

    raw = workspace / "data" / "raw"
    raw.mkdir(parents=True)
    with duckdb.connect() as database:
        database.execute("SET TimeZone='UTC'")
        database.execute((DEMO / "sources.sql").read_text(encoding="utf-8"))
        for (name,) in database.execute("SHOW TABLES").fetchall():
            database.table(name).write_parquet(str(raw / f"{name}.parquet"))


def check_report_lineage(workspace):
    """Verify the Power BI dependency in the manifest dbt actually generated."""
    manifest = json.loads((workspace / "target" / "manifest.json").read_text(encoding="utf-8"))
    report = manifest["exposures"].get("exposure.healthcare_dbt.encounter_activity")
    if not report or report["type"] != "dashboard":
        raise ValueError("Missing dbt dashboard exposure for Encounter Activity")

    parents = report["depends_on"]["nodes"]
    if parents != ["model.healthcare_dbt.agg_encounter_utilization_monthly"]:
        raise ValueError(f"Unexpected Encounter Activity dependencies: {parents}")


def check_answers(database):
    totals = database.execute("""
        SELECT COUNT(*), COUNT(DISTINCT encounter_id), SUM(total_claim_cost),
               SUM(procedure_count), SUM(medication_record_count)
        FROM fct_encounters
    """).fetchone()
    if totals != (9, 9, 900, 2, 3):
        raise ValueError(f"Unexpected encounter grain, claim cost or activity: {totals}")

    statuses = dict(database.execute("""
        SELECT encounter_id, network_return_status FROM int_encounter_return_status
    """).fetchall())
    expected = {
        "e1": "unknown",             # Start of observation
        "e2": "observed_return",     # Previous end exactly six calendar months earlier
        "e3": "observed_return",     # Current urgent care
        "e4": "observed_return",     # Prior urgent care, current emergency
        "e5": "no_observed_return",  # One second outside the window
        "e6": "no_observed_return",  # Different patient
        "e7": "no_observed_return",  # Earlier end equals current start
        "e8": "observed_return",     # Earlier completed visit despite overlapping stay
        "e9": "no_observed_return",  # Urgent care without prior history
    }
    if statuses != expected:
        raise ValueError(f"Unexpected network return statuses: {statuses}")

    categories = database.execute("""
        SELECT SUM(encounter_count), SUM(return_count_excluding_urgent_care),
               SUM(encounter_count) FILTER (WHERE encounter_class = 'urgentcare'),
               SUM(no_observed_return_count) FILTER (WHERE encounter_class <> 'urgentcare'),
               SUM(unknown_return_status_count) FILTER (WHERE encounter_class <> 'urgentcare')
        FROM agg_encounter_utilization_monthly
    """).fetchone()
    if categories != (9, 3, 2, 3, 1):
        raise ValueError(f"Unexpected reporting categories: {categories}")


def main():
    dbt = shutil.which("dbt", path=str(Path(sys.executable).parent))
    if not dbt:
        raise SystemExit("Install requirements.txt in the active virtual environment first.")
    with TemporaryDirectory(prefix="encounter-demo-") as temp:
        workspace = Path(temp)
        prepare_demo(workspace)
        subprocess.run([sys.executable, "scripts/register_sources.py"], cwd=workspace, check=True)
        subprocess.run([dbt, "build", "--profiles-dir", "."], cwd=workspace, check=True)
        check_report_lineage(workspace)
        with duckdb.connect(str(workspace / "healthcare.duckdb"), read_only=True) as database:
            check_answers(database)
    print("Verified 9 encounters, $900 in claims and 3 returns among 6 eligible encounters.")
    print("Verified dbt lineage from agg_encounter_utilization_monthly to Encounter Activity.")


if __name__ == "__main__":
    main()
