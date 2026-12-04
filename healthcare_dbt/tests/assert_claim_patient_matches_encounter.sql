
SELECT
    c.claim_id,
    c.encounter_id,
    c.patient_id AS claim_patient_id,
    e.patient_id AS encounter_patient_id

FROM {{ ref('stg_claims') }} AS c

INNER JOIN {{ ref('stg_encounters') }} AS e
    ON c.encounter_id = e.encounter_id

WHERE c.patient_id IS DISTINCT FROM e.patient_id
