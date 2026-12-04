
WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'payer_transitions') }}

),

standardized AS (

    SELECT
        -- Patient reference
        CAST(PATIENT AS VARCHAR) AS patient_id,

        -- Insurance coverage period
        CAST(START_DATE AS TIMESTAMPTZ) AS coverage_start_at,
        CAST(END_DATE AS TIMESTAMPTZ) AS coverage_end_at,

        -- Insurance providers
        CAST(PAYER AS VARCHAR) AS payer_id,
        NULLIF(
            TRIM(CAST(SECONDARY_PAYER AS VARCHAR)), ''
        ) AS secondary_payer_id,

        -- Coverage ownership
        NULLIF(
            TRIM(PLAN_OWNERSHIP), ''
        ) AS plan_ownership_type

        -- Excluded from general staging:
        -- MEMBERID: insurance membership identifier
        -- OWNER_NAME: policyholder's personal name

    FROM source

)

SELECT *
FROM standardized
