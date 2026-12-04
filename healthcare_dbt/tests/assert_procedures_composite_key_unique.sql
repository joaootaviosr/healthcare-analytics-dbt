
SELECT
    patient_id,
    encounter_id,
    procedure_code,
    procedure_start_at,
    COUNT(*) AS record_count

FROM {{ ref('stg_procedures') }}

GROUP BY
    patient_id,
    encounter_id,
    procedure_code,
    procedure_start_at

HAVING COUNT(*) > 1

