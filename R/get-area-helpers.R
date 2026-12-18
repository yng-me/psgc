.get_prov_or_huc <- function(release, geographic_level, region, trim_area_code, include_population_data) {
  df_base <- .get_level(release, geographic_level, include_population_data)

  if (geographic_level == "city") {
    df_base <- df_base[toupper(df_base$city_class) %in% "HUC", ]
  }

  df_base <- .filter_areas(df_base, region = region)

  if (trim_area_code) {
    area_code <- df_base$province_code
    # In 9-digit codes (Q2_2021) an HUC shares its province digits with others,
    # so the city digits are needed to identify it.
    if (geographic_level == "city" && nchar(df_base$psgc_code[1]) %in% 9L) {
      area_code <- paste0(area_code, df_base$city_mun_code)
    }
    df <- data.frame(
      region_code = df_base$region_code,
      area_code = area_code,
      area_name = df_base$area_name,
      stringsAsFactors = FALSE
    )
  } else {
    df <- .full_code_table(df_base)
  }

  .add_population(df, df_base)
}

.get_city_mun <- function(df_base, region = NULL, province = NULL, trim_area_code = FALSE) {
  df_base <- .filter_areas(df_base, region = region, province = province)

  if (trim_area_code) {
    df <- data.frame(
      region_code = df_base$region_code,
      province_code = df_base$province_code,
      area_code = df_base$city_mun_code,
      area_name = df_base$area_name,
      stringsAsFactors = FALSE
    )
  } else {
    df <- .full_code_table(df_base)
  }

  .add_population(df, df_base)
}

.full_code_table <- function(df_base) {
  data.frame(
    area_code = df_base$psgc_code,
    area_name = df_base$area_name,
    stringsAsFactors = FALSE
  )
}

# The Special Geographic Area first appears in Q1_2023.
.check_sga_release <- function(release) {
  if (identical(release, "Q2_2021")) {
    cli::cli_abort(
      "Release {.val {release}} has no Special Geographic Area. Use {.val Q1_2023} or later."
    )
  }
}

# Split codes into their parts: RR PPP MM BBB, or RR PP MM BBB when 9 digits.
.parse_psgc <- function(psgc_code) {
  prov_end <- nchar(psgc_code) - 5L
  data.frame(
    region_code   = substr(psgc_code, 1L, 2L),
    province_code = substr(psgc_code, 3L, prov_end),
    city_mun_code = substr(psgc_code, prov_end + 1L, prov_end + 2L),
    barangay_code = substr(psgc_code, prov_end + 3L, prov_end + 5L),
    stringsAsFactors = FALSE
  )
}

# Add the code parts as columns, keep the areas under the given parents and
# sort by code.
.filter_areas <- function(df_base, region = NULL, province = NULL, city_mun = NULL) {
  width <- nchar(df_base$psgc_code[1])
  df_base <- cbind(df_base, .parse_psgc(df_base$psgc_code))
  prov_end <- width - 5L
  keep <- .in_parent(region, df_base$psgc_code, 1L, 2L) &
    .in_parent(province, df_base$psgc_code, 3L, prov_end) &
    .in_parent(city_mun, df_base$psgc_code, prov_end + 1L, prov_end + 2L)
  df_base <- df_base[keep, , drop = FALSE]
  df_base[order(df_base$psgc_code), , drop = FALSE]
}

# Is each code under one of the parents in `x`? A parent is either a full PSGC
# code or just its own digits (positions start to end; leading zeros optional).
# Accepts c("1", "2") as well as "1, 2".
.in_parent <- function(x, psgc_code, start, end) {
  if (is.null(x)) return(rep(TRUE, length(psgc_code)))

  x <- trimws(unlist(strsplit(as.character(x), ",", fixed = TRUE)))
  x <- x[is.na(x) | nzchar(x)]

  width <- end - start + 1L
  full  <- nchar(x) == nchar(psgc_code[1])
  bad   <- !grepl("^[0-9]+$", x) | (!full & nchar(x) > width)
  if (any(bad)) {
    cli::cli_abort(c(
      "Invalid area code{?s} in filter: {.val {x[bad]}}.",
      i = "Use a full PSGC code or its {width}-digit part."
    ))
  }

  substr(psgc_code, 1L, end) %in% substr(x[full], 1L, end) |
    substr(psgc_code, start, end) %in% sprintf("%0*d", width, as.integer(x[!full]))
}

# Areas of the given level(s), with their latest census figure if requested.
# Looks the figure up directly: get_psgc()'s nested population_data is slow.
.get_level <- function(release, geographic_level, include_population_data) {
  df <- get_psgc(release, geographic_level)
  if (include_population_data) {
    pop <- psgc_population[[release]]
    pop <- pop[order(pop$year, decreasing = TRUE), ]
    df$population <- pop$population[match(df$psgc_code, pop$psgc_code)]
  }
  df
}

.add_population <- function(df, df_base) {
  df$population <- df_base$population
  df
}

# Region names look like "Region I (Ilocos Region)" or "National Capital
# Region (NCR)": which part is the short form depends on the region.
.style_region_name <- function(regions, name_style) {
  if (name_style == "full") return(regions)

  inside  <- trimws(sub(".*\\(([^)]*)\\).*", "\\1", regions))
  outside <- trimws(gsub("\\s*\\([^)]*\\)", "", regions))
  acronym <- grepl("\\b(NCR|NIR|B?ARMM|CAR)\\b", regions, ignore.case = TRUE)

  if (name_style == "name") return(ifelse(acronym, outside, inside))

  short <- ifelse(acronym, inside, outside)
  ifelse(grepl("^MIMAROPA", short, ignore.case = TRUE), "MIMAROPA", short)
}
