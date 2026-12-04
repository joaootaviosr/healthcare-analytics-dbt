WITH source AS (

    SELECT *
    FROM {{ source('healthcare', 'claims') }}

),

standardized AS (

    SELECT
        -- Claim identification
        CAST(Id AS VARCHAR) AS claim_id,
        CAST(APPOINTMENTID AS VARCHAR) AS encounter_id,
        CAST(PATIENTID AS VARCHAR) AS patient_id,

        -- Healthcare professionals
        CAST(PROVIDERID AS VARCHAR) AS provider_id,
        CAST(REFERRINGPROVIDERID AS VARCHAR) AS referring_provider_id,
        CAST(SUPERVISINGPROVIDERID AS VARCHAR) AS supervising_provider_id,

        -- Insurance information
        CAST(PRIMARYPATIENTINSURANCEID AS VARCHAR) AS primary_insurance_id,
        CAST(SECONDARYPATIENTINSURANCEID AS VARCHAR) AS secondary_insurance_id,

        -- Department information
        CAST(DEPARTMENTID AS BIGINT) AS department_id,
        CAST(PATIENTDEPARTMENTID AS BIGINT) AS patient_department_id,

        -- Clinical diagnosis codes
        CAST(DIAGNOSIS1 AS BIGINT) AS diagnosis_code_1,
        CAST(DIAGNOSIS2 AS BIGINT) AS diagnosis_code_2,
        CAST(DIAGNOSIS3 AS BIGINT) AS diagnosis_code_3,
        CAST(DIAGNOSIS4 AS BIGINT) AS diagnosis_code_4,
        CAST(DIAGNOSIS5 AS BIGINT) AS diagnosis_code_5,
        CAST(DIAGNOSIS6 AS BIGINT) AS diagnosis_code_6,
        CAST(DIAGNOSIS7 AS BIGINT) AS diagnosis_code_7,
        CAST(DIAGNOSIS8 AS BIGINT) AS diagnosis_code_8,

        -- Dates
        CAST(CURRENTILLNESSDATE AS TIMESTAMPTZ) AS current_illness_date,
        CAST(SERVICEDATE AS TIMESTAMPTZ) AS service_date,
        
        -- Last billed timestamps
        CAST(LASTBILLEDDATE1 AS TIMESTAMPTZ) AS primary_insurance_last_billed_at,
        CAST(LASTBILLEDDATE2 AS TIMESTAMPTZ) AS secondary_insurance_last_billed_at,
        CAST(LASTBILLEDDATEP AS TIMESTAMPTZ) AS patient_last_billed_at,

        -- Billing statuses
        NULLIF(TRIM(STATUS1), '') AS primary_insurance_status,
        NULLIF(TRIM(STATUS2), '') AS secondary_insurance_status,
        NULLIF(TRIM(STATUSP), '') AS patient_billing_status,

        -- Outstanding amounts
        CAST(OUTSTANDING1 AS DOUBLE) AS primary_insurance_outstanding,
        CAST(OUTSTANDING2 AS DOUBLE) AS secondary_insurance_outstanding,
        CAST(OUTSTANDINGP AS DOUBLE) AS patient_outstanding,


        -- Claim classification
        CAST(HEALTHCARECLAIMTYPEID1 AS BIGINT) AS claim_type_id_1,
        CAST(HEALTHCARECLAIMTYPEID2 AS BIGINT) AS claim_type_id_2

    FROM source

)

SELECT *
FROM standardized