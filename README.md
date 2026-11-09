# fbsamplR

An R package that integrates the **Facebook Marketing API** and the **Qualtrics API** to automate quota-based survey sampling at scale.

## The Problem

Running large-scale, demographically representative online surveys is expensive and labor-intensive. Researchers must manually create targeted Facebook ad campaigns for each demographic cell (age × gender × location), monitor incoming survey responses against census quotas, and pause ads for cells that have reached their target — often across dozens of countries simultaneously.

## What fbsamplR Does

fbsamplR automates this entire pipeline:

1. **Define quotas** from census data (included datasets for the US and Germany)
2. **Create and manage Facebook ad campaigns** programmatically via the Marketing API
3. **Create and manage Qualtrics surveys** via the Qualtrics API
4. **Monitor quota fulfillment** by comparing incoming survey responses to target distributions
5. **Automatically pause/activate ad sets** when demographic cells reach their quota

This closes the loop between ad spend and survey completion — no manual monitoring required.

## Status

The Facebook wrappers call Marketing API **v12.0** endpoints (hard-coded in `R/fb_*.R`) and have not been migrated or tested against current Meta API versions. Check your account and API version before running anything that spends money; see [docs/META_MARKETING_API_V26_ASSESSMENT.md](docs/META_MARKETING_API_V26_ASSESSMENT.md) for what is and is not verified. The design import and sample-audit functions do not call Meta or Qualtrics.

## Installation

```r
# Install from GitHub
devtools::install_github("essentialols/fbsamplR")
```

## Sampling Planner interoperability

`fbsamplR` can import the shared `RecruitmentDesign v0.2` JSON produced by Sampling Planner. The import preserves sourced population targets separately from any deliberate field oversamples.

```r
design <- import_design("sampling-plan.json")
design$quota_table

# A read-only Sampling Planner JSON export URL also works:
design <- import_design("https://.../export.json")
```

The imported object keeps the original design in `design$raw` so newer workflows can use the full shared contract without discarding provenance or warnings.

The imported object also keeps **eligibility**, **benchmark population**, and **field composition** separate when the design provides them. Older v0.2 designs remain compatible: if those explicit fields are absent, `fbsamplR` derives the conservative default that eligibility matches the benchmark population and field composition is population targets plus any saved oversamples.


### Audit the achieved sample

`audit_sample()` closes the first wanted → achieved loop without requiring Meta or Qualtrics. It compares **accepted respondents** with the saved population and field targets while keeping those concepts separate.

For respondent-level data:

```r
audit <- audit_sample(
  design,
  responses,
  variable_map = c(
    age = "age_group",
    sex = "sex",
    race = "race",
    ethnicity = "ethnicity"
  ),
  status_col = "sample_status",
  accepted_values = "accepted"
)

audit$audit_table
```

For already-aggregated accepted counts, pass columns `variable`, `category`, and `achieved_n`. Missing counts remain unknown rather than becoming zero. Matching every quota does not by itself establish representativeness; weighting/inference remain separate.


## SampleLedger interoperability (v0.1.4)

Import the same respondent-level `SampleLedger v0.1` that the ChatGPT
Sampling Planner stores; audit only explicitly accepted units while preserving
unknown membership, unmatched observed categories, multi-value responses,
source references, and transition history.

```r
library(fbsamplR)
design <- import_design("sampling-plan.json")
ledger <- import_sample_ledger("sample-ledger.json")
accepted <- ledger_accepted_entries(ledger)
audit <- audit_sample(design, ledger)
audit$audit_table
audit$unknown_membership_by_variable
audit$unmatched_counts
```

See [docs/LEDGER_INTEROP.md](docs/LEDGER_INTEROP.md) for cross-language
fixtures, R test commands, and current boundaries. A ledger is **not**
required for existing respondent-data or aggregated-count audits.

## Setup

```r
library(fbsamplR)

# Set your Facebook API token (or set FACEBOOK_TOKEN env var)
fb_set_facebook_token("your_facebook_access_token")

# Qualtrics credentials are managed via the qualtRics package
qualtRics::qualtrics_api_credentials(
  api_key = "your_qualtrics_api_key",
  base_url = "yourdatacenter.qualtrics.com"
)
```

## Workflow

### Step 1: Prepare your census quota

```r
# Load included US census data
data("us_quota")

# Compute relative frequencies and target respondent counts
quota <- get_rel_freq(us_quota, location = state, freq_raw = population)

# Parse age groups into numeric bounds for matching
age_brackets <- split_quota_age(us_quota, age_group)
```

### Step 2: Create Facebook ad infrastructure

```r
# Create a campaign
campaign <- fb_create_ad_campaign(
  ad_account_id = "your_account_id",
  name = "Survey Recruitment Q1",
  objective = "LINK_CLICKS"
)

# Create targeted ad sets for each demographic cell
adset <- fb_create_adset(
  ad_account_id = "your_account_id",
  name = "US_male_18-24",
  lifetime_budget = 5000,
  bid_amount = 100,
  targeting = '{"age_min": 18, "age_max": 24, "genders": [1]}',
  campaign_id = "campaign_id",
  end_time = "2025-12-31T23:59:59-0000"
)
```

### Step 3: Monitor and adjust

```r
# Get current survey responses and compute empirical frequencies
survey <- qualtRics::fetch_survey(surveyID = "your_survey_id")
empirical <- get_empirical_freq(survey, location = State, gender = Gender, age = Age)

# Compare to quota targets
comparison <- compare_freq_quota(quota, empirical)

# Automatically pause ad sets that have met their quota
fb_conditionally_enable_disable_adset(comparison_row, access_token = "token")
```

## Function Reference

### Facebook Ad Management
| Function | Description |
|---|---|
| `fb_set_facebook_token()` | Store Facebook API credentials |
| `fb_create_ad_campaign()` | Create a new ad campaign |
| `fb_create_adset()` | Create a targeted ad set |
| `fb_activate_campaign()` | Unpause a campaign |
| `fb_activate_adset()` | Unpause an ad set |
| `fb_pause_campaign()` | Pause a campaign |
| `fb_pause_adset()` | Pause an ad set |
| `fb_delete_campaign()` | Delete a campaign |
| `fb_delete_adset()` | Delete an ad set |
| `fb_list_campaigns()` | List campaigns in an account |
| `fb_view_campaigns()` | View campaign details |
| `fb_view_campaign_details()` | View a single campaign's details |
| `fb_view_campaign_adsets()` | View all ad sets in a campaign |
| `fb_get_metric()` | Get a metric (spend, impressions, etc.) |
| `fb_conditionally_enable_disable_adset()` | Auto-pause/activate based on quota |

### Qualtrics Survey Management
| Function | Description |
|---|---|
| `qual_create_survey()` | Create a new survey |
| `qual_import_questions()` | Import questions from a file |
| `qual_create_response()` | Insert a response into a survey |
| `qual_delete_response()` | Delete a response |
| `qual_delete_survey()` | Delete a survey |
| `write_question_file()` | Format questions for Qualtrics import |

### Quota & Sampling
| Function | Description |
|---|---|
| `get_rel_freq()` | Compute relative frequencies from census data |
| `split_quota_age()` | Parse age group labels into numeric bounds |
| `sort_age_into_quota_groups()` | Match a respondent's age to a quota bracket |
| `get_empirical_freq()` | Compute observed frequencies from survey data |
| `compare_freq_quota()` | Join quota targets with observed counts |
| `create_asl()` | Simulate a synthetic age-sex-location sample |

### Included Datasets
| Dataset | Description |
|---|---|
| `us_quota` | US population by state, age group, and sex (2019 Census Bureau population estimates) |
| `germany_quota` | Germany population by age group and sex (values in thousands) |

The US table was prepared from US Census Bureau 2019 population estimates; see `data-raw/us_quota.R`. The source of the Germany table is not recorded in this repository.

## Background

This package was developed as part of a research project that ran quota-based surveys across 46 countries with over 45,000 respondents recruited through Facebook ads. It was presented at the American Political Science Association (APSA) and Midwest Political Science Association (MPSA) annual meetings.

## License

MIT, see [LICENSE.md](LICENSE.md).
