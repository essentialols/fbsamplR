#' Split Quota Age Groups into Separate Columns
#'
#' Takes a quota data frame and splits the age group labels (e.g., `"18-24"`,
#' `"65+"`) into numeric `lower` and `upper` bound columns.
#'
#' @param quota A data frame containing an age group column with labels like
#'   `"18-24"` or `"65+"`.
#' @param age_variable Unquoted name of the age group column. Defaults to
#'   `age`.
#'
#' @return A data frame with columns `age_bracket`, `lower`, and `upper`.
#'   For open-ended groups (e.g., `"65+"`), `upper` is set to `Inf`.
#' @export
#'
#' @examples
#' split_quota_age(us_quota, age_group)
split_quota_age <- function(quota, age_variable = age) {
  age_variable <- rlang::enquo(age_variable)
  new_quota <- quota %>%
    dplyr::ungroup() %>%
    dplyr::distinct(!!age_variable) %>%
    dplyr::rename(age_bracket = !!age_variable)

  parts <- strsplit(as.character(new_quota$age_bracket), "\\-|\\+")
  new_quota$lower <- vapply(parts, function(p) suppressWarnings(as.numeric(p[1])), numeric(1))
  new_quota$upper <- vapply(
    parts,
    function(p) if (length(p) >= 2L) suppressWarnings(as.numeric(p[2])) else Inf,
    numeric(1)
  )
  new_quota
}
