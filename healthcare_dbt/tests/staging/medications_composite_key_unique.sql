SELECT
    patient_id,
    encounter_id,
    medication_code,
    medication_start_at,
    medication_end_at,
    COUNT(*) AS record_count

FROM {{ ref('stg_medications') }}

GROUP BY
    patient_id,
    encounter_id,
    medication_code,
    medication_start_at,
    medication_end_at

HAVING COUNT(*) > 1
