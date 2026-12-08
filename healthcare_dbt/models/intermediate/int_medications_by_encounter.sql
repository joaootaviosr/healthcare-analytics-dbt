
{{ config(materialized='view') }}

WITH medications AS (

    SELECT
        encounter_id,
        medication_code

    FROM {{ ref('stg_medications') }}

),

aggregated AS (

    SELECT
        encounter_id,
        COUNT(*) AS medication_record_count,
        COUNT(DISTINCT medication_code)
            AS distinct_medication_codes

    FROM medications

    GROUP BY encounter_id

)

SELECT *
FROM aggregated
