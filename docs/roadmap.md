# Healthcare analytics aggregate mart plan

The encounter utilization aggregate runs locally. The remaining four models are proposals. Each additional breakdown requires a use case and a review of what it reveals alongside existing reports.

| Model | Candidate grain | Analytical purpose |
|---|---|---|
| agg_encounter_utilization_monthly | Calendar month × encounter class | Implemented. The report uses visit counts and return status. Procedure and medication summaries remain in the development aggregate. |
| agg_patient_activity_monthly | Calendar month across all organizations | Distinct people seen and frequency of visits |
| agg_encounter_finance_quarterly | Calendar quarter × payer ownership type | Reported claim cost and payer coverage |
| agg_encounter_reason_quarterly | Calendar quarter × broad reason for visit | Reasons for encounters and associated care activity |
| agg_patient_origin_quarterly | Calendar quarter × broad region of patient residence | Geographic origin of people receiving care |

## Combining tables

For side-by-side comparisons, first aggregate each input independently to one row per common reporting key. Confirm compatible populations, encounter dates, filters, coverage and suppression. Add encounter and procedure counts only over disjoint groups. Compute ratios from compatible components. Distinct patient counts require deduplication at the requested grain.

A quarterly payer total and a quarterly reason total each describe a marginal distribution. They cannot answer questions about a payer within a particular reason category. Calculate a requested intersection from the restricted encounter data and review it for release.

## Publication decisions

Define a release contract per table covering audience, grain, permitted comparisons, aggregation behavior, suppression and missing-value semantics. Check whether totals or overlapping releases disclose withheld results by subtraction. Profile the distribution of distinct contributors and the utility lost to suppression. Confirm the reason coding system and meaning of residence before finalizing those grains.

## References used for design

- [AHRQ HCUP Fast Stats](https://datatools.ahrq.gov/hcup-fast-stats/) for topic-specific utilization products.
- [CMS Original Medicare Geographic Variation methods](https://data.cms.gov/sites/default/files/2026-05/Original%20Medicare%20Geographic%20Variation%20Public%20Use%20File%20Methods%20Paper.pdf) for population, spending and utilization definitions.
- [HHS de-identification guidance](https://www.hhs.gov/hipaa/for-professionals/special-topics/de-identification/index.html) for assessing combinations of releases.
