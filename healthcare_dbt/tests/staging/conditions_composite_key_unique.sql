
SELECT
    patient_id,
    encounter_id,
    condition_code,
    condition_start_date,
    COUNT(*) AS record_count

FROM {{ ref('stg_conditions') }}

GROUP BY
    patient_id,
    encounter_id,
    condition_code,
    condition_start_date

HAVING COUNT(*) > 1
