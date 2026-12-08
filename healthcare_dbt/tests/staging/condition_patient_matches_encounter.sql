
SELECT
    c.patient_id AS condition_patient_id,
    e.patient_id AS encounter_patient_id,
    c.encounter_id,
    c.condition_code,
    c.condition_start_date

FROM {{ ref('stg_conditions') }} AS c

INNER JOIN {{ ref('stg_encounters') }} AS e
    ON c.encounter_id = e.encounter_id

WHERE c.patient_id IS DISTINCT FROM e.patient_id
