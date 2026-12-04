WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'encounters') }}

),

standardized AS (

    SELECT
        -- Identifiers
        CAST(Id AS VARCHAR) AS encounter_id,
        CAST(PATIENT AS VARCHAR) AS patient_id,
        CAST(ORGANIZATION AS VARCHAR) AS organization_id,
        CAST(PROVIDER AS VARCHAR) AS provider_id,
        CAST(PAYER AS VARCHAR) AS payer_id,

        -- Dates
        CAST("START" AS TIMESTAMPTZ) AS encounter_start,
        CAST("STOP" AS TIMESTAMPTZ) AS encounter_end,

        -- Encounter classification
        NULLIF(TRIM(ENCOUNTERCLASS), '') AS encounter_class,
        CAST(CODE AS BIGINT) AS encounter_code,
        NULLIF(TRIM(DESCRIPTION), '') AS encounter_description,

        -- Financial information
        CAST(BASE_ENCOUNTER_COST AS DOUBLE) AS base_encounter_cost,
        CAST(TOTAL_CLAIM_COST AS DOUBLE) AS total_claim_cost,
        CAST(PAYER_COVERAGE AS DOUBLE) AS payer_coverage,

        -- Reason for encounter
        CAST(REASONCODE AS BIGINT) AS reason_code,
        NULLIF(TRIM(REASONDESCRIPTION), '') AS reason_description

    FROM source

)

SELECT *
FROM standardized