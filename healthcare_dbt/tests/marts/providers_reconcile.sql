
WITH source_data AS (

    SELECT
        provider_id,
        organization_id,
        provider_name,
        specialty

    FROM {{ ref('stg_providers') }}

),

dimension_data AS (

    SELECT
        provider_id,
        organization_id,
        provider_name,
        specialty

    FROM {{ ref('dim_providers') }}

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
