{{ config(materialized='table') }}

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