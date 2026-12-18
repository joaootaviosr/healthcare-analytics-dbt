# Healthcare analytics | Measuring repeat visits across a care network

I built a dbt pipeline and a Power BI report to measure encounter volume, repeat visits and growth across **8,600,140 synthetic healthcare encounters**. The hardest decision was defining a return when 39.06% of encounters with recent prior contact had no recorded reason.

**DuckDB · SQL · dbt · Power BI · DAX · HTML/SVG**

![Power BI encounter activity dashboard with visit totals, growth, trends and class distribution](docs/encounters.webp)

The screenshot covers January 2002 through March 2021. Its 4,161,667 encounters and 75.22% return rate reflect that selection. The full-extract totals below come from the original local project. The nine-visit demo runs the same dbt models with small synthetic inputs. The original Parquet files and Power BI workbook stay local.

## Try it without the source extract

From the repository root, use a clean Python 3.12 environment. In Windows PowerShell run

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe demo/verify.py
```

On macOS or Linux, run

```bash
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python demo/verify.py
```

The [demo](demo/verify.py) builds ten synthetic Parquet sources in a temporary directory, registers them, runs dbt and compares the results with known answers. It cleans up the temporary database on exit.

The demo builds **18 models and runs 138 data tests**. Expect nine encounters, $900 in claims and three returns among six eligible visits. Two urgent care visits and one visit with insufficient history fall outside the denominator.

## Pull request checks

The [GitHub Actions workflow](.github/workflows/dbt-ci.yml) runs the same demo on pull requests targeting `main`. The **Verify encounter pipeline** check builds the models in a temporary DuckDB database and checks the nine expected classifications, including a return exactly six months after a previous visit. It also verifies that the [Power BI exposure](healthcare_dbt/models/exposures.yml) depends directly on the monthly aggregate.

Run `python demo/verify.py` from the repository root in the project environment to reproduce the check. The full source extract and Power BI refresh require separate [reporting checks](docs/reporting.md).

## Follow one encounter through the pipeline

| Stage | Grain | Decision |
|---|---|---|
| Staging | Source record | Standardize field names, identifiers, types and missing values. |
| Intermediate summaries | One row per encounter with activity in each child model | Summarize procedures and medications independently before joining. |
| `fct_encounters` | One encounter | Preserve visits with no child records. Link organizations, providers and payers through tested keys. |
| `int_encounter_return_status` | One encounter | Use patient history to classify prior network contact before applying report filters. |
| `agg_encounter_utilization_monthly` | One month and encounter class | Carry counts into Power BI so rates can be recomputed for each selection. |
| Power BI | Analyst selection | Calculate class share, return rate and growth using DAX. Render the cards, trends and distribution with HTML and SVG. |

A visit with two procedures and three medication records would produce six rows in a direct join. A $100 claim could then appear as $600. The two summaries preserve one visit and one claim. [Dimensional model, relationship diagram and example SQL](docs/dimensional-model.md)

The [restricted marts folder](healthcare_dbt/models/marts/restricted/) groups the fact, dimensions and [monthly aggregate](healthcare_dbt/models/marts/restricted/agg_encounter_utilization_monthly.sql). The folder documents intended use. The demo builds all relations in DuckDB’s `main` schema and does not enforce access controls.

## What counts as a return?

A return means the same patient had a previous recorded encounter ending within six calendar months before the current visit started. The dashboard groups current urgent care separately. Emergency encounters remain eligible. A patient can make several successive returns. [Decision, assumptions and source references](docs/returns.md)

| Check | Result |
|---|---:|
| Encounters with prior network contact | 6,376,427 |
| Of those, current urgent care | 522,270 |
| Returns in the dashboard numerator | 5,854,157 |
| All current urgent care encounters | 561,690 |
| Unknown network status across all classes | 60 |

The return rate divides eligible return encounters by eligible encounters with known status. It measures the share of visits. One patient can contribute several visits. [Power BI definitions and validation queries](docs/reporting.md)

## Build with a local extract

Place the ten Parquet files under `healthcare_dbt/data/raw/`, using the names in the [source declarations](healthcare_dbt/models/staging/_sources.yml) plus the `.parquet` suffix. For example, `encounters.parquet` must have the fields used by [stg_encounters](healthcare_dbt/models/staging/stg_encounters.sql). The [data dictionary](healthcare_dbt/docs/data_dictionary.md) records the source inventory and profiling decisions.

After the Windows setup above, run these commands from the repository root in a fresh checkout. Close any open DuckDB UI session before building. The example profile uses UTC. Check the time zone against the original extract before comparing month boundaries. Registration uses absolute file paths, so rerun it after moving the data.

```powershell
Set-Location healthcare_dbt
if (!(Test-Path profiles.yml)) { Copy-Item profiles.example.yml profiles.yml }
..\.venv\Scripts\python.exe scripts/register_sources.py
..\.venv\Scripts\dbt.exe debug --profiles-dir .
..\.venv\Scripts\dbt.exe build --profiles-dir .
..\.venv\Scripts\dbt.exe docs generate --profiles-dir .
..\.venv\Scripts\dbt.exe docs serve --profiles-dir .
```

For Power BI, point a compatible 64-bit DuckDB ODBC data source at the local `healthcare.duckdb` file. The original connection used the name `HealthcareAnalytics`. Import the [report columns](docs/reporting.md) from `agg_encounter_utilization_monthly`. The report uses a month range, class selector and a disconnected time-grain table. The preview and metric definitions document the report independently of the local Power BI file.

## Validation and limits

The original full-extract dimensional build covered 16 models and 130 tests. **126 tests passed, four warned and zero errored.** The warnings concerned 6,115 medication date results, seven procedure date results and two missing organization attributes. These warrant review for analyses using those fields.

In the original local project, later checks covered the return model and monthly aggregate separately. All four return-model tests passed. Monthly counts reconciled to 8,600,140 encounters with zero status or urgent-care exclusion mismatches. The earlier build counts cover the dimensional stage only.

A contributor audit found **765 month/class groups containing one patient**, spanning 1,942 visits. The aggregate reduces the detail exposed, but these groups still describe individual activity. This portfolio uses synthetic data. Access enforcement, disclosure controls and a formal de-identification assessment remain outside the demonstrated work. [Privacy decisions and proposed marts](docs/roadmap.md)

## Release scope

Remaining work includes confirming the last complete source month, reviewing small groups across releases and removing unused fields from the reporting import. A visit-status slicer remains a prototype until every affected visual reconciles. The planned patient activity, finance, reason and origin marts are documented separately.
