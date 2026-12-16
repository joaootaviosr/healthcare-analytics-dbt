CREATE TABLE patients AS
SELECT id, '1980-01-01' AS birthdate, NULL AS deathdate,
       'F' AS gender, 'test' AS race, 'test' AS ethnicity, 'S' AS marital,
       'Sample' AS city, 'MA' AS state, 'County' AS county, 1 AS fips,
       '01234' AS zip, 0 AS income, 0 AS healthcare_expenses, 0 AS healthcare_coverage
FROM (VALUES ('p1'), ('p2'), ('p3')) AS people(id);

CREATE TABLE organizations AS
SELECT 'o1' AS id, 'Example Clinic' AS name, 'Example Street' AS address,
       'Sample' AS city, 'MA' AS state, '01234' AS zip, 42 AS lat, -71 AS lon,
       '555' AS phone, 0 AS revenue, 0 AS utilization;

CREATE TABLE providers AS
SELECT 'd1' AS id, id AS organization, 'Example Provider' AS name,
       'General' AS speciality, address, city, state, zip, lat, lon,
       0 AS encounters, 0 AS procedures
FROM organizations;

CREATE TABLE payers AS
SELECT 'i1' AS id, 'Example Payer' AS name, 'PRIVATE' AS ownership,
       'Sample' AS city, 'MA' AS state_headquartered,
       0 AS amount_covered, 0 AS amount_uncovered, 0 AS revenue,
       0 AS covered_encounters, 0 AS uncovered_encounters,
       0 AS covered_procedures, 0 AS uncovered_procedures,
       3 AS unique_customers, 36 AS member_months;

CREATE TABLE payer_transitions AS
SELECT id AS patient, '2020-01-01' AS start_date, NULL AS end_date,
       'i1' AS payer, NULL AS secondary_payer, 'Self' AS plan_ownership
FROM patients;

-- Boundary cases include overlapping visits, adjacent visits and a calendar-month cutoff.
CREATE TABLE encounters AS
SELECT id, patient, 'o1' AS organization, 'd1' AS provider, 'i1' AS payer,
       starts::TIMESTAMPTZ AS "START", ends::TIMESTAMPTZ AS "STOP",
       encounterclass, 10 AS code, 'Visit' AS description, 50 AS base_encounter_cost,
       100 AS total_claim_cost, 70 AS payer_coverage, NULL AS reasoncode,
       NULL::VARCHAR AS reasondescription
FROM (VALUES
    ('e1', 'p1', '2023-01-01 09:00+00', '2023-01-01 10:00+00', 'wellness'),
    ('e2', 'p1', '2023-07-01 10:00+00', '2023-07-01 11:00+00', 'ambulatory'),
    ('e3', 'p1', '2023-09-10 09:00+00', '2023-09-10 10:00+00', 'urgentcare'),
    ('e4', 'p1', '2024-02-01 10:00+00', '2024-02-01 11:00+00', 'emergency'),
    ('e5', 'p1', '2024-08-01 11:00:01+00', '2024-08-01 12:00+00', 'ambulatory'),
    ('e6', 'p2', '2024-08-01 11:00+00', '2024-08-01 12:00+00', 'ambulatory'),
    ('e7', 'p2', '2024-08-01 12:00+00', '2024-08-03 08:00+00', 'inpatient'),
    ('e8', 'p2', '2024-08-02 13:00+00', '2024-08-02 14:00+00', 'ambulatory'),
    ('e9', 'p3', '2024-09-01 10:00+00', '2024-09-01 11:00+00', 'urgentcare')
) AS visits(id, patient, starts, ends, encounterclass);

CREATE TABLE claims AS
SELECT 'c1' AS id, 'e1' AS appointmentid, 'p1' AS patientid, 'd1' AS providerid,
       'd1' AS referringproviderid, 'd1' AS supervisingproviderid,
       'i1' AS primarypatientinsuranceid, NULL AS secondarypatientinsuranceid,
       1 AS departmentid, 1 AS patientdepartmentid,
       1 AS diagnosis1, NULL AS diagnosis2, NULL AS diagnosis3, NULL AS diagnosis4,
       NULL AS diagnosis5, NULL AS diagnosis6, NULL AS diagnosis7, NULL AS diagnosis8,
       "START" AS currentillnessdate, "START" AS servicedate,
       "STOP" AS lastbilleddate1, NULL AS lastbilleddate2, "STOP" AS lastbilleddatep,
       'CLOSED' AS status1, NULL::VARCHAR AS status2, 'CLOSED' AS statusp,
       0 AS outstanding1, 0 AS outstanding2, 0 AS outstandingp,
       1 AS healthcareclaimtypeid1, NULL AS healthcareclaimtypeid2
FROM encounters WHERE id = 'e1';

CREATE TABLE conditions AS
SELECT patient, id AS encounter, 123 AS code, 'Example' AS description, "START", "STOP"
FROM encounters WHERE id = 'e1';

CREATE TABLE procedures AS
SELECT patient, encounter, procedure_id AS code, description, "START", "STOP",
       10 AS base_cost, NULL AS reasoncode, NULL::VARCHAR AS reasondescription
FROM conditions CROSS JOIN (VALUES (1), (2)) AS items(procedure_id);

CREATE TABLE medications AS
SELECT patient, encounter, 'i1' AS payer, medication_id AS code, description, "START", "STOP",
       10 AS base_cost, 5 AS payer_coverage, 2 AS dispenses, 20 AS totalcost,
       NULL AS reasoncode, NULL::VARCHAR AS reasondescription
FROM conditions CROSS JOIN (VALUES (1), (2), (3)) AS items(medication_id);
