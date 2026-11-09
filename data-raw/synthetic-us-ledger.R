# Builds inst/extdata/synthetic-us-ledger.json: a SYNTHETIC SampleLedger (no real
# respondents) for the bundled Sampling Planner design, used in the README and tests.
# Run from the package root: Rscript data-raw/synthetic-us-ledger.R
library(jsonlite)

design <- fromJSON("inst/extdata/sampling-planner-us-adults-1000.json", simplifyVector = FALSE)
cats <- lapply(design$targets, function(m) vapply(m$categories, function(k) k$label, ""))
names(cats) <- vapply(design$targets, function(m) m$variable, "")

n <- 24
at <- "2000-01-01T00:00:00.000Z"
entries <- lapply(seq_len(n), function(i) {
  attrs <- lapply(names(cats), function(v) {
    list(state = "observed", value = cats[[v]][(i * (match(v, names(cats)) + 1L)) %% length(cats[[v]]) + 1L])
  })
  names(attrs) <- names(cats)
  status <- if (i %% 12 == 0) "rejected" else if (i %% 8 == 0) "provisional" else "accepted"
  if (i == 5) attrs$ethnicity <- list(state = "missing")
  if (i == 7) attrs$race$value <- "Unlisted category"
  list(
    entry_id = sprintf("slu_synthetic%04d", i),
    status = status,
    attributes = attrs,
    source_refs = list(list(source = "synthetic", kind = "row_id", id = as.character(i))),
    status_history = list(list(at = at, from = NULL, to = status,
                               actor = list(type = "researcher", id = "synthetic"),
                               reason_code = "synthetic_example")),
    created_at = at,
    updated_at = at
  )
})

ledger <- list(
  ledger_version = "0.1",
  project_id = design$project_id,
  ledger_revision = n,
  updated_at = at,
  entries = entries
)
writeLines(toJSON(ledger, auto_unbox = TRUE, pretty = TRUE, null = "null"),
           "inst/extdata/synthetic-us-ledger.json")
