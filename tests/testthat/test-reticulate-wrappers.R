testthat::test_that("reticulate base helpers import asleep with expected conversion", {
  calls = list()
  testthat::local_mocked_bindings(
    import = function(module, convert = TRUE) {
      calls[[length(calls) + 1]] <<- list(module = module, convert = convert)
      list(get_sleep = list())
    },
    .package = "reticulate"
  )

  asleep:::asleep_base()
  asleep:::asleep_base_noconvert()

  testthat::expect_equal(calls[[1]], list(module = "asleep", convert = TRUE))
  testthat::expect_equal(calls[[2]], list(module = "asleep", convert = FALSE))
})

testthat::test_that("get_sslnet delegates to the asleep sslmodel", {
  testthat::local_mocked_bindings(
    asleep_base_noconvert = function() {
      list(sslmodel = list(get_sslnet = function() "ssl-net"))
    },
    .package = "asleep"
  )

  testthat::expect_equal(get_sslnet(), "ssl-net")
  testthat::expect_equal(sl_get_sslnet(), "ssl-net")
})

testthat::test_that(".onLoad declares Python requirements through reticulate", {
  calls = new.env(parent = emptyenv())
  testthat::local_mocked_bindings(
    py_require = function(packages, python_version, ...) {
      calls$packages = packages
      calls$python_version = python_version
      TRUE
    },
    .package = "reticulate"
  )

  withr::local_envvar(ASLEEP_PYTHON_VERSION = NA)
  out = asleep:::.onLoad("lib", "asleep")

  testthat::expect_true(out)
  testthat::expect_equal(
    calls$packages[1:7],
    c(
      "asleep @ git+https://github.com/OxWearables/asleep@d53f5510608ca41a0fdee09b828f39508e8f68f8",
      "argparse", "numpy<2", "pandas", "importlib",
      "actipy>=3.8", "stepcount>=3.20"
    )
  )
  testthat::expect_equal(calls$python_version, "3.8")
})

testthat::test_that("py_require_asleep takes the Python version from the environment", {
  calls = new.env(parent = emptyenv())
  testthat::local_mocked_bindings(
    py_require = function(packages, python_version, ...) {
      calls$python_version = python_version
      TRUE
    },
    .package = "reticulate"
  )

  withr::local_envvar(ASLEEP_PYTHON_VERSION = "3.9")
  py_require_asleep()
  testthat::expect_equal(calls$python_version, "3.9")

  withr::local_envvar(ASLEEP_PYTHON_VERSION = "")
  py_require_asleep()
  testthat::expect_equal(calls$python_version, "3.8")

  py_require_asleep(python_version = "3.10")
  testthat::expect_equal(calls$python_version, "3.10")
})

testthat::test_that("torch is pinned only on Windows with Python 3.9 or later", {
  pinned = c("torch==2.8.0", "torchvision==0.23.0")
  has_pin = function(...) all(pinned %in% asleep:::asleep_python_packages(...))
  testthat::expect_false(has_pin("3.8", os_type = "windows"))
  testthat::expect_true(has_pin("3.9", os_type = "windows"))
  testthat::expect_true(has_pin("3.10", os_type = "windows"))
  testthat::expect_false(has_pin("3.10", os_type = "unix"))
  testthat::expect_false(has_pin(">=3.9", os_type = "windows"))
})

testthat::test_that("module version helpers report installed packages", {
  testthat::local_mocked_bindings(
    py_module_available = function(module) module == "asleep",
    py_list_packages = function() {
      data.frame(package = c("asleep", "numpy"), version = c("0.4.16", "2.0.0"))
    },
    .package = "reticulate"
  )

  testthat::expect_true(have_asleep())
  testthat::expect_equal(asleep_version(), "0.4.16")
  testthat::expect_equal(asleep:::module_version("asleep"), "0.4.16")
  testthat::expect_error(asleep:::module_version("missing"), "missing is not installed")
})

testthat::test_that("read_summary_json returns JSON metrics as a data frame", {
  fake_file = new.env(parent = emptyenv())
  fake_file$close = function() {
    fake_file$closed = TRUE
  }

  testthat::local_mocked_bindings(
    import_builtins = function() {
      list(open = function(path, mode) {
        fake_file$path = path
        fake_file$mode = mode
        fake_file
      })
    },
    import = function(module, convert = TRUE) {
      testthat::expect_equal(module, "json")
      list(load = function(file) list(total_sleep = 8, efficiency = 0.9))
    },
    .package = "reticulate"
  )

  out = asleep:::read_summary_json("summary.json")

  testthat::expect_s3_class(out, "data.frame")
  testthat::expect_named(out, c("metric", "value"))
  testthat::expect_equal(out$metric, c("total_sleep", "efficiency"))
  testthat::expect_equal(out$value, c(8, 0.9))
  testthat::expect_equal(fake_file$path, "summary.json")
  testthat::expect_equal(fake_file$mode, "r")
  testthat::expect_true(fake_file$closed)
})

testthat::test_that("py_asleep runs in a child process with supplied Python setup", {
  calls = new.env(parent = emptyenv())
  testthat::local_mocked_bindings(
    asleep = function(...) list(...),
    .package = "asleep"
  )
  testthat::local_mocked_bindings(
    r = function(show, func, args) {
      calls$show = show
      do.call(func, args)
    },
    .package = "callr"
  )

  result = py_asleep(
    file = "input.csv",
    pyenv_function = function(args) c(args, list(verbose = FALSE)),
    show = TRUE
  )

  testthat::expect_true(calls$show)
  testthat::expect_equal(result$file, "input.csv")
  testthat::expect_false(result$verbose)
})
