-- A reversed interval can make an encounter its own previous visit in the ASOF join.
SELECT encounter_id, encounter_start, encounter_end
FROM {{ ref('stg_encounters') }}
WHERE encounter_end < encounter_start
