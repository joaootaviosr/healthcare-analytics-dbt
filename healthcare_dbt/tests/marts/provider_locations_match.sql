
{{ config(severity='warn') }}

SELECT
    p.provider_id,
    p.organization_id

FROM {{ ref('dim_providers') }} AS d

INNER JOIN {{ ref('stg_providers') }} AS p
    ON d.provider_id = p.provider_id

INNER JOIN {{ ref('stg_organizations') }} AS o
    ON p.organization_id = o.organization_id

WHERE
    p.street_address IS DISTINCT FROM o.street_address
    OR p.city IS DISTINCT FROM o.city
    OR p.state IS DISTINCT FROM o.state
    OR p.zip_code IS DISTINCT FROM o.zip_code
    OR p.latitude IS DISTINCT FROM o.latitude
    OR p.longitude IS DISTINCT FROM o.longitude
