

SELECT
    m.patient_id AS medication_patient_id,
    e.patient_id AS encounter_patient_id,
    m.encounter_id,
    m.medication_code,
    m.medication_start_at

FROM {{ ref('stg_medications') }} AS m

INNER JOIN {{ ref('stg_encounters') }} AS e
    ON m.encounter_id = e.encounter_id

WHERE m.patient_id IS DISTINCT FROM e.patient_id
