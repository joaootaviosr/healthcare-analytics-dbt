
WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'conditions') }}

),

standardized AS (

    SELECT
        -- Patient and encounter references
        CAST(PATIENT AS VARCHAR) AS patient_id,
        CAST(ENCOUNTER AS VARCHAR) AS encounter_id,

        -- Condition identification
        CAST(CODE AS VARCHAR) AS condition_code,
        NULLIF(TRIM(DESCRIPTION), '') AS condition_description,

        -- Condition dates
        CAST("START" AS DATE) AS condition_start_date,
        CAST("STOP" AS DATE) AS condition_end_date

    FROM source

)

SELECT *
FROM standardized
