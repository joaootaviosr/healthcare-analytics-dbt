{{ config(materialized='table') }}

SELECT
    -- Payer identification
    payer_id,
    payer_name,
    ownership_type,

    -- Corporate location
    headquarters_city,
    headquarters_state

FROM {{ ref('stg_payers') }}