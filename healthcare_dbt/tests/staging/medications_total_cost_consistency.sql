
SELECT
    patient_id,
    encounter_id,
    medication_code,
    medication_base_cost,
    dispenses,
    medication_total_cost,

    medication_base_cost * dispenses
        AS expected_total_cost

FROM {{ ref('stg_medications') }}

WHERE ABS(
    medication_total_cost
    - (medication_base_cost * dispenses)
) > 0.01
