WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'patients') }}

),

standardized AS (

    SELECT
        -- Patient identifier
        CAST(Id AS VARCHAR) AS patient_id,

        -- Demographics
        CAST(BIRTHDATE AS DATE) AS birth_date,
        CAST(DEATHDATE AS DATE) AS death_date,
        NULLIF(TRIM(GENDER), '') AS gender,
        NULLIF(TRIM(RACE), '') AS race,
        NULLIF(TRIM(ETHNICITY), '') AS ethnicity,
        NULLIF(TRIM(MARITAL), '') AS marital_status,

        -- Geographic information
        NULLIF(TRIM(CITY), '') AS city,
        NULLIF(TRIM(STATE), '') AS state,
        NULLIF(TRIM(COUNTY), '') AS county,
        CAST(FIPS AS BIGINT) AS county_fips,
        NULLIF(TRIM(ZIP), '') AS zip_code,

        -- Financial information
        CAST(INCOME AS BIGINT) AS income,
        CAST(HEALTHCARE_EXPENSES AS DOUBLE) AS healthcare_expenses,
        CAST(HEALTHCARE_COVERAGE AS DOUBLE) AS healthcare_coverage

    FROM source

)

SELECT *
FROM standardized