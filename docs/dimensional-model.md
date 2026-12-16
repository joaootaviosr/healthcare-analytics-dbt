# Encounter fact and dimensions

```mermaid
erDiagram
    dim_organizations ||--o{ fct_encounters : hosts
    dim_providers ||--o{ fct_encounters : provides
    dim_payers ||--o{ fct_encounters : classifies
    dim_organizations ||--o{ dim_providers : affiliation
    fct_encounters {
        string encounter_id PK
        string organization_id FK
        string provider_id FK
        string payer_id FK
        string patient_id
        timestamp encounter_start
        timestamp encounter_end
    }
    dim_organizations {
        string organization_id PK
        string organization_name
        string city
        string state
    }
    dim_providers {
        string provider_id PK
        string organization_id FK
        string provider_name
        string specialty
    }
    dim_payers {
        string payer_id PK
        string payer_name
        string ownership_type
    }
```

The diagram shows selected fields and logical relationships. dbt tests validate keys and references. The diagram makes no assumption about database-enforced constraints.

| Model | One row represents | Analytical role |
|---|---|---|
| `fct_encounters` | One encounter identified by `encounter_id` | Timing, encounter class, reason, costs, coverage and utilization |
| `dim_organizations` | One organization | Facility name and location. Patient residence is a separate concept. |
| `dim_providers` | One provider | Specialty and source-reported organizational affiliation |
| `dim_payers` | One payer or payer category | Payer name and ownership, including `NO_INSURANCE` |

### Why keep classification on the encounter?

`encounter_class`, `encounter_code` and `encounter_description` describe the visit. `reason_code` and `reason_description` describe why it occurred. Two visits of the same type can have different reasons. Keeping these attributes on each encounter lets analysts compare service use and return visits without an extra join. The trade-off is repeated labels. A shared classification hierarchy across several fact tables would justify revisiting this choice.

A separate publication decision determines which categories and time periods business users can see. Moving a detailed code into a dimension would still expose it through a join.

### Which organization should a report use?

The fact table forms a star with an additional relationship between providers and organizations. For activity by facility, join directly on `fct_encounters.organization_id`. The organization on `dim_providers` describes affiliation. Using it to assign encounters could change historical facility totals if a provider changes affiliation. In a BI model, keep the direct encounter path active and give provider affiliation a separate role if needed.

### Keys and history

The dimensions use source identifiers. The recorded dimensional build verified that the three dimension keys are unique and populated, and that encounter references resolve. The current dimensions reflect the latest source attributes (Type 1 behavior). Historical encounters can therefore appear under a provider's updated specialty. Answering questions about specialty at the time of care would require dated source history and an effective-dated dimension design.

The fact retains `patient_id` to link visits for repeat-use analysis. There is no patient dimension. A table containing only that same key would add no descriptive attributes. Any future patient attributes need a defined analytical purpose and access policy.

## How the model avoids double counting

Consider a single encounter with two procedures, three medication records and a $100 claim. Joining both detail tables directly by encounter produces six rows. Summing the claim would yield $600.

1. `int_procedures_by_encounter` groups procedure records by encounter.
2. `int_medications_by_encounter` independently groups medication records by encounter.
3. `fct_encounters` left joins both summaries to staged encounters. Missing child counts become zero, preserving encounters with no associated activity.

The example now contributes one encounter, two procedures, three medication records and $100 in claim cost.

| Measure | Correct aggregation |
|---|---|
| Encounter volume | Sum `encounter_count`, which equals one on every fact row. |
| Procedures and medication records | Sum `procedure_count` and `medication_record_count` separately. |
| Distinct codes | The fact stores distinct counts within each encounter. For unique codes across a period, count distinct codes from the corresponding detail records. |
| Unique patients | Count distinct non-null patient IDs at the requested reporting grain. A patient may appear in several groups. |
| Claim cost and coverage | Sum each encounter measure once. Keep payer-wide reported totals in staging to avoid repeating them across encounters. Neither measure establishes actual patient payments or provider profit. |

## Example analysis

Compare average procedure volume by provider specialty and payer ownership. Encounters without procedures contribute zero to the average. Run this query in the local development database after building the models.

```sql
SELECT
    p.specialty,
    y.ownership_type,
    COUNT(*) AS encounters,
    SUM(e.procedure_count) AS procedures,
    ROUND(AVG(e.procedure_count), 2) AS procedures_per_encounter
FROM main.fct_encounters AS e
JOIN main.dim_providers AS p ON e.provider_id = p.provider_id
JOIN main.dim_payers AS y ON e.payer_id = y.payer_id
GROUP BY p.specialty, y.ownership_type
ORDER BY encounters DESC;
```

This example relies on the tested many-to-one joins. The results are for local analysis and require disclosure review before sharing.
