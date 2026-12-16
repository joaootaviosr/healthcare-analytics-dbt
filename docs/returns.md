# Urgent care, emergency care, and six-month returns

The dashboard uses a six-month lookback and separates current urgent care. The [return model](../healthcare_dbt/models/intermediate/int_encounter_return_status.sql) uses an ASOF join to find the latest recorded end strictly before the current start, even when a more recent visit is still in progress. It exposes that timestamp as `previous_encounter_end`. An end exactly at the six-month lower boundary qualifies. An end at the current start does not. Missing ends cannot establish prior contact.

A reversed interval can make a visit match itself. The [staging test](../healthcare_dbt/tests/staging/encounters_valid_dates.sql) flags any end before its own start and blocks downstream models during a full `dbt build`. Running the model alone skips this check.

The earliest network start is a proxy for the observation boundary. A qualifying prior encounter always establishes a return. In its absence, a window that extends before the extract starts is unknown. Otherwise the label is no observed return. Individual enrollment coverage and visits outside this network are unavailable. This rule can be checked against the nine expected outcomes in the [demo](../demo/verify.py).

To compare a three-month window in a separate development database, run the following from `healthcare_dbt` after registering the sources.

```bash
dbt build --profiles-dir . --vars "{return_lookback_months: 3}"
```

This rebuilds the [monthly aggregate](../healthcare_dbt/models/marts/restricted/agg_encounter_utilization_monthly.sql) using a different return definition. Power BI's time selector changes the reporting period independently. Run `dbt build --profiles-dir .` without the override to restore the six-month definition used in the screenshot.

## What changed during profiling

The first proposal matched patients on the same condition. Of 6,376,427 encounters with prior contact, 2,490,872 lacked a reason code (39.06%). The gap varied sharply by class. It affected 99.79% of urgent care returns and 5.56% of ambulatory returns. Requiring a reason would skew the comparison. We therefore measure contact across the network. A return for the same condition would require a separate definition.

## Evidence

Synthea records urgentcare and emergency as distinct encounter classes. The encounter description describes the encounter type. The optional reason code represents a targeted condition when supplied. A missing reason is compatible with the source specification.

CMS uses distinct US professional-claim place-of-service categories. Code 20 describes a facility for unscheduled ambulatory patients seeking immediate care. Code 23 identifies a hospital emergency department. These definitions provide setting context. They do not establish a one-to-one mapping to Synthea or the reason a particular patient attended.

AHRQ HCUP revisit methodology allows linked encounters across settings, including repeat emergency department visits. The reason can differ between visits. The analyst defines the relevant settings and time interval.

## Reporting rule

Keep the current encounter class and prior network contact as independent attributes. For reporting, count encounters by month of start and class. Count prior contact when the same patient had any recorded encounter in the dataset ending strictly before the current start and on or after the current start minus six calendar months. The six-month interval and treatment of simultaneous transfers are local analytical decisions. Include urgent and emergency visits as eligible prior contact.

Use the term “observed network revisit” for the inclusive count. For the agreed business measure excluding current urgent-care visits, label the scope explicitly. The dashboard includes current emergency visits. Any future exclusions should be explicit filters over the same underlying classification.

## Effect on the current snapshot

| Scope | Encounters with prior contact |
|---|---:|
| All current encounter classes | 6,376,427 |
| Exclude current urgent care | 5,854,157 |
| Exclude current urgent care and emergency | 5,596,165 |

The difference between the last two rows is 257,992 emergency encounters. The synthetic network stands in for the organizations captured by the dataset. The dataset-wide start date is a provisional observation boundary. The metric describes repeat utilization. Planned follow-up, clinical relatedness, new disease, community reach and care quality require additional evidence.

## Stakeholder question for a real deployment

Does the dashboard measure any repeat network use, planned follow-up, or a return to a particular service? Confirm the intended population, reporting exclusions, observation window, coverage across sites and handling of transfers with clinical operations and analytics owners.

## Sources

- [Synthea CSV File Data Dictionary, Encounters](https://github.com/synthetichealth/synthea/wiki/CSV-File-Data-Dictionary#encounters)
- [CMS professional-claim place-of-service codes](https://bluebutton.cms.gov/fhir/CodeSystem/CLM-POS-CD/)
- [AHRQ HCUP User Guide for Supplemental Variables for Revisit Analysis](https://hcup-us.ahrq.gov/toolssoftware/revisit/UserGuide-SuppRevisitFilesCD.pdf)
