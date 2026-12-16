{{ config(materialized='table') }}

-- One result per visit. Only completed stays strictly before the current
-- start qualify. The last visit by start time may still be in progress.
WITH visits AS (

    SELECT
        encounter_id,
        patient_id,
        encounter_start,
        encounter_end,
        MIN(encounter_start) OVER () AS history_start

    FROM {{ ref('stg_encounters') }}

),

completed AS (

    SELECT patient_id, encounter_end
    FROM visits
    WHERE encounter_end >= encounter_start

),

prior_contact AS (

    SELECT
        current_visit.encounter_id,
        current_visit.encounter_start - INTERVAL '6 months' AS window_start,
        current_visit.history_start,
        prior.encounter_end AS prior_end

    FROM visits AS current_visit

    ASOF LEFT JOIN completed AS prior
        ON current_visit.patient_id = prior.patient_id
       AND current_visit.encounter_start > prior.encounter_end

)

SELECT
    encounter_id,
    CASE
        WHEN prior_end >= window_start THEN 'observed_return'
        WHEN window_start IS NULL OR window_start < history_start THEN 'unknown'
        ELSE 'no_observed_return'
    END AS network_return_status

FROM prior_contact
