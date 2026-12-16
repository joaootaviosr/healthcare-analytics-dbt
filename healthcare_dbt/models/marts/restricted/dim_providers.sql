{{ config(materialized='table') }}

SELECT
    provider_id,
    organization_id,
    provider_name,
    specialty

FROM {{ ref('stg_providers') }}