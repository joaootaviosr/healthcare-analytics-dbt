
WITH expected AS (

    SELECT
        e.encounter_id,
        e.patient_id,
        e.organization_id,
        e.provider_id,
        e.payer_id,
        e.encounter_start,
        e.encounter_end,
        e.encounter_class,
        e.encounter_code,
        e.encounter_description,
        e.base_encounter_cost,
        e.total_claim_cost,
        e.payer_coverage,
        e.reason_code,
        e.reason_description,

        1 AS encounter_count,

        COALESCE(p.procedure_count, 0)
            AS procedure_count,

        COALESCE(p.distinct_procedure_codes, 0)
            AS distinct_procedure_codes,

        COALESCE(m.medication_record_count, 0)
            AS medication_record_count,

        COALESCE(m.distinct_medication_codes, 0)
            AS distinct_medication_codes

    FROM {{ ref('stg_encounters') }} AS e

    LEFT JOIN {{ ref('int_procedures_by_encounter') }} AS p
        ON e.encounter_id = p.encounter_id

    LEFT JOIN {{ ref('int_medications_by_encounter') }} AS m
        ON e.encounter_id = m.encounter_id

),

actual AS (

    SELECT *
    FROM {{ ref('fct_encounters') }}

)

SELECT
    COALESCE(e.encounter_id, a.encounter_id)
        AS encounter_id

FROM expected AS e

FULL OUTER JOIN actual AS a
    ON e.encounter_id = a.encounter_id

WHERE
    e.encounter_id IS NULL
    OR a.encounter_id IS NULL

    OR ROW(
        e.patient_id,
        e.organization_id,
        e.provider_id,
        e.payer_id,
        e.encounter_start,
        e.encounter_end,
        e.encounter_class,
        e.encounter_code,
        e.encounter_description,
        e.base_encounter_cost,
        e.total_claim_cost,
        e.payer_coverage,
        e.reason_code,
        e.reason_description,
        e.encounter_count,
        e.procedure_count,
        e.distinct_procedure_codes,
        e.medication_record_count,
        e.distinct_medication_codes
    ) IS DISTINCT FROM ROW(
        a.patient_id,
        a.organization_id,
        a.provider_id,
        a.payer_id,
        a.encounter_start,
        a.encounter_end,
        a.encounter_class,
        a.encounter_code,
        a.encounter_description,
        a.base_encounter_cost,
        a.total_claim_cost,
        a.payer_coverage,
        a.reason_code,
        a.reason_description,
        a.encounter_count,
        a.procedure_count,
        a.distinct_procedure_codes,
        a.medication_record_count,
        a.distinct_medication_codes
    )
