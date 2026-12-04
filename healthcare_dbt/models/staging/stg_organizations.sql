WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'organizations') }}

),

standardized AS (

    SELECT
        -- Organization identification
        CAST(Id AS VARCHAR) AS organization_id,
        NULLIF(TRIM(NAME), '') AS organization_name,

        -- Geographic information
        NULLIF(TRIM(ADDRESS), '') AS street_address,
        NULLIF(TRIM(CITY), '') AS city,
        NULLIF(TRIM(STATE), '') AS state,
        LPAD(CAST(ZIP AS VARCHAR), 5, '0') AS zip_code,
        CAST(LAT AS DOUBLE) AS latitude,
        CAST(LON AS DOUBLE) AS longitude,

        -- Contact information
        NULLIF(TRIM(PHONE), '') AS phone_number,

        -- Operational and financial information
        CAST(REVENUE AS DOUBLE) AS reported_revenue,
        CAST(UTILIZATION AS BIGINT) AS reported_utilization

    FROM source

)

SELECT *
FROM standardized