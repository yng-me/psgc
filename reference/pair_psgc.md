# Join two PSGC releases by correspondence

Pairs every area in an earlier release with its successor(s) in a later
release, side by side in one data frame. Areas are linked with
\[map_psgc()\].

## Usage

``` r
pair_psgc(
  from,
  to = latest_release(),
  geographic_level = NULL,
  changes_only = FALSE,
  suffix = c("_old", ""),
  all_cols = FALSE
)
```

## Arguments

- from:

  Name of the earlier release, from \[list_releases()\].

- to:

  Name of the later release. Defaults to \[latest_release()\].

- geographic_level:

  A character vector of geographic levels to filter by, as in
  \[get_psgc()\]. A row is kept if the area has one of these levels in
  either release, so a municipality that became a city is found under
  both. \`NULL\` (default) returns all levels.

- changes_only:

  Logical. If \`TRUE\`, rows with \`mapping_type\` \`"direct"\` (same
  code in both releases) are dropped. Defaults to \`FALSE\`.

- suffix:

  A character vector of length 2: the suffixes added to the columns of
  the \`from\` and \`to\` releases, as in \`dplyr\` joins. Defaults to
  \`c("\_old", "")\`, so the later release keeps the plain column names.

- all_cols:

  Logical. If \`FALSE\` (default), only the old and new \`psgc_code\`,
  the new \`area_name\` and \`geographic_level\`, and \`mapping_type\`
  are returned. If \`TRUE\`, every column is returned.

## Value

A data frame with one row per pair of corresponding areas. With
\`all_cols = TRUE\`, it has every \[get_psgc()\] column twice, with the
suffixes in \`suffix\`, followed by \`mapping_type\`, \`from_release\`
and \`to_release\`. With the default \`all_cols = FALSE\`, it has
\`psgc_code_old\`, \`psgc_code\`, \`area_name\`, \`geographic_level\`
and \`mapping_type\` (names shown for the default \`suffix\`).

\`mapping_type\` is one of:

- \`"direct"\`:

  The code did not change. Other attributes, such as the name, may have.

- \`"renumbered"\`:

  The area has a new code. This applies to nearly every area when
  \`from\` is \`"Q2_2021"\`, which uses 9-digit codes.

- \`"split"\`:

  The area was divided; there is one row per successor.

- \`"abolished"\`:

  No successor is known; the \`to\` columns are \`NA\`. This includes
  barangays that were merged into others.

- \`"new"\`:

  No predecessor is known; the \`from\` columns are \`NA\`.

Rows follow the order of the \`from\` release, with new areas at the
end.

## Examples

``` r
x <- pair_psgc("Q1_2023", geographic_level = "Prov")
head(x)
#>   psgc_code_old  psgc_code    area_name geographic_level mapping_type
#> 1    0102800000 0102800000 Ilocos Norte             Prov       direct
#> 2    0102900000 0102900000   Ilocos Sur             Prov       direct
#> 3    0103300000 0103300000     La Union             Prov       direct
#> 4    0105500000 0105500000   Pangasinan             Prov       direct
#> 5    0200900000 0200900000      Batanes             Prov       direct
#> 6    0201500000 0201500000      Cagayan             Prov       direct

# Only what changed, with every column of both releases
pair_psgc("Q2_2024", "Q3_2024", changes_only = TRUE, all_cols = TRUE)
#>   psgc_code_old area_name_old correspondence_code_old geographic_level_old
#> 1    1380100176  Barangay 176               137501176                  Bgy
#> 2    1380100176  Barangay 176               137501176                  Bgy
#> 3    1380100176  Barangay 176               137501176                  Bgy
#> 4    1380100176  Barangay 176               137501176                  Bgy
#> 5    1380100176  Barangay 176               137501176                  Bgy
#> 6    1380100176  Barangay 176               137501176                  Bgy
#> 7          <NA>          <NA>                    <NA>                 <NA>
#> 8          <NA>          <NA>                    <NA>                 <NA>
#>   old_name_old city_class_old income_classification_old urban_rural_old
#> 1         <NA>           <NA>                      <NA>               U
#> 2         <NA>           <NA>                      <NA>               U
#> 3         <NA>           <NA>                      <NA>               U
#> 4         <NA>           <NA>                      <NA>               U
#> 5         <NA>           <NA>                      <NA>               U
#> 6         <NA>           <NA>                      <NA>               U
#> 7         <NA>           <NA>                      <NA>            <NA>
#> 8         <NA>           <NA>                      <NA>            <NA>
#>   island_region_old  psgc_code          area_name correspondence_code
#> 1                 L 1380100189     Barangay 176-A                <NA>
#> 2                 L 1380100190     Barangay 176-B                <NA>
#> 3                 L 1380100191     Barangay 176-C                <NA>
#> 4                 L 1380100192     Barangay 176-D                <NA>
#> 5                 L 1380100193     Barangay 176-E                <NA>
#> 6                 L 1380100194     Barangay 176-F                <NA>
#> 7              <NA> 1206317017 Juan-Loreto Tamayo                <NA>
#> 8              <NA> 1606801027        Guinhalinan                <NA>
#>   geographic_level     old_name city_class income_classification urban_rural
#> 1              Bgy Barangay 176       <NA>                  <NA>           -
#> 2              Bgy Barangay 176       <NA>                  <NA>           -
#> 3              Bgy Barangay 176       <NA>                  <NA>           -
#> 4              Bgy Barangay 176       <NA>                  <NA>           -
#> 5              Bgy Barangay 176       <NA>                  <NA>           -
#> 6              Bgy Barangay 176       <NA>                  <NA>           -
#> 7              Bgy         <NA>       <NA>                  <NA>           -
#> 8              Bgy         <NA>       <NA>                  <NA>           -
#>   island_region mapping_type from_release to_release
#> 1             L        split      Q2_2024    Q3_2024
#> 2             L        split      Q2_2024    Q3_2024
#> 3             L        split      Q2_2024    Q3_2024
#> 4             L        split      Q2_2024    Q3_2024
#> 5             L        split      Q2_2024    Q3_2024
#> 6             L        split      Q2_2024    Q3_2024
#> 7             M          new      Q2_2024    Q3_2024
#> 8             M          new      Q2_2024    Q3_2024

# dplyr-style suffixes
pair_psgc("Q2_2024", "Q3_2024", changes_only = TRUE, suffix = c("_from", "_to"))
#>   psgc_code_from psgc_code_to       area_name_to geographic_level_to
#> 1     1380100176   1380100189     Barangay 176-A                 Bgy
#> 2     1380100176   1380100190     Barangay 176-B                 Bgy
#> 3     1380100176   1380100191     Barangay 176-C                 Bgy
#> 4     1380100176   1380100192     Barangay 176-D                 Bgy
#> 5     1380100176   1380100193     Barangay 176-E                 Bgy
#> 6     1380100176   1380100194     Barangay 176-F                 Bgy
#> 7           <NA>   1206317017 Juan-Loreto Tamayo                 Bgy
#> 8           <NA>   1606801027        Guinhalinan                 Bgy
#>   mapping_type
#> 1        split
#> 2        split
#> 3        split
#> 4        split
#> 5        split
#> 6        split
#> 7          new
#> 8          new
```
