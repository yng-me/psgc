#' Join two PSGC releases by correspondence
#'
#' Pairs every area in an earlier release with its successor(s) in a later
#' release, side by side in one data frame. Areas are linked with [map_psgc()].
#'
#' @param from Name of the earlier release, from [list_releases()].
#' @param to Name of the later release. Defaults to [latest_release()].
#' @param geographic_level A character vector of geographic levels to filter
#'   by, as in [get_psgc()]. A row is kept if the area has one of these levels
#'   in either release, so a municipality that became a city is found under
#'   both. `NULL` (default) returns all levels.
#' @param changes_only Logical. If `TRUE`, rows with `mapping_type`
#'   `"direct"` (same code in both releases) are dropped. Defaults to `FALSE`.
#' @param suffix A character vector of length 2: the suffixes added to the
#'   columns of the `from` and `to` releases, as in `dplyr` joins. Defaults to
#'   `c("_old", "")`, so the later release keeps the plain column names.
#' @param all_cols Logical. If `FALSE` (default), only the old and new
#'   `psgc_code`, the new `area_name` and `geographic_level`, and
#'   `mapping_type` are returned. If `TRUE`, every column is returned.
#' @return A data frame with one row per pair of corresponding areas. With
#'   `all_cols = TRUE`, it has every [get_psgc()] column twice, with the
#'   suffixes in `suffix`, followed by `mapping_type`, `from_release` and
#'   `to_release`. With the default `all_cols = FALSE`, it has
#'   `psgc_code_old`, `psgc_code`, `area_name`, `geographic_level` and
#'   `mapping_type` (names shown for the default `suffix`).
#'
#'   `mapping_type` is one of:
#'   \describe{
#'     \item{`"direct"`}{The code did not change. Other attributes, such as the
#'       name, may have.}
#'     \item{`"renumbered"`}{The area has a new code. This applies to nearly
#'       every area when `from` is `"Q2_2021"`, which uses 9-digit codes.}
#'     \item{`"split"`}{The area was divided; there is one row per successor.}
#'     \item{`"abolished"`}{No successor is known; the `to` columns are `NA`.
#'       This includes barangays that were merged into others.}
#'     \item{`"new"`}{No predecessor is known; the `from` columns are `NA`.}
#'   }
#'
#'   Rows follow the order of the `from` release, with new areas at the end.
#' @export
#' @examples
#' x <- pair_psgc("Q1_2023", geographic_level = "Prov")
#' head(x)
#'
#' # Only what changed, with every column of both releases
#' pair_psgc("Q2_2024", "Q3_2024", changes_only = TRUE, all_cols = TRUE)
#'
#' # dplyr-style suffixes
#' pair_psgc("Q2_2024", "Q3_2024", changes_only = TRUE, suffix = c("_from", "_to"))
pair_psgc <- function(from, to = latest_release(), geographic_level = NULL,
                      changes_only = FALSE, suffix = c("_old", ""), all_cols = FALSE) {
  if (!is.character(suffix) || length(suffix) != 2 || anyNA(suffix) || suffix[1] == suffix[2]) {
    cli::cli_abort("{.arg suffix} must be a character vector of 2 different strings.")
  }
  # get_psgc() validates the releases; map_psgc() rejects a reversed pair.
  old <- get_psgc(from)
  new <- get_psgc(to)
  links <- map_psgc(old$psgc_code, from = from, to = to)
  added <- setdiff(new$psgc_code, links$new_code)

  df_from <- old[match(c(links$old_code, rep(NA, length(added))), old$psgc_code), ]
  df_to   <- new[match(c(links$new_code, added), new$psgc_code), ]
  cols <- names(df_from)
  names(df_from) <- paste0(cols, suffix[1])
  names(df_to)   <- paste0(cols, suffix[2])
  level_from <- df_from[[paste0("geographic_level", suffix[1])]]
  level_to   <- df_to[[paste0("geographic_level", suffix[2])]]

  out <- cbind(df_from, df_to)
  out$mapping_type <- c(links$mapping_type, rep("new", length(added)))
  out$from_release <- from
  out$to_release   <- to

  if (!is.null(geographic_level)) {
    canonical <- .resolve_geo_levels(geographic_level)
    keep <- level_from %in% canonical | level_to %in% canonical
    out <- out[keep, ]
  }
  if (changes_only) {
    out <- out[out$mapping_type != "direct", ]
  }
  if (!all_cols) {
    out <- out[c(
      paste0("psgc_code", suffix[1]),
      paste0(c("psgc_code", "area_name", "geographic_level"), suffix[2]),
      "mapping_type"
    )]
  }

  rownames(out) <- NULL
  out
}
