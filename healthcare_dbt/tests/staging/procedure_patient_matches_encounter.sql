
SELECT
    p.patient_id AS procedure_patient_id,
    e.patient_id AS encounter_patient_id,
    p.encounter_id,
    p.procedure_code,
    p.procedure_start_at

FROM {{ ref('stg_procedures') }} AS p

INNER JOIN {{ ref('stg_encounters') }} AS e
    ON p.encounter_id = e.encounter_id

WHERE p.patient_id IS DISTINCT FROM e.patient_id
