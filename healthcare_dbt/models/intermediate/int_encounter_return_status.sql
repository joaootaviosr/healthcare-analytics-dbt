WITH encounters AS (

    SELECT
        encounter_id,
        patient_id,
        encounter_start,
        encounter_end
    FROM {{ ref('stg_encounters') }}

),

observation_period AS (

    SELECT MIN(encounter_start) AS observed_from
    FROM encounters

),

visit_history AS (

    SELECT
        current_visit.encounter_id,
        current_visit.patient_id,
        current_visit.encounter_start,
        prior_visit.encounter_end AS previous_encounter_end
    FROM encounters AS current_visit
    ASOF LEFT JOIN encounters AS prior_visit
        ON current_visit.patient_id = prior_visit.patient_id
       AND current_visit.encounter_start > prior_visit.encounter_end

),

lookback AS (

    SELECT
        encounter_id,
        patient_id,
        encounter_start,
        previous_encounter_end,
        encounter_start
            - INTERVAL '1 month' * {{ var('return_lookback_months', 6) }}
            AS lookback_start
    FROM visit_history

)

SELECT
    encounter_id,
    previous_encounter_end,
    CASE
        WHEN patient_id IS NULL OR encounter_start IS NULL
            THEN 'unknown'
        WHEN previous_encounter_end >= lookback_start
            THEN 'observed_return'
        WHEN lookback_start < observed_from
            THEN 'unknown'
        ELSE 'no_observed_return'
    END AS network_return_status
FROM lookback
CROSS JOIN observation_period