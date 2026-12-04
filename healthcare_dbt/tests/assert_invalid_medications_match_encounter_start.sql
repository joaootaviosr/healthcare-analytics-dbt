
SELECT
    m.patient_id,
    m.encounter_id,
    m.medication_code,
    m.medication_start_at,
    m.medication_end_at,
    e.encounter_start

FROM {{ ref('stg_medications') }} AS m

INNER JOIN {{ ref('stg_encounters') }} AS e
    ON m.encounter_id = e.encounter_id

WHERE
    -- Focus on the known date anomalies
    m.medication_end_at < m.medication_start_at

    -- Identify deviations from the observed pattern
    AND m.medication_start_at
        IS DISTINCT FROM e.encounter_start
