
{{ config(materialized='view') }}

WITH procedures AS (

    SELECT
        encounter_id,
        procedure_code

    FROM {{ ref('stg_procedures') }}

),

aggregated AS (

    SELECT
        encounter_id,

        COUNT(*) AS procedure_count,

        COUNT(DISTINCT procedure_code)
            AS distinct_procedure_codes

    FROM procedures

    GROUP BY encounter_id

)

SELECT *
FROM aggregated
