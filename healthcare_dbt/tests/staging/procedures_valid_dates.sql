
{{ config(severity='warn') }}

SELECT
    patient_id,
    encounter_id,
    procedure_code,
    procedure_start_at,
    procedure_end_at

FROM {{ ref('stg_procedures') }}

WHERE procedure_end_at < procedure_start_at
