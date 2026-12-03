# The CSV/pickle low-pass filter fix (OxWearables/asleep#81) is merged but
# not yet released on PyPI (0.5.0 does not have it), so install asleep from
# the commit that fixed it.  Go back to "asleep>=<next release>" once it is
# on PyPI.
asleep_sha = "d53f5510608ca41a0fdee09b828f39508e8f68f8"
asleep_requirement = function(sha = asleep_sha) {
  paste0("asleep @ git+https://github.com/OxWearables/asleep@", sha)
}

asleep_python_packages = function(python_version = "3.8",
                                  os_type = .Platform$OS.type) {
  packages = c(
    asleep_requirement(),
    "argparse", "numpy<2", "pandas", "importlib",
    # asleep does not bound these; without the floors uv can fall back to old
    # releases (e.g. actipy 1.1.0, whose calibration fails on Windows with a
    # PermissionError on its temporary file, and stepcount 1.3.0, which needs
    # hmmlearn 0.2.7, which does not build on Python 3.11)
    "actipy>=3.8", "stepcount>=3.20"
  )
  # On Windows, newer torch releases can fail to load c10.dll (seen on the
  # GitHub Actions windows-latest image), so pin the pair actinet uses.  Python
  # 3.8 gets torch 2.4.1 at most, which works, and has no torch 2.8.0 wheel.
  version = suppressWarnings(
    numeric_version(python_version, strict = FALSE)
  )
  if (identical(os_type, "windows") && !is.na(version) &&
      version >= "3.9") {
    packages = c(packages, "torch==2.8.0", "torchvision==0.23.0")
  }
  packages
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
#' `asleep` gets on Python 3.9 and 3.10 do not work with `numpy` 2.  On
#' Windows with Python 3.9 or later, `torch` is pinned to 2.8.0, as newer
#' releases can fail to load.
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
    asleep_python_packages(python_version),
    python_version = python_version,
    ...)
}
