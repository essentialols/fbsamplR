# fbsamplR 0.1.4

## New

* `import_design()` reads a Sampling Planner `RecruitmentDesign` v0.2 (file, URL, JSON string or list), keeping eligibility, benchmark population, population targets and deliberate field oversamples separate. `design_quota_table()` returns the tidy quota table.
* `audit_sample()` compares accepted respondents (or aggregated accepted counts) with the population and field targets. Unknown counts stay unknown rather than becoming zero.
* `import_sample_ledger()`, `ledger_accepted_entries()` and `audit_ledger()` import a `SampleLedger` v0.1 and audit only explicitly accepted units, reporting unknown membership and unmatched observed categories.
* The README has a "Plan your sample in ChatGPT" workflow. The package bundles a real planner export for "1,000 US adults", a variant with a subgroup oversample, and a synthetic ledger under `inst/extdata`.

## Fixes

* `%>%` and `utils::URLencode()` are now imported, so the README quota example runs after `library(fbsamplR)` alone.
* `split_quota_age()` works with current tidyr.
* `qualtRics` moved from Imports to Suggests; no function in the package calls it.
* `us_quota` documentation now cites the US Census Bureau population estimates it was built from. The source of `germany_quota` is stated as unrecorded.
* The shared ledger conformance test now ships with the package and runs under `R CMD check`.

## Known limitations

* Facebook wrappers call Marketing API v12.0 and Qualtrics wrappers use a hard-coded datacenter; neither has been tested against current services. See `docs/META_MARKETING_API_V26_ASSESSMENT.md`.

# fbsamplR 0.1.0 to 0.1.3

Earlier development versions: Facebook Marketing API and Qualtrics helpers, census quota helpers, and the `us_quota` and `germany_quota` datasets.
