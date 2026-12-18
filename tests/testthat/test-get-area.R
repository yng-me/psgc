test_that("each function returns every area of its kind with full codes", {
  level <- function(x) get_psgc(geographic_level = x)$psgc_code
  expect_equal(get_regions()$area_code, level("Reg"))
  expect_equal(get_provinces()$area_code, level("Prov"))
  expect_equal(get_cities()$area_code, level("City"))
  expect_equal(get_muns()$area_code, level("Mun"))
  expect_equal(get_muns(include_cities = TRUE)$area_code, level("city_mun"))
  expect_equal(get_barangays()$area_code, level("Bgy"))
  expect_equal(nrow(get_hucs()), 33)
  expect_equal(nrow(get_cities(include_hucs = FALSE)), nrow(get_cities()) - 33)
})

test_that("filters accept full codes and their own digits", {
  expect_true(all(startsWith(get_provinces(region = "01")$area_code, "01")))
  expect_equal(get_provinces(region = "0100000000"), get_provinces(region = 1))
  expect_equal(get_provinces(region = "1, 2"), get_provinces(region = c("01", "02")))
  expect_equal(get_muns(province = "0102800000"), get_muns(province = "028"))
  expect_equal(
    get_barangays(city_mun = "0102801000"),
    get_barangays(province = "028", city_mun = "01")
  )
  expect_equal(get_muns("Q2_2021", province = "012800000"), get_muns("Q2_2021", province = "28"))
  expect_equal(nrow(get_provinces(region = "99")), 0)
})

test_that("filters reject bad codes", {
  expect_error(get_muns(region = "NCR"), class = "rlang_error")
  expect_error(get_muns(region = c("01", "NCR")), class = "rlang_error")
  expect_error(get_muns(region = NA), class = "rlang_error")
  expect_error(get_muns(region = "012"), class = "rlang_error")
})

test_that("trim_area_code splits the code into its parts", {
  expect_equal(
    unlist(get_barangays(city_mun = "0102801000", trim_area_code = TRUE)[1, 1:4], use.names = FALSE),
    c("01", "028", "01", "001")
  )
  expect_equal(get_regions(trim_area_code = TRUE)$area_code[1], "01")
})

test_that("trimmed HUC codes are unique in every release", {
  for (rel in list_releases()) {
    h <- get_hucs(rel, trim_area_code = TRUE)
    expect_equal(nrow(h), 33)
    expect_false(anyDuplicated(h[c("region_code", "area_code")]) > 0)
  }
})

test_that("include_population_data works where some areas have no population", {
  for (rel in c("Q2_2021", latest_release())) {
    for (f in list(get_regions, get_provinces, get_hucs, get_cities, get_muns, get_barangays)) {
      expect_type(f(rel, include_population_data = TRUE)$population, "integer")
    }
  }
  expect_true(anyNA(get_provinces("Q2_2021", include_population_data = TRUE)$population))
})

test_that("population is the latest census figure", {
  pop <- get_population(geographic_level = "Reg")
  pop <- pop[pop$year == max(pop$year), ]
  r <- get_regions(include_population_data = TRUE)
  expect_equal(r$population, pop$population[match(r$area_code, pop$psgc_code)])
})

test_that("name_style controls region names", {
  one <- function(style, code) {
    r <- get_regions(name_style = style)
    r$area_name[r$area_code == code]
  }
  expect_equal(one("full", "0100000000"), "Region I (Ilocos Region)")
  expect_equal(one("name", "0100000000"), "Ilocos Region")
  expect_equal(one("short", "0100000000"), "Region I")
  expect_equal(one("name", "1300000000"), "National Capital Region")
  expect_equal(one("short", "1300000000"), "NCR")
  expect_error(get_regions(name_style = "nope"))
})

test_that("SGA functions cover every release that has the area", {
  for (rel in list_releases()[-1]) {
    expect_equal(nrow(get_barmm_sga_muns(rel)), 8)
    expect_equal(nrow(get_barmm_sga_barangays(rel)), 63)
  }
  expect_error(get_barmm_sga_muns("Q2_2021"), class = "rlang_error")
  expect_error(get_barmm_sga_barangays("nope"), class = "rlang_error")
  first <- get_barmm_sga_muns()$area_code[1]
  expect_equal(
    get_barmm_sga_barangays(mun = first),
    get_barmm_sga_barangays(mun = substr(first, 6, 7))
  )
})
