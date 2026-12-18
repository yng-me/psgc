test_that("every area of both releases appears", {
  for (from in c("Q2_2021", "Q1_2023", "Q2_2026")) {
    x <- pair_psgc(from, suffix = c("_from", "_to"))
    expect_setequal(na.omit(x$psgc_code_from), get_psgc(from)$psgc_code)
    expect_setequal(na.omit(x$psgc_code_to), get_psgc()$psgc_code)
    expect_false(anyDuplicated(x[c("psgc_code_from", "psgc_code_to")]) > 0)
    expect_equal(is.na(x$psgc_code_from), x$mapping_type == "new")
    expect_equal(is.na(x$psgc_code_to), x$mapping_type == "abolished")
  }
})

test_that("columns come from both releases", {
  x <- pair_psgc("Q1_2023", "Q4_2023", all_cols = TRUE)
  cols <- names(get_psgc())
  expect_named(x, c(
    paste0(cols, "_old"), cols,
    "mapping_type", "from_release", "to_release"
  ))
  i <- which(x$mapping_type == "renumbered")[1]
  expect_equal(x$area_name[i], psgc_info(x$psgc_code[i], "Q4_2023")$area_name)
})

test_that("default columns are compact and follow suffix", {
  expect_named(
    pair_psgc("Q2_2024", "Q3_2024"),
    c("psgc_code_old", "psgc_code", "area_name", "geographic_level", "mapping_type")
  )
  expect_named(
    pair_psgc("Q2_2024", "Q3_2024", suffix = c("", "_new"), geographic_level = "Reg"),
    c("psgc_code", "psgc_code_new", "area_name_new", "geographic_level_new", "mapping_type")
  )
})

test_that("bad suffix is rejected", {
  expect_error(pair_psgc("Q2_2024", suffix = "_x"), class = "rlang_error")
  expect_error(pair_psgc("Q2_2024", suffix = c("_x", "_x")), class = "rlang_error")
  expect_error(pair_psgc("Q2_2024", suffix = c(1, 2)), class = "rlang_error")
})

test_that("a split area has one row per successor", {
  x <- pair_psgc("Q2_2024", "Q3_2024", changes_only = TRUE)
  expect_equal(x$area_name[x$mapping_type == "split"], paste0("Barangay 176-", LETTERS[1:6]))
  expect_setequal(x$mapping_type, c("split", "new"))
})

test_that("geographic_level keeps areas that match in either release", {
  x <- pair_psgc("Q1_2023", geographic_level = "City", all_cols = TRUE)
  expect_true(any(x$geographic_level_old %in% "Mun" & x$geographic_level %in% "City"))
  expect_setequal(na.omit(x$psgc_code), get_cities()$area_code)
})

test_that("bad release pairs are rejected", {
  expect_error(pair_psgc("Q1_2026", "Q1_2023"), class = "rlang_error")
  expect_error(pair_psgc("nope"), class = "rlang_error")
  expect_error(pair_psgc("Q1_2023", "nope"), class = "rlang_error")
})
