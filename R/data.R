#' US Census Quota Data
#'
#' Population counts by state, age group, and sex from the US Census Bureau's 2019 population estimates.
#' Used as a sampling quota for demographically representative surveys.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{state}{US state name}
#'   \item{sex}{Gender (`"male"` or `"female"`)}
#'   \item{age_group}{Age range as a character string (e.g., `"0-4"`, `"85"`)}
#'   \item{population}{Population count}
#' }
#' @source US Census Bureau, Population Division, State Characteristics
#'   Population Estimates (SC-EST2019-AGESEX-CIV, civilian population by
#'   single year of age and sex, 1 July 2019), aggregated to 5-year age groups;
#'   see `data-raw/us_quota.R`.
"us_quota"

#' Germany Census Quota Data
#'
#' Population counts by age group and sex for Germany. Used as a sampling
#' quota for demographically representative surveys.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{name}{Country name (`"Germany"`)}
#'   \item{age}{Age range as a character string (e.g., `"0-4"`)}
#'   \item{gender}{Gender (`"male"` or `"female"`)}
#'   \item{value}{Population count in thousands}
#' }
#' @source The original source of this table is not recorded in the package
#'   repository. Treat it as illustrative and verify against official German
#'   statistics before relying on it.
"germany_quota"
