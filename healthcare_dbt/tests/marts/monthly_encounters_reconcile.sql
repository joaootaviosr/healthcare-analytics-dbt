-- Compare counts with the encounter fact independently of the status join.
WITH expected AS (

    SELECT
        CAST(DATE_TRUNC('month', encounter_start) AS DATE) AS encounter_month,
        encounter_class,
        COUNT(*) AS encounters,
        SUM(procedure_count) AS procedures,
        SUM(medication_record_count) AS medications,
        COUNT(*) FILTER (WHERE procedure_count > 0) AS visits_with_procedures,
        COUNT(*) FILTER (WHERE medication_record_count > 0) AS visits_with_medications

    FROM {{ ref('fct_encounters') }}
    GROUP BY 1, 2

),

actual AS (

    SELECT
        *,
        COUNT(*) OVER (PARTITION BY encounter_month, encounter_class) AS group_rows

    FROM {{ ref('agg_encounter_utilization_monthly') }}

)

SELECT encounter_month, encounter_class
FROM expected
FULL OUTER JOIN actual USING (encounter_month, encounter_class)
WHERE group_rows IS DISTINCT FROM 1
   OR encounters IS DISTINCT FROM encounter_count
   OR procedures IS DISTINCT FROM procedure_count
   OR medications IS DISTINCT FROM medication_record_count
   OR visits_with_procedures IS DISTINCT FROM encounters_with_procedure
   OR visits_with_medications IS DISTINCT FROM encounters_with_medication_record
   OR encounter_count IS DISTINCT FROM
      (observed_network_return_count + no_observed_return_count + unknown_return_status_count)
   OR return_count_excluding_urgent_care IS DISTINCT FROM
      CASE WHEN encounter_class = 'urgentcare' THEN 0 ELSE observed_network_return_count END
