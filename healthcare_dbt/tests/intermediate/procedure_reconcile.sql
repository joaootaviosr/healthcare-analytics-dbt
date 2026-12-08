
WITH expected AS (

    SELECT
        encounter_id,
        COUNT(*) AS procedure_count,
        COUNT(DISTINCT procedure_code)
            AS distinct_procedure_codes

    FROM {{ ref('stg_procedures') }}

    GROUP BY encounter_id

),

actual AS (

    SELECT
        encounter_id,
        procedure_count,
        distinct_procedure_codes

    FROM {{ ref('int_procedures_by_encounter') }}

)

SELECT
    COALESCE(e.encounter_id, a.encounter_id)
        AS encounter_id,

    e.procedure_count AS expected_count,
    a.procedure_count AS actual_count,

    e.distinct_procedure_codes AS expected_distinct,
    a.distinct_procedure_codes AS actual_distinct

FROM expected AS e

FULL OUTER JOIN actual AS a
    ON e.encounter_id = a.encounter_id

WHERE
    e.procedure_count IS DISTINCT FROM a.procedure_count
    OR e.distinct_procedure_codes
        IS DISTINCT FROM a.distinct_procedure_codes

