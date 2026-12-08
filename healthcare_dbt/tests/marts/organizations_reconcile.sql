
WITH source_data AS (

    SELECT
        organization_id,
        organization_name,
        street_address,
        city,
        state,
        zip_code,
        latitude,
        longitude,
        phone_number
    FROM {{ ref('stg_organizations') }}

),

dimension_data AS (

    SELECT
        organization_id,
        organization_name,
        street_address,
        city,
        state,
        zip_code,
        latitude,
        longitude,
        phone_number
    FROM {{ ref('dim_organizations') }}

),

missing_or_changed AS (

    SELECT * FROM source_data
    EXCEPT
    SELECT * FROM dimension_data

),

unexpected_or_changed AS (

    SELECT * FROM dimension_data
    EXCEPT
    SELECT * FROM source_data

)

SELECT
    'missing_or_changed' AS issue,
    *
FROM missing_or_changed

UNION ALL

SELECT
    'unexpected_or_changed' AS issue,
    *
FROM unexpected_or_changed
