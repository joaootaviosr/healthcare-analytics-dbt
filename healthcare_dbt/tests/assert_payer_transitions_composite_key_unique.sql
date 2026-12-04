
SELECT
    patient_id,
    coverage_start_at,
    coverage_end_at,
    payer_id,
    secondary_payer_id,
    COUNT(*) AS record_count

FROM {{ ref('stg_payer_transitions') }}

GROUP BY
    patient_id,
    coverage_start_at,
    coverage_end_at,
    payer_id,
    secondary_payer_id

HAVING COUNT(*) > 1
