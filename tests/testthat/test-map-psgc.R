test_that("map_psgc() returns a data.frame", {
  expect_s3_class(map_psgc("0100000000"), "data.frame")
})

test_that("map_psgc() result has the required columns", {
  result <- map_psgc("0100000000")
  expect_true(all(c("old_code", "new_code", "mapping_type", "from_release", "to_release") %in% names(result)))
})

test_that("a stable code maps as 'direct' across all releases", {
  # Region I has existed in every release
  result <- map_psgc("0100000000", from = "Q1_2023", to = "Q1_2026")
  expect_equal(result$mapping_type, "direct")
  expect_equal(result$new_code, "0100000000")
})

test_that("map_psgc() is vectorised — two codes return two rows", {
  result <- map_psgc(c("0100000000", "0102800000"))
  expect_equal(nrow(result), 2)
})

test_that("map_psgc() with from = 'auto' resolves release correctly", {
  result <- map_psgc("0100000000")
  expect_false(is.na(result$from_release))
})

test_that("map_psgc() errors on backward mapping", {
  expect_error(
    map_psgc("0100000000", from = "Q1_2026", to = "Q1_2023"),
    class = "rlang_error"
  )
})

test_that("map_psgc() errors on unknown code", {
  expect_error(map_psgc("9999999999"), class = "rlang_error")
})

test_that("map_psgc() errors on unknown target release", {
  expect_error(
    map_psgc("0100000000", to = "Q9_2099"),
    class = "rlang_error"
  )
})

test_that("an abolished code maps to NA new_code with mapping_type 'abolished'", {
  # 0402103002 (Aniban I) was renumbered, so let's use a code that is
  # genuinely abolished (no successor) — any code in Q1_2023 not in Q4_2023
  # other than 0402103002. We locate one via the crosswalk directly.
  abolished_code <- psgc:::psgc_crosswalk[
    psgc:::psgc_crosswalk$from_release == "Q1_2023" &
      psgc:::psgc_crosswalk$to_release == "Q4_2023" &
      psgc:::psgc_crosswalk$mapping_type == "abolished",
    "old_code"
  ][1]
  result <- map_psgc(abolished_code, from = "Q1_2023", to = "Q4_2023")
  expect_equal(nrow(result), 1)
  expect_true(is.na(result$new_code))
  expect_equal(result$mapping_type, "abolished")
})

test_that("a renumbered code maps to its new code with mapping_type 'renumbered'", {
  # 0402103002 (Aniban I) -> 0402103076 (Aniban 1) in Q1_2023 -> Q4_2023
  result <- map_psgc("0402103002", from = "Q1_2023", to = "Q4_2023")
  expect_equal(result$new_code, "0402103076")
  expect_equal(result$mapping_type, "renumbered")
})

test_that("map_psgc() completes 500 codes in under 5 seconds", {
  brgys <- get_psgc(geographic_level = "Bgy")
  set.seed(42)
  codes <- sample(brgys$psgc_code, 500)
  elapsed <- system.time(map_psgc(codes))["elapsed"]
  expect_lt(elapsed, 5)
})

# ── changes_only ──────────────────────────────────────────────────────────────

test_that("map_psgc(changes_only=TRUE) excludes direct mappings", {
  result <- map_psgc(c("0100000000", "0402103002"), from = "Q1_2023", to = "Q4_2023",
                     changes_only = TRUE)
  expect_false("direct" %in% result$mapping_type)
})

test_that("map_psgc(changes_only=TRUE) returns fewer rows than changes_only=FALSE", {
  codes  <- get_psgc(geographic_level = "Bgy", release = "Q1_2023")$psgc_code
  full   <- map_psgc(codes, from = "Q1_2023", to = "Q4_2023")
  filtered <- map_psgc(codes, from = "Q1_2023", to = "Q4_2023", changes_only = TRUE)
  expect_lt(nrow(filtered), nrow(full))
  expect_true(nrow(filtered) > 0)
})

test_that("map_psgc(changes_only=TRUE) result contains only changed codes", {
  codes  <- get_psgc(geographic_level = "Bgy", release = "Q1_2023")$psgc_code
  result <- map_psgc(codes, from = "Q1_2023", to = "Q4_2023", changes_only = TRUE)
  expect_true(all(result$mapping_type != "direct"))
})

test_that("map_psgc(changes_only=FALSE) is the default behaviour", {
  codes <- c("0100000000", "0402103002")
  expect_identical(
    map_psgc(codes, from = "Q1_2023", to = "Q4_2023"),
    map_psgc(codes, from = "Q1_2023", to = "Q4_2023", changes_only = FALSE)
  )
})

test_that("map_psgc() links 9-digit Q2_2021 codes to Q1_2023", {
  codes  <- get_psgc("Q2_2021", geographic_level = "Bgy")$psgc_code
  result <- map_psgc(codes, from = "Q2_2021", to = "Q1_2023")
  expect_lt(mean(result$mapping_type == "abolished"), 0.01)
  expect_equal(map_psgc("012801001", to = "Q1_2023")$new_code, "0102801001")
})

test_that("map_psgc() maps Manila (Q2_2021) to its real code, not a placeholder", {
  result <- map_psgc("133900000", to = "Q1_2023")
  expect_equal(result$new_code, "1380600000")
})

test_that("map_psgc() returns one row per successor of a split code", {
  # Fake crosswalk entry: Q1_2023 code splits into two Q4_2023 codes.
  cw <- psgc_crosswalk
  extra <- data.frame(from_release = "Q1_2023", to_release = "Q4_2023",
                      old_code = "0100000000", new_code = "0100000001",
                      mapping_type = "split", stringsAsFactors = FALSE)
  cw$mapping_type[cw$from_release == "Q1_2023" & cw$old_code == "0100000000"] <- "split"
  local_mocked_bindings(psgc_crosswalk = rbind(cw, extra))
  result <- map_psgc(c("0100000000", "0102800000"), from = "Q1_2023", to = "Q4_2023")
  expect_equal(result$old_code, c("0100000000", "0100000000", "0102800000"))
  expect_setequal(result$new_code[1:2], c("0100000000", "0100000001"))
  expect_equal(result$mapping_type[1:2], c("split", "split"))
})

test_that("map_psgc() errors on an unknown from release", {
  expect_error(map_psgc("0100000000", from = "bogus"), "Unknown source release")
})

test_that("map_psgc() errors when a code is not in the given from release", {
  expect_error(map_psgc("0102800000", from = "Q2_2021"), "not found")
})

test_that("areas that moved to another region are followed", {
  bago <- map_psgc("0604502000", from = "Q1_2023")
  expect_equal(bago$new_code, "1804502000")
  expect_equal(bago$mapping_type, "renumbered")
})

test_that("known splits return every successor", {
  expect_equal(map_psgc("153800000")$new_code, c("1908700000", "1908800000"))
  expect_equal(nrow(map_psgc("031420007")), 4)
  expect_equal(nrow(map_psgc("1380100176", from = "Q1_2023")), 6)
  expect_true(all(map_psgc("1380100176", from = "Q1_2023")$mapping_type == "split"))
})

test_that("codes are unique within every release", {
  for (rel in list_releases()) expect_false(anyDuplicated(get_psgc(rel)$psgc_code) > 0)
})
