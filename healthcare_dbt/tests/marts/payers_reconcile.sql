WITH staging AS (

    SELECT
        payer_id
    FROM {{ ref('stg_payers') }}

),

dimension AS (

    SELECT
        payer_id
    FROM {{ ref('dim_payers') }}

)

SELECT
    COALESCE(s.payer_id, d.payer_id) AS payer_id,

    CASE
        WHEN s.payer_id IS NULL
            THEN 'Missing from staging'
        WHEN d.payer_id IS NULL
            THEN 'Missing from dimension'
    END AS reconciliation_issue

FROM staging AS s

FULL OUTER JOIN dimension AS d
    ON s.payer_id = d.payer_id

WHERE s.payer_id IS NULL
   OR d.payer_id IS NULL