
WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'procedures') }}

),

standardized AS (

    SELECT
        -- Patient and encounter references
        CAST(PATIENT AS VARCHAR) AS patient_id,
        CAST(ENCOUNTER AS VARCHAR) AS encounter_id,

        -- Procedure information
        CAST(CODE AS VARCHAR) AS procedure_code,
        NULLIF(TRIM(DESCRIPTION), '') AS procedure_description,

        -- Procedure timestamps
        CAST(START AS TIMESTAMPTZ) AS procedure_start_at,
        CAST(STOP AS TIMESTAMPTZ) AS procedure_end_at,

        -- Financial information
        CAST(BASE_COST AS DOUBLE) AS procedure_base_cost,

        -- Clinical reason
        CAST(REASONCODE AS VARCHAR) AS reason_code,
        NULLIF(TRIM(REASONDESCRIPTION), '') AS reason_description

    FROM source

)

SELECT *
FROM standardized
