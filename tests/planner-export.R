# Regression test against real RecruitmentDesign v0.2 exports from the Sampling
# Planner ("1,000 US adults"), saved with identifiers scrubbed, plus a SYNTHETIC
# SampleLedger. No network access and no respondent data.
library(fbsamplR)

extdata <- function(name) {
  path <- system.file("extdata", name, package = "fbsamplR")
  if (!nzchar(path)) path <- file.path("inst", "extdata", name)
  stopifnot(file.exists(path))
  path
}

# --- design from file ---------------------------------------------------------
design <- import_design(extdata("sampling-planner-us-adults-1000.json"))
stopifnot(inherits(design, "fbsamplr_design"))
stopifnot(design$sample$n == 1000)
stopifnot(identical(
  sort(unique(design$quota_table$variable)),
  c("age", "education", "ethnicity", "race", "region", "sex")
))
# Every margin allocates exactly n = 1000 across its categories.
totals <- tapply(design$quota_table$population_target_n, design$quota_table$variable, sum)
stopifnot(all(totals == 1000L))
stopifnot(all(is.na(design$quota_table$field_target_n)))
stopifnot(identical(design$field_composition$mode, "population_targets"))

# --- design from a JSON string and from a parsed list give the same table ----
txt <- paste(readLines(extdata("sampling-planner-us-adults-1000.json"), warn = FALSE), collapse = "\n")
stopifnot(identical(import_design(txt)$quota_table, design$quota_table))
stopifnot(identical(import_design(jsonlite::fromJSON(txt, simplifyVector = FALSE))$quota_table,
                    design$quota_table))

# --- audit against a synthetic ledger ----------------------------------------
ledger <- import_sample_ledger(extdata("synthetic-us-ledger.json"))
stopifnot(identical(ledger$project_id, design$project_id))
audit <- audit_sample(design, ledger)
stopifnot(inherits(audit, "fbsamplr_audit"))
stopifnot(audit$accepted_n == 20L)
stopifnot(nrow(audit$audit_table) == nrow(design$quota_table))
stopifnot(identical(audit$unknown_membership_by_variable$ethnicity, 1L))
stopifnot(identical(audit$unmatched_counts$category, "Unlisted category"))

# A ledger for a different project must be refused.
other <- jsonlite::fromJSON(extdata("synthetic-us-ledger.json"), simplifyVector = FALSE)
other$project_id <- "sp_some_other_project"
stopifnot(inherits(try(audit_sample(design, import_sample_ledger(other)), silent = TRUE), "try-error"))

# --- design with a deliberate subgroup oversample ------------------------------
over <- import_design(extdata("sampling-planner-us-adults-1000-oversample.json"))
stopifnot(identical(over$field_composition$mode, "population_targets_plus_deliberate_oversamples"))
asian <- over$quota_table[over$quota_table$variable == "race" & over$quota_table$category == "Asian alone", ]
stopifnot(asian$population_target_n == 65L, asian$field_target_n == 97L, asian$oversample_n == 32L)

ledger_over <- jsonlite::fromJSON(extdata("synthetic-us-ledger.json"), simplifyVector = FALSE)
ledger_over$project_id <- over$project_id
audit_over <- audit_sample(over, import_sample_ledger(ledger_over))
stopifnot(audit_over$planned_population_n == 1000L, audit_over$planned_field_n == 1032L)

cat("Sampling Planner export: design import and ledger audit assertions passed.\n")
