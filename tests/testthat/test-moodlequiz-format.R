test_that("Moodlequiz format", {
  expect_message(rmarkdown::render("documents/quiz.Rmd", output_file = quiz_xml <- tempfile()), "Output created")
})

test_that("LaTeX math in answers is preserved as MathJax (#38)", {
  skip_if_not(rmarkdown::pandoc_available(), "Pandoc is not available")

  rmd_file <- tempfile(fileext = ".Rmd")
  out_xml <- tempfile(fileext = ".xml")
  on.exit(unlink(c(rmd_file, out_xml, xfun::with_ext(out_xml, "html"))), add = TRUE)

  writeLines(
    c(
      "---",
      "output: moodlequiz::moodlequiz",
      "---",
      "",
      "## Math question {type=multichoice}",
      "",
      "What is $\\mu$?",
      "",
      "::: {.answer fraction=\"100\"}",
      "$\\mu$ and \\(\\alpha^2\\) and $\\frac{1}{2}$",
      ":::",
      "",
      "::: {.answer fraction=\"0\"}",
      "$$\\sum_{i=1}^n x_i$$",
      ":::"
    ),
    rmd_file
  )

  rmarkdown::render(rmd_file, output_file = out_xml, quiet = TRUE)
  xml_text <- paste(readLines(out_xml, warn = FALSE), collapse = "\n")

  answers_part <- sub(".*</questiontext>", "", xml_text)
  expect_true(grepl("\\(\\mu\\)", answers_part, fixed = TRUE))
  expect_true(grepl("\\(\\alpha^2\\)", answers_part, fixed = TRUE))
  expect_true(grepl("\\(\\frac{1}{2}\\)", answers_part, fixed = TRUE))
  expect_true(grepl("\\[\\sum_{i=1}^n x_i\\]", answers_part, fixed = TRUE))
  expect_false(grepl("<em>", answers_part, fixed = TRUE))
  expect_false(grepl("$\\frac{1}{2}$", answers_part, fixed = TRUE))
})
