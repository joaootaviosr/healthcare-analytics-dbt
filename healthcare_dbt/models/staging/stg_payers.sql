
WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'payers') }}

),

standardized AS (

    SELECT
        -- Payer identification
        CAST(Id AS VARCHAR) AS payer_id,
        NULLIF(TRIM(NAME), '') AS payer_name,
        NULLIF(TRIM(OWNERSHIP), '') AS ownership_type,

        -- Corporate location
        NULLIF(TRIM(CITY), '') AS headquarters_city,
        NULLIF(TRIM(STATE_HEADQUARTERED), '') AS headquarters_state,

        -- Source-reported financial information
        CAST(AMOUNT_COVERED AS DOUBLE) AS reported_amount_covered,
        CAST(AMOUNT_UNCOVERED AS DOUBLE) AS reported_amount_uncovered,
        CAST(REVENUE AS DOUBLE) AS reported_revenue,

        -- Source-reported healthcare activity
        CAST(COVERED_ENCOUNTERS AS BIGINT) AS reported_covered_encounters,
        CAST(UNCOVERED_ENCOUNTERS AS BIGINT) AS reported_uncovered_encounters,
        CAST(COVERED_PROCEDURES AS BIGINT) AS reported_covered_procedures,
        CAST(UNCOVERED_PROCEDURES AS BIGINT) AS reported_uncovered_procedures,

        -- Enrollment information
        CAST(UNIQUE_CUSTOMERS AS BIGINT) AS reported_unique_customers,
        CAST(MEMBER_MONTHS AS BIGINT) AS reported_member_months

    FROM source

)

SELECT *
FROM standardized
