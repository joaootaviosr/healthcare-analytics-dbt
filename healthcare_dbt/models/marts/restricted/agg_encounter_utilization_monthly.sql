{{ config(materialized='table') }}

WITH encounters AS (

    SELECT
        CAST(DATE_TRUNC('month', e.encounter_start) AS DATE) AS encounter_month,
        e.encounter_class,
        e.procedure_count,
        e.medication_record_count,
        r.network_return_status

    FROM {{ ref('fct_encounters') }} AS e
    LEFT JOIN {{ ref('int_encounter_return_status') }} AS r
        ON e.encounter_id = r.encounter_id

)

SELECT
    encounter_month,
    encounter_class,

    -- Encounter volume
    COUNT(*) AS encounter_count,

    -- Procedure and medication activity
    SUM(procedure_count) AS procedure_count,
    COUNT(*) FILTER (WHERE procedure_count > 0) AS encounters_with_procedure,
    SUM(medication_record_count) AS medication_record_count,
    COUNT(*) FILTER (WHERE medication_record_count > 0)
        AS encounters_with_medication_record,

    -- Prior network contact across all encounter classes
    COUNT(*) FILTER (WHERE network_return_status = 'observed_return')
        AS observed_network_return_count,
    COUNT(*) FILTER (WHERE network_return_status = 'no_observed_return')
        AS no_observed_return_count,
    COUNT(*) FILTER (WHERE network_return_status = 'unknown')
        AS unknown_return_status_count,

    -- Business metric excludes current urgent-care visits
    COUNT(*) FILTER (
        WHERE network_return_status = 'observed_return'
          AND encounter_class <> 'urgentcare'
    ) AS return_count_excluding_urgent_care

FROM encounters
GROUP BY encounter_month, encounter_class
