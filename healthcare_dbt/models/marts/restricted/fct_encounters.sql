
{{ config(materialized='table') }}

WITH encounters AS (

    SELECT
        encounter_id,
        patient_id,
        organization_id,
        provider_id,
        payer_id,
        encounter_start,
        encounter_end,
        encounter_class,
        encounter_code,
        encounter_description,
        base_encounter_cost,
        total_claim_cost,
        payer_coverage,
        reason_code,
        reason_description

    FROM {{ ref('stg_encounters') }}

),

procedures AS (

    SELECT
        encounter_id,
        procedure_count,
        distinct_procedure_codes

    FROM {{ ref('int_procedures_by_encounter') }}

),

medications AS (

    SELECT
        encounter_id,
        medication_record_count,
        distinct_medication_codes

    FROM {{ ref('int_medications_by_encounter') }}

)

SELECT
    -- Encounter identifiers
    e.encounter_id,
    e.patient_id,
    e.organization_id,
    e.provider_id,
    e.payer_id,

    -- Encounter timing
    e.encounter_start,
    e.encounter_end,

    -- Encounter classification
    e.encounter_class,
    e.encounter_code,
    e.encounter_description,
    e.reason_code,
    e.reason_description,

    -- Source-reported financial measures
    e.base_encounter_cost,
    e.total_claim_cost,
    e.payer_coverage,

    -- Encounter utilization
    1 AS encounter_count,

    -- Procedure utilization
    COALESCE(p.procedure_count, 0)
        AS procedure_count,

    COALESCE(p.distinct_procedure_codes, 0)
        AS distinct_procedure_codes,

    -- Medication utilization
    COALESCE(m.medication_record_count, 0)
        AS medication_record_count,

    COALESCE(m.distinct_medication_codes, 0)
        AS distinct_medication_codes

FROM encounters AS e

LEFT JOIN procedures AS p
    ON e.encounter_id = p.encounter_id

LEFT JOIN medications AS m
    ON e.encounter_id = m.encounter_id
