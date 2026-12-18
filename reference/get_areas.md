# List areas of one kind

Shortcuts around \[get_psgc()\] that return a small table of area codes
and names for one kind of area, optionally limited to a parent area.

## Usage

``` r
get_regions(
  release = latest_release(),
  name_style = c("full", "name", "short"),
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_provinces(
  release = latest_release(),
  region = NULL,
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_hucs(
  release = latest_release(),
  region = NULL,
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_cities(
  release = latest_release(),
  region = NULL,
  province = NULL,
  include_hucs = TRUE,
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_muns(
  release = latest_release(),
  region = NULL,
  province = NULL,
  include_cities = FALSE,
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_barangays(
  release = latest_release(),
  region = NULL,
  province = NULL,
  city_mun = NULL,
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_barmm_sga_muns(
  release = latest_release(),
  trim_area_code = FALSE,
  include_population_data = FALSE
)

get_barmm_sga_barangays(
  release = latest_release(),
  mun = NULL,
  trim_area_code = FALSE,
  include_population_data = FALSE
)
```

## Arguments

- release:

  A release name from \[list_releases()\]. Defaults to
  \[latest_release()\].

- name_style:

  How to write region names: \`"full"\` (default, e.g. \`"Region I
  (Ilocos Region)"\`), \`"name"\` (\`"Ilocos Region"\`) or \`"short"\`
  (\`"Region I"\`, \`"NCR"\`).

- trim_area_code:

  Logical. If \`FALSE\` (default), \`area_code\` is the full PSGC code.
  If \`TRUE\`, it is only the area's own digits, and the digits of its
  parents are added as \`region_code\`, \`province_code\` and
  \`city_mun_code\` where they apply.

- include_population_data:

  Logical. If \`TRUE\`, adds a \`population\` column with the latest
  census figure (\`NA\` if there is none). Defaults to \`FALSE\`.

- region, province, city_mun, mun:

  Parent area(s) to filter by, or \`NULL\` (default) for no filter. Give
  full PSGC codes (e.g. \`"0102800000"\`) or just the parent's own
  digits (e.g. region \`"01"\`, province \`"028"\`, city or municipality
  \`"05"\`). City and municipality digits repeat across provinces, so
  combine them with \`province\`, or use the full code.

- include_hucs:

  Logical. Include highly urbanized cities (HUCs)? Defaults to \`TRUE\`.

- include_cities:

  Logical. Include cities as well as municipalities? Defaults to
  \`FALSE\`.

## Value

A data frame with one row per area, sorted by code, with columns
\`area_code\` and \`area_name\`, plus the parent code columns and
\`population\` when requested.

\`get_hucs()\` returns only highly urbanized cities.
\`get_barmm_sga_muns()\` and \`get_barmm_sga_barangays()\` return the
municipalities (clusters in \`"Q1_2023"\`) and barangays of the Special
Geographic Area of the Bangsamoro region, which does not exist in
\`"Q2_2021"\`.

## Examples

``` r
get_regions(name_style = "short")
#>     area_code   area_name
#> 1  0100000000    Region I
#> 2  0200000000   Region II
#> 3  0300000000  Region III
#> 4  0400000000 Region IV-A
#> 5  0500000000    Region V
#> 6  0600000000   Region VI
#> 7  0700000000  Region VII
#> 8  0800000000 Region VIII
#> 9  0900000000   Region IX
#> 10 1000000000    Region X
#> 11 1100000000   Region XI
#> 12 1200000000  Region XII
#> 13 1300000000         NCR
#> 14 1400000000         CAR
#> 15 1600000000 Region XIII
#> 16 1700000000    MIMAROPA
#> 17 1800000000         NIR
#> 18 1900000000       BARMM
get_provinces(region = "01")
#>    area_code    area_name
#> 1 0102800000 Ilocos Norte
#> 2 0102900000   Ilocos Sur
#> 3 0103300000     La Union
#> 4 0105500000   Pangasinan
get_hucs(include_population_data = TRUE)
#>     area_code               area_name population
#> 1  0330100000         City of Angeles     483452
#> 2  0331400000        City of Olongapo     264903
#> 3  0431200000          City of Lucena     280331
#> 4  0631000000          City of Iloilo     473728
#> 5  0730600000            City of Cebu     965332
#> 6  0731100000       City of Lapu-Lapu     497813
#> 7  0731300000         City of Mandaue     364482
#> 8  0831600000        City of Tacloban     259353
#> 9  0931700000       City of Zamboanga    1018849
#> 10 1030500000  City of Cagayan De Oro     741617
#> 11 1030900000          City of Iligan     368132
#> 12 1130700000           City of Davao    1848947
#> 13 1230800000  City of General Santos     722059
#> 14 1380100000        City of Caloocan    1712945
#> 15 1380200000       City of Las Piñas     615549
#> 16 1380300000          City of Makati     309770
#> 17 1380400000         City of Malabon     389929
#> 18 1380500000     City of Mandaluyong     465902
#> 19 1380600000          City of Manila    1902590
#> 20 1380700000        City of Marikina     471323
#> 21 1380800000      City of Muntinlupa     552225
#> 22 1380900000         City of Navotas     252878
#> 23 1381000000       City of Parañaque     703245
#> 24 1381100000              Pasay City     453186
#> 25 1381200000           City of Pasig     853050
#> 26 1381300000             Quezon City    3084270
#> 27 1381400000        City of San Juan     134312
#> 28 1381500000          City of Taguig    1308085
#> 29 1381600000      City of Valenzuela     725173
#> 30 1430300000          City of Baguio     368426
#> 31 1630400000          City of Butuan     385530
#> 32 1731500000 City of Puerto Princesa     316384
#> 33 1830200000         City of Bacolod     624787
get_cities(province = "0102800000")
#>    area_code     area_name
#> 1 0102805000 City of Batac
#> 2 0102812000 City of Laoag
get_muns(province = "028", trim_area_code = TRUE)
#>    region_code province_code area_code   area_name
#> 1           01           028        01       Adams
#> 2           01           028        02     Bacarra
#> 3           01           028        03       Badoc
#> 4           01           028        04      Bangui
#> 5           01           028        06      Burgos
#> 6           01           028        07      Carasi
#> 7           01           028        08    Currimao
#> 8           01           028        09     Dingras
#> 9           01           028        10    Dumalneg
#> 10          01           028        11       Banna
#> 11          01           028        13      Marcos
#> 12          01           028        14   Nueva Era
#> 13          01           028        15    Pagudpud
#> 14          01           028        16       Paoay
#> 15          01           028        17    Pasuquin
#> 16          01           028        18      Piddig
#> 17          01           028        19      Pinili
#> 18          01           028        20 San Nicolas
#> 19          01           028        21      Sarrat
#> 20          01           028        22     Solsona
#> 21          01           028        23      Vintar
get_barangays(city_mun = "0102801000")
#>    area_code area_name
#> 1 0102801001     Adams
get_barmm_sga_muns()
#>    area_code    area_name
#> 1 1999901000    Kapalawan
#> 2 1999902000 Old Kaabakan
#> 3 1999903000   Kadayangan
#> 4 1999904000    Nabalawag
#> 5 1999905000   Pahamuddin
#> 6 1999906000    Malidegao
#> 7 1999907000    Ligawasan
#> 8 1999908000      Tugunan
head(get_barmm_sga_barangays())
#>    area_code area_name
#> 1 1999901001  Kib-Ayao
#> 2 1999901002  Kitulaan
#> 3 1999901003  Langogan
#> 4 1999901004 Manarapan
#> 5 1999901005  Nasapian
#> 6 1999901006 Pebpoloan
```
