# Healthcare Analytics — Data Dictionary

**Status:** Living working document  
**Scope:** Source (`raw`) definitions and business interpretations for the healthcare analytics dbt project  
**Maintenance:** Update during source profiling and model reviews; commit alongside the relevant model changes.

> This is a working data dictionary, **not** a certification of clinical correctness, financial accuracy, de-identification, or HIPAA compliance. Definitions must be supported by data inspection, documented source specifications, or confirmation from a knowledgeable business stakeholder. Distinguish observed facts from interpretations.

## 1. Documentation conventions

- **Observed:** Directly supported by the schema or a completed query in this project.
- **Provisional:** Reasonable interpretation requiring confirmation (for example, from an SME, product owner, source-system owner, or source specification).
- **Open:** Unknown or ambiguous; do not turn it into a business metric without clarification.
- **Source:** Record the evidence and validation query or source document where possible.
- **Changes:** Record significant decisions in the project's privacy/engineering decision register as appropriate. Keep this dictionary synchronized with dbt model documentation (`models/**/*.yml`).

## 2. Source inventory

| Raw source | Approximate rows in current extract | Investigation status |
|---|---:|---|
| `raw.patients` | 112,411 | Staging model built; detailed field documentation to backfill |
| `raw.encounters` | 8,600,140 | Staging model built; detailed field documentation to backfill |
| `raw.providers` | 6,888 | Staging model built; detailed field documentation to backfill |
| `raw.organizations` | 6,888 | Staging model built; detailed field documentation to backfill |
| `raw.payers` | 10 | Staging model built; private, government and no-insurance categories observed |
| `raw.payer_transitions` | 1,075,592 | Not yet profiled for staging |
| `raw.claims` | 17,514,775 | Staging model built; billing-field interpretation documented in model review |
| `raw.conditions` | 5,157,303 | Staging model built; composite-key uniqueness tested |
| `raw.medications` | 8,914,635 | Not yet profiled for staging |
| `raw.procedures` | 12,607,566 | Currently profiling; **not yet modeled** |

Row counts refer to the extract examined, not a guaranteed ongoing source contract.

## 3. `raw.procedures`

**Working grain:** One recorded procedure/service entry associated with a patient and encounter (**provisional**; confirm uniqueness and edge cases).  
**Natural record identifier:** None supplied (**observed**).  
**Likely analytical uses:** Procedure utilization, encounter-level services, and modeled base costs; must check join cardinality and cost composition before aggregating.

| Source column | Observed DuckDB type | Working interpretation / intended staging name | Status / remaining question |
|---|---|---|---|
| `START` | `TIMESTAMP WITH TIME ZONE` | Procedure start timestamp → `procedure_start_at` | Observed type; exact event semantics provisional |
| `STOP` | `TIMESTAMP WITH TIME ZONE` | Procedure end timestamp → `procedure_end_at` | Observed type; confirm missing values and time ordering |
| `PATIENT` | `VARCHAR` | Patient reference → `patient_id` | Observed; relationship to patients to test |
| `ENCOUNTER` | `VARCHAR` | Encounter reference → `encounter_id` | Observed; relationship and patient consistency to test |
| `CODE` | `BIGINT` | Procedure terminology code → `procedure_code` (`VARCHAR` in staging) | Observed; coding system/version not yet verified |
| `DESCRIPTION` | `VARCHAR` | Procedure display label → `procedure_description` | Observed; may not be a standardized unique label |
| `BASE_COST` | `DOUBLE` | Source-reported base cost → `procedure_base_cost` | Observed; **open**: currency, costing rules, relation to encounter totals, and whether actual paid |
| `REASONCODE` | `BIGINT` | Clinical reason code → `reason_code` (`VARCHAR` in staging) | Observed; optional-looking in sample; verify scope and code system |
| `REASONDESCRIPTION` | `VARCHAR` | Clinical reason display label → `reason_description` | Observed; optional-looking in sample; verify semantics |

**Evidence:** `DESCRIBE raw.procedures` and `SELECT * FROM raw.procedures LIMIT 10`, reviewed in project conversation.

**Before finalizing staging:**

1. Check duplicates for candidate combination `(PATIENT, ENCOUNTER, CODE, START)`; do **not** assume it is a key.
2. Confirm actual null frequencies and relationships to `raw.patients` and `raw.encounters`.
3. Validate whether procedure patient matches encounter patient.
4. Check timestamp order and investigate cost values; avoid adding procedure base costs to encounter totals without understanding whether the totals overlap.
5. Confirm meanings of code systems and financial fields with appropriate documentation or subject matter owners before business-metric design.

## 4. `raw.conditions`

**Working grain:** One recorded condition entry for a patient and encounter.  
**Candidate composite key:** `(PATIENT, ENCOUNTER, CODE, START)` — **observed unique** in the current 5,157,303-row extract; dbt uniqueness test passed. Not a guarantee for other source extracts.

| Source column | Observed DuckDB type | Working interpretation / staging name | Status / remaining question |
|---|---|---|---|
| `START` | `DATE` | Start/recorded date → `condition_start_date` | Observed type; exact clinical timing is provisional |
| `STOP` | `DATE` | End/resolution date → `condition_end_date` | Observed type; null does not *prove* actively ongoing |
| `PATIENT` | `VARCHAR` | Patient reference → `patient_id` | Relationship tested |
| `ENCOUNTER` | `VARCHAR` | Encounter reference → `encounter_id` | Relationship and patient consistency tested |
| `CODE` | `BIGINT` | Condition terminology code → `condition_code` (`VARCHAR` in staging) | Coding system/version requires confirmation |
| `DESCRIPTION` | `VARCHAR` | Condition display label → `condition_description` | Includes non-disease concepts in the inspected sample |

**Evidence:** Schema and representative rows, uniqueness query (no duplicate combinations), and nine passing dbt tests.

## 5. Cross-cutting interpretation and privacy notes

- `patient_id` and encounter-level medical records are **not automatically de-identified**. Patient-level access should remain restricted in a real environment.
- Patient street address and precise residential coordinates were excluded from the general `stg_patients` view; useful geographic attributes were retained under a **restricted-use design**, not declared HIPAA Safe Harbor de-identified. Any future restricted patient-location path, access control, and compliance checks still require implementation/verification.
- Distinguish **source-provided costs / balances** from **payments collected, revenue earned, or profit**. Do not infer accounting semantics from names alone.
- Raw source descriptions, data dictionary decisions, dbt YAML tests, and privacy/security decision records have distinct purposes and should stay consistent.
Verified — Procedure grain: All 12,607,566 records are unique across PATIENT, ENCOUNTER, CODE, and START. This combination is a candidate composite key and should be monitored through an automated uniqueness test.

## 6. Open-question register

| ID | Dataset | Question | Impact if unresolved | Next evidence / owner | Status |
|---|---|---|---|---|---|
| DQ-01 | Procedures | Is `(PATIENT, ENCOUNTER, CODE, START)` unique? | Cannot assert procedure-level uniqueness | DuckDB grouped-count query | Open |
| DQ-02 | Procedures | What is the precise meaning of `BASE_COST` and its overlap with encounter totals? | Risk of misleading cost metrics/double-counting | Source specs and financial SME | Open |
| DQ-03 | Procedures | Which terminology system and version define `CODE`/`REASONCODE`? | Misclassified clinical analytics | Source specifications / clinical SME | Open |
| DQ-04 | Conditions | Does blank `STOP` mean ongoing or merely missing closure? | Incorrect active-condition rates | Source logic / clinical SME | Open |
| DQ-05 | Claims | Why can distinct claims reference the same encounter? | Claim-level versus encounter-level grain and financial duplication | Inspect sample claim groups and source lineage | Open |
| DQ-06 | Privacy | What controls will govern patient-level geography and restricted location models? | Privacy and access-control risk | Security/privacy design and implementation | Planned |
| DQ-07 | Medication | Does the source distinguish medication orders, dispenses, and treatment periods? The absence of a dedicated medication identifier makes this distinction important for downstream modeling.

## 7. Suggested maintenance workflow

For each new source: inspect its schema and examples → document column definitions and unknowns here → profile cardinality, nulls, and relationships → agree on modeling decisions → implement one dbt staging model and tests → update this document and the relevant YAML descriptions together. Treat unresolved business definitions as explicit project questions rather than hidden assumptions.

## 8. Verified information

-  Procedure grain: All 12,607,566 records are unique across PATIENT, ENCOUNTER, CODE, and START. This combination is a candidate composite key and should be monitored through an automated uniqueness test.
- Medication grain: All 8,914,635 records are unique across patient, encounter, medication code, start timestamp, and end timestamp. The combination is a candidate composite key for the current dataset. Its stability across updates is unverified.
- Financial consistency: All 8,914,635 medication records have populated financial fields. TOTALCOST = BASE_COST × DISPENSES holds within $0.01, and reported payer coverage never exceeds base cost.
- Coverage distribution: 3,296,596 medication records (37.0%) have zero payer coverage.
- Candidate key: The combination of patient, encounter, medication code, start timestamp, and end timestamp is unique across the current dataset.


## 9. Faulty data

DQ-001 — Invalid procedure timestamps

Seven of 12,607,566 procedure records have end timestamps earlier than start timestamps. The issue was —confirmed in the raw source, with differences ranging from 160 to 857 seconds.

Decision: Preserve source values, monitor through a dbt warning, and exclude invalid timestamps from future duration calculations. Root cause remains unknown.