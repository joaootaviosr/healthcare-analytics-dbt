
WITH expected AS (

    SELECT
        encounter_id,
        COUNT(*) AS medication_record_count,
        COUNT(DISTINCT medication_code)
            AS distinct_medication_codes

    FROM {{ ref('stg_medications') }}

    GROUP BY encounter_id

),

actual AS (

    SELECT
        encounter_id,
        medication_record_count,
        distinct_medication_codes

    FROM {{ ref('int_medications_by_encounter') }}

)

SELECT
    COALESCE(e.encounter_id, a.encounter_id)
        AS encounter_id,

    e.medication_record_count AS expected_count,
    a.medication_record_count AS actual_count,

    e.distinct_medication_codes AS expected_distinct,
    a.distinct_medication_codes AS actual_distinct

FROM expected AS e

FULL OUTER JOIN actual AS a
    ON e.encounter_id = a.encounter_id

WHERE
    e.medication_record_count
        IS DISTINCT FROM a.medication_record_count

    OR e.distinct_medication_codes
        IS DISTINCT FROM a.distinct_medication_codes

    OR a.medication_record_count < 1

    OR a.distinct_medication_codes < 0

    OR a.distinct_medication_codes
        > a.medication_record_count
