
WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'medications') }}

),

standardized AS (

    SELECT
        -- Patient, encounter, and payer references
        CAST(PATIENT AS VARCHAR) AS patient_id,
        CAST(ENCOUNTER AS VARCHAR) AS encounter_id,
        CAST(PAYER AS VARCHAR) AS payer_id,

        -- Medication information
        CAST(CODE AS VARCHAR) AS medication_code,
        NULLIF(TRIM(DESCRIPTION), '') AS medication_description,

        -- Medication timestamps
        CAST(START AS TIMESTAMPTZ) AS medication_start_at,
        CAST(STOP AS TIMESTAMPTZ) AS medication_end_at,

        -- Financial and dispensing information
        CAST(BASE_COST AS DOUBLE) AS medication_base_cost,
        CAST(PAYER_COVERAGE AS DOUBLE) AS payer_coverage,
        CAST(DISPENSES AS BIGINT) AS dispenses,
        CAST(TOTALCOST AS DOUBLE) AS medication_total_cost,

        -- Clinical reason
        CAST(REASONCODE AS VARCHAR) AS reason_code,
        NULLIF(TRIM(REASONDESCRIPTION), '') AS reason_description

    FROM source

)

SELECT *
FROM standardized
