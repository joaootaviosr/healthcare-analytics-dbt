{{ config(materialized='table') }}

SELECT
    CAST(DATE_TRUNC('month', e.encounter_start) AS DATE) AS encounter_month,
    e.encounter_class,
    COUNT(*) AS encounter_count,
    COUNT(*) FILTER (WHERE s.network_return_status = 'observed_return')
        AS observed_network_return_count,
    COUNT(*) FILTER (WHERE s.network_return_status = 'no_observed_return')
        AS no_observed_return_count,
    COUNT(*) FILTER (WHERE s.network_return_status = 'unknown')
        AS unknown_return_status_count,
    COUNT(*) FILTER (
        WHERE s.network_return_status = 'observed_return'
          AND e.encounter_class <> 'urgentcare'
    ) AS return_count_excluding_urgent_care,
    SUM(e.procedure_count) AS procedure_count,
    SUM(e.medication_record_count) AS medication_record_count,
    COUNT(*) FILTER (WHERE e.procedure_count > 0) AS encounters_with_procedure,
    COUNT(*) FILTER (WHERE e.medication_record_count > 0) AS encounters_with_medication_record

FROM {{ ref('fct_encounters') }} AS e

LEFT JOIN {{ ref('int_encounter_return_status') }} AS s
    ON e.encounter_id = s.encounter_id

GROUP BY 1, 2
