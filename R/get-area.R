#' List areas of one kind
#'
#' Shortcuts around [get_psgc()] that return a small table of area codes and
#' names for one kind of area, optionally limited to a parent area.
#'
#' @param release A release name from [list_releases()]. Defaults to
#'   [latest_release()].
#' @param region,province,city_mun,mun Parent area(s) to filter by, or `NULL`
#'   (default) for no filter. Give full PSGC codes (e.g. `"0102800000"`) or just
#'   the parent's own digits (e.g. region `"01"`, province `"028"`, city or
#'   municipality `"05"`). City and municipality digits repeat across
#'   provinces, so combine them with `province`, or use the full code.
#' @param name_style How to write region names: `"full"` (default, e.g.
#'   `"Region I (Ilocos Region)"`), `"name"` (`"Ilocos Region"`) or `"short"`
#'   (`"Region I"`, `"NCR"`).
#' @param include_hucs Logical. Include highly urbanized cities (HUCs)?
#'   Defaults to `TRUE`.
#' @param include_cities Logical. Include cities as well as municipalities?
#'   Defaults to `FALSE`.
#' @param trim_area_code Logical. If `FALSE` (default), `area_code` is the full
#'   PSGC code. If `TRUE`, it is only the area's own digits, and the digits of
#'   its parents are added as `region_code`, `province_code` and
#'   `city_mun_code` where they apply.
#' @param include_population_data Logical. If `TRUE`, adds a `population`
#'   column with the latest census figure (`NA` if there is none). Defaults to
#'   `FALSE`.
#' @return A data frame with one row per area, sorted by code, with columns
#'   `area_code` and `area_name`, plus the parent code columns and `population`
#'   when requested.
#'
#'   `get_hucs()` returns only highly urbanized cities. `get_barmm_sga_muns()`
#'   and `get_barmm_sga_barangays()` return the municipalities (clusters in
#'   `"Q1_2023"`) and barangays of the Special Geographic Area of the Bangsamoro
#'   region, which does not exist in `"Q2_2021"`.
#' @name get_areas
#' @examples
#' get_regions(name_style = "short")
#' get_provinces(region = "01")
#' get_hucs(include_population_data = TRUE)
#' get_cities(province = "0102800000")
#' get_muns(province = "028", trim_area_code = TRUE)
#' get_barangays(city_mun = "0102801000")
#' get_barmm_sga_muns()
#' head(get_barmm_sga_barangays())
NULL

#' @rdname get_areas
#' @export
get_regions <- function(release = latest_release(), name_style = c("full", "name", "short"), trim_area_code = FALSE, include_population_data = FALSE) {
  name_style <- match.arg(name_style)
  df_base <- .filter_areas(.get_level(release, "region", include_population_data))

  df <- data.frame(
    area_code = if (trim_area_code) df_base$region_code else df_base$psgc_code,
    area_name = .style_region_name(df_base$area_name, name_style),
    stringsAsFactors = FALSE
  )

  .add_population(df, df_base)
}

#' @rdname get_areas
#' @export
get_provinces <- function(release = latest_release(), region = NULL, trim_area_code = FALSE, include_population_data = FALSE) {
  .get_prov_or_huc(release, "province", region, trim_area_code, include_population_data)
}

#' @rdname get_areas
#' @export
get_hucs <- function(release = latest_release(), region = NULL, trim_area_code = FALSE, include_population_data = FALSE) {
  .get_prov_or_huc(release, "city", region, trim_area_code, include_population_data)
}

#' @rdname get_areas
#' @export
get_cities <- function(release = latest_release(), region = NULL, province = NULL, include_hucs = TRUE, trim_area_code = FALSE, include_population_data = FALSE) {
  df_base <- .get_level(release, "city", include_population_data)
  if (!include_hucs) {
    df_base <- df_base[!toupper(df_base$city_class) %in% "HUC", ]
  }
  .get_city_mun(df_base, region, province, trim_area_code)
}

#' @rdname get_areas
#' @export
get_muns <- function(release = latest_release(), region = NULL, province = NULL, include_cities = FALSE, trim_area_code = FALSE, include_population_data = FALSE) {
  level <- if (include_cities) "city_mun" else "mun"
  df_base <- .get_level(release, level, include_population_data)
  .get_city_mun(df_base, region, province, trim_area_code)
}

#' @rdname get_areas
#' @export
get_barangays <- function(release = latest_release(), region = NULL, province = NULL, city_mun = NULL, trim_area_code = FALSE, include_population_data = FALSE) {
  df_base <- .get_level(release, "barangay", include_population_data)
  df_base <- .filter_areas(df_base, region, province, city_mun)

  if (trim_area_code) {
    df <- data.frame(
      region_code = df_base$region_code,
      province_code = df_base$province_code,
      city_mun_code = df_base$city_mun_code,
      area_code = df_base$barangay_code,
      area_name = df_base$area_name,
      stringsAsFactors = FALSE
    )
  } else {
    df <- .full_code_table(df_base)
  }

  .add_population(df, df_base)
}

#' @rdname get_areas
#' @export
get_barmm_sga_muns <- function(release = latest_release(), trim_area_code = FALSE, include_population_data = FALSE) {
  .check_sga_release(release)
  # Q1_2023 lists the clusters as "SGU" instead of "Mun".
  df_base <- .get_level(release, c("mun", "sgu"), include_population_data)
  .get_city_mun(df_base, province = "999", trim_area_code = trim_area_code)
}

#' @rdname get_areas
#' @export
get_barmm_sga_barangays <- function(release = latest_release(), mun = NULL, trim_area_code = FALSE, include_population_data = FALSE) {
  .check_sga_release(release)
  get_barangays(
    release,
    province = "999",
    city_mun = mun,
    trim_area_code = trim_area_code,
    include_population_data = include_population_data
  )
}
