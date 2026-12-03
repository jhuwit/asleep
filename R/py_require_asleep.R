# The CSV/pickle low-pass filter fix (OxWearables/asleep#81) is merged but
# not yet released on PyPI (0.5.0 does not have it), so install asleep from
# the commit that fixed it.  Go back to "asleep>=<next release>" once it is
# on PyPI.
asleep_sha = "d53f5510608ca41a0fdee09b828f39508e8f68f8"
asleep_requirement = function(sha = asleep_sha) {
  paste0("asleep @ git+https://github.com/OxWearables/asleep@", sha)
}

#' Command for `py_require` for `asleep`
#'
#' Declares the Python requirements for `asleep`.  The `asleep` module is
#' installed from GitHub at commit `d53f551`, which fixes the low-pass filter
#' used for CSV input (the fix is not yet in a PyPI release); this needs `git`.
#'
#' @param python_version the Python version to use.  Defaults to the
#' `ASLEEP_PYTHON_VERSION` environment variable, or `"3.8"` if it is not set.
#' `asleep` works on Python 3.8 to 3.10; its dependencies do not install on
#' Python 3.11 or later.  `numpy` is kept below 2, as the compiled dependencies
#' `asleep` gets on Python 3.9 and 3.10 do not work with `numpy` 2.
#' @param ... further arguments to pass to [reticulate::py_require()]
#'
#' @returns A logical value indicating whether the package is available.
#' @export
py_require_asleep = function(
    python_version = Sys.getenv("ASLEEP_PYTHON_VERSION", "3.8"),
    ...) {
  if (!nzchar(python_version)) {
    python_version = "3.8"
  }
  reticulate::py_require(
    c(
      asleep_requirement(),
      "argparse", "numpy<2", "pandas", "importlib"
    ),
    python_version = python_version,
    ...)
}
