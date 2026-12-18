# How to read and check the report

## Trace the dashboard in dbt

The [Encounter Activity exposure](../healthcare_dbt/models/exposures.yml) records the Power BI report's dependency on `agg_encounter_utilization_monthly`. Before changing a model, use the following command from `healthcare_dbt` with the project environment active and the local profile configured.

```shell
dbt ls --profiles-dir . --select "+exposure:encounter_activity" --resource-type model
```

This lists the upstream models, including the encounter fact and return classification. The demo checks the generated dbt manifest and fails if the dashboard is missing or its direct dependency changes. When the report's inputs change intentionally, update the exposure and the check together. Verify column changes and DAX measures in Power BI after a refresh.

## Report inputs

The screenshot uses the original three-filter report. The workbook is local. To inspect the reporting inputs independently, run this query in the example database. The report uses no patient identifier, procedure count or medication count.

```sql
SELECT encounter_month, encounter_class, encounter_count,
       return_count_excluding_urgent_care, no_observed_return_count,
       unknown_return_status_count
FROM agg_encounter_utilization_monthly;
```

The report's disconnected time selector maps Month, Quarter, Semester, Year and Decade to 1, 3, 6, 12 and 120 months. Use the start of a month in the range control. A selection starting halfway through a month can exclude that month's row.

## What belongs in each layer

dbt resolves patient history once, across all dates and organizations in the extract. A patient seen in December can count as a return in January even if the report starts in January. Classifying after the date filter would lose that history. The monthly table supports calendar-month reporting. Daily precision would require another source grain.

Power BI computes ratios after filtering. For example, 90 returns in 100 visits and one return in ten visits combine to 91/110, or 82.73%. Averaging 90% and 10% would yield 50%. The HTML measures format the output. The trend visual still reads the status columns directly, which matters if a new filter is introduced.

| Measure | Definition |
|---|---|
| Total encounters | Sum of encounter_count across selected month/class rows. |
| Class share | Class count divided by the total for the classes selected by the analyst. |
| Return rate | Returns excluding current urgent care divided by those returns plus non-urgent encounters with no observed return. Unknown status is excluded. A selection with no eligible denominator has no rate. |
| Dynamic growth | Change divided by prior volume for consecutive windows of 1, 3, 6, 12 or 120 months ending in the selected reference month. |
| Rolling 12M growth | Same calculation with a 12-month window regardless of chart grain. |
| Net encounter change | Current count minus previous count. Shown for Year because the two percentage windows then coincide. |

The growth calculation looks before the slicer's start date when needed. It retains class filters and uses a common end month across classes. A missing history month or zero comparison denominator produces a blank growth value. A month with some records can still be incomplete. February 2026 needs a source coverage check.

Trend bars use calendar boundaries. With August selected as the ending month, quarterly growth compares June–August to March–May. The last calendar-quarter bar includes July and August only. Asterisks flag partially selected periods. Charts show at most 24 periods. The total card covers the full selection.

## Reconcile in DuckDB

Run these queries in the same time zone as the build. For the sample profile, set `SET TimeZone='UTC'` in the query session. Compare the first result with the four report categories. Urgent care takes precedence over return status.

```sql
WITH totals AS (
    SELECT
        SUM(encounter_count) AS encounters,
        SUM(return_count_excluding_urgent_care) AS returns,
        SUM(CASE WHEN encounter_class = 'urgentcare' THEN encounter_count ELSE 0 END) AS urgent,
        SUM(CASE WHEN encounter_class <> 'urgentcare' THEN no_observed_return_count ELSE 0 END) AS no_return,
        SUM(CASE WHEN encounter_class <> 'urgentcare' THEN unknown_return_status_count ELSE 0 END) AS unknowns
    FROM agg_encounter_utilization_monthly
)
SELECT *,
       encounters - (returns + urgent + no_return + unknowns) AS unexplained,
       ROUND(100.0 * returns / NULLIF(returns + no_return, 0), 2) AS return_pct
FROM totals;
```

For the recorded snapshot, expect zero unexplained encounters. With all classes selected and December 2025 as the reference month, expect 474,115 encounters in 2025 and 469,213 in 2024. That gives +4,902 and +1.04%. Switching to Quarter gives 118,746 in Q4 versus 119,456 in Q3, or −0.59%. Rolling 12M growth stays at +1.04%.

```sql
SELECT YEAR(encounter_month) AS visit_year,
       QUARTER(encounter_month) AS visit_quarter,
       SUM(encounter_count) AS encounters
FROM agg_encounter_utilization_monthly
WHERE encounter_month >= DATE '2024-01-01'
  AND encounter_month < DATE '2026-01-01'
GROUP BY GROUPING SETS (
    (YEAR(encounter_month)),
    (YEAR(encounter_month), QUARTER(encounter_month))
)
ORDER BY visit_year, visit_quarter NULLS FIRST;
```

## Contributor audit

Use the same time zone and month boundary as the aggregate. This query counts people inside each group. Adding these patient counts across groups would count some people repeatedly.

```sql
WITH groups_by_month AS (
    SELECT DATE_TRUNC('month', encounter_start) AS visit_month,
           encounter_class,
           COUNT(*) AS encounters,
           COUNT(DISTINCT patient_id) AS contributors
    FROM fct_encounters
    WHERE patient_id IS NOT NULL
    GROUP BY 1, 2
)
SELECT COUNT(*) AS single_patient_groups, SUM(encounters) AS encounters
FROM groups_by_month
WHERE contributors = 1;
```

The earlier organization/month audit found 1,004,146 encounters in single-patient groups. The month/class audit found 1,942. The grouping dimensions differ, so each result answers a different disclosure question.
