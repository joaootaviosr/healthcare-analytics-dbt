
SELECT
    patient_id,
    encounter_id,
    condition_code,
    condition_start_date,
    condition_end_date

FROM {{ ref('stg_conditions') }}

WHERE condition_end_date < condition_start_date
