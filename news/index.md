# Changelog

## psgc 0.2.1

### New features

- [`pair_psgc()`](https://yng-me.github.io/psgc/reference/pair_psgc.md)
  joins two releases side by side, pairing each area with its
  successor(s) and marking areas that are new or abolished. It returns a
  compact set of columns by default (`all_cols = TRUE` for all), with
  `dplyr`-style `suffix`es.
- New shortcuts for listing one kind of area, optionally within a parent
  area:
  [`get_regions()`](https://yng-me.github.io/psgc/reference/get_areas.md),
  [`get_provinces()`](https://yng-me.github.io/psgc/reference/get_areas.md),
  [`get_hucs()`](https://yng-me.github.io/psgc/reference/get_areas.md),
  [`get_cities()`](https://yng-me.github.io/psgc/reference/get_areas.md),
  [`get_muns()`](https://yng-me.github.io/psgc/reference/get_areas.md),
  [`get_barangays()`](https://yng-me.github.io/psgc/reference/get_areas.md),
  [`get_barmm_sga_muns()`](https://yng-me.github.io/psgc/reference/get_areas.md)
  and
  [`get_barmm_sga_barangays()`](https://yng-me.github.io/psgc/reference/get_areas.md).

### Performance

- `get_psgc(include_population_data = TRUE)` is about 6 times faster for
  all areas.

### Bug fixes

- [`map_psgc()`](https://yng-me.github.io/psgc/reference/map_psgc.md)
  now follows areas that moved to another region, such as those now in
  the Negros Island Region. 1,863 areas that were reported as
  `"abolished"` are now `"renumbered"`.
- [`map_psgc()`](https://yng-me.github.io/psgc/reference/map_psgc.md)
  now returns every successor of Maguindanao, Muzon (City of San Jose
  del Monte) and Barangay 176 (City of Caloocan), which were split.
- Removed the Q2_2021 row for NCR’s First District, which had the same
  code as the City of Manila. `get_psgc_wide("Q2_2021")` no longer lists
  Manila’s 897 barangays twice.
- `correspondence_code` is now `NA` instead of `"000000000"` for 50
  areas in Q2_2026.

## psgc 0.2.0

CRAN release: 2026-11-17

### Bug fixes

- Fixed some population data not showing in Q2_2026 due to incorrect
  padding from the original source.
- Removed the four Q1_2023 NCR district rows that shared the placeholder
  code `0000000000`.
- [`map_psgc()`](https://yng-me.github.io/psgc/reference/map_psgc.md)
  now returns one row per successor for split codes, errors on an
  unknown `from` release, and errors when a code is not in the given
  `from` release (it used to report it as abolished). The never-produced
  `"merged"` type was removed from the docs.
- [`psgc_info()`](https://yng-me.github.io/psgc/reference/psgc_info.md)
  and `get_population(wide = TRUE)` are much faster on large inputs;
  [`psgc_info()`](https://yng-me.github.io/psgc/reference/psgc_info.md)
  lists all missing codes in one error.
- `geographic_level` now ignores case and surrounding spaces, and
  accepts `"Dist"` and `"SGU"`.

### New features

- Added Q3_2026 version of PSGC, now the latest release.
- Added Q2_2021 version of PSGC (first version available from the
  source). It uses the older 9-digit code format;
  [`map_psgc()`](https://yng-me.github.io/psgc/reference/map_psgc.md)
  links it to Q1_2023 through `correspondence_code`, and
  [`psgc_info()`](https://yng-me.github.io/psgc/reference/psgc_info.md)
  and
  [`get_psgc_wide()`](https://yng-me.github.io/psgc/reference/get_psgc_wide.md)
  handle 9-digit codes.

## psgc 0.1.2

CRAN release: 2026-07-25

- Added Q2_2026 version of PSGC

## psgc 0.1.1

### Bug fixes

- `island_region` values are now consistently abbreviated (`"L"`, `"V"`,
  `"M"`) across all releases. Three older releases (Q4_2023, April_2024,
  Q2_2024) had full spellings (“Luzon”, “Visayas”, “Mindanao”) which are
  now recoded during the data build step.

### New features

- [`get_psgc_wide()`](https://yng-me.github.io/psgc/reference/get_psgc_wide.md)
  returns a denormalised wide-format data frame with one row per
  barangay and all four geographic levels (region, province,
  city/municipality, barangay) spread into columns. HUC/ICC barangays
  have `city_mun` / `city_mun_code` set to `NA`; areas with no province
  layer (e.g. Pateros, City of Isabela, Special Geographic Areas) have
  `province` / `province_code` set to `NA` (#get_psgc_wide).

- [`map_psgc()`](https://yng-me.github.io/psgc/reference/map_psgc.md)
  gains a `changes_only` argument. When `TRUE`, only rows where the code
  actually changed (mapping type is not `"direct"`) are returned, making
  it easy to identify renumbered or abolished codes across releases.

### Performance

- [`map_psgc()`](https://yng-me.github.io/psgc/reference/map_psgc.md)
  has been rewritten with a fully vectorised algorithm. The crosswalk is
  pre-split by hop once per call and all codes are processed
  simultaneously at each hop using
  [`match()`](https://rdrr.io/r/base/match.html), replacing the previous
  per-code loop. This yields roughly a 500× speed-up for large code
  vectors (e.g. 1 000 codes: 94 s → \< 0.2 s).

## psgc 0.1.0

CRAN release: 2026-05-13

- Initial CRAN submission.
