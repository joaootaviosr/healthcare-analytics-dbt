
WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'providers') }}

),

standardized AS (

    SELECT
        -- Provider identification
        CAST(Id AS VARCHAR) AS provider_id,
        CAST(ORGANIZATION AS VARCHAR) AS organization_id,
        NULLIF(TRIM(NAME), '') AS provider_name,

        -- Professional information
        NULLIF(TRIM(SPECIALITY), '') AS specialty,

        -- Geographic information
        NULLIF(TRIM(ADDRESS), '') AS street_address,
        NULLIF(TRIM(CITY), '') AS city,
        NULLIF(TRIM(STATE), '') AS state,
        CASE
            WHEN ZIP IS NULL THEN NULL
            ELSE LPAD(CAST(ZIP AS VARCHAR), 5, '0')
        END AS zip_code,
        CAST(LAT AS DOUBLE) AS latitude,
        CAST(LON AS DOUBLE) AS longitude,

        -- Source-reported activity
        CAST(ENCOUNTERS AS BIGINT) AS reported_encounters,
        CAST(PROCEDURES AS BIGINT) AS reported_procedures

    FROM source

)

SELECT *
FROM standardized
