
SELECT
    patient_id,
    payer_id,
    coverage_start_at,
    coverage_end_at

FROM {{ ref('stg_payer_transitions') }}

WHERE coverage_end_at < coverage_start_at
