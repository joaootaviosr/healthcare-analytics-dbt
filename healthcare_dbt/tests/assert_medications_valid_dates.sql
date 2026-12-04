
{{ config(severity='warn') }}

SELECT
    patient_id,
    encounter_id,
    medication_code,
    medication_start_at,
    medication_end_at

FROM {{ ref('stg_medications') }}

WHERE medication_end_at < medication_start_at
