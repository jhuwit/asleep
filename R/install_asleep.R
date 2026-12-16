#' Check the `asleep` Python Module
#'
#'
#' @return A logical value indicating whether the `asleep` Python module is available.
#' @export
#' @rdname asleep_setup
#' @examples
#' \donttest{
#'   if (have_asleep()) {
#'      asleep_version()
#'   }
#' }
have_asleep = function() {
  reticulate::py_module_available("asleep")
}

#' @export
#' @rdname asleep_setup
asleep_check = function(...) {
  step_version = try({
    asleep_version(...)
  }, silent = TRUE)
  have_asleep() && !inherits(step_version, "try-error") &&
    length(step_version) > 0
}


module_version = function(module = "numpy", ...) {
  assertthat::is.scalar(module)
  if (!reticulate::py_module_available(module)) {
    stop(paste0(module, " is not installed!"))
  }
  df = reticulate::py_list_packages(...)
  if (module %in% df$package) {
    res = df$version[df$package == module]
  } else {
    ver = reticulate::import("importlib")
    res = ver$metadata$version(module)
  }
  res
}


#' @export
#' @param ... additional arguments to pass to [reticulate::py_list_packages]
#' @rdname asleep_setup
asleep_version = function(...) {
  module_version("asleep", ...)
}

# asleep 0.5.1 is the first release that filters CSV/pickle input at 15 Hz
# like device files (OxWearables/asleep#81).  py_require_asleep() asks for it,
# but reticulate ignores py_require() when a user picks their own environment
# (use_condaenv(), use_virtualenv(), RETICULATE_PYTHON), which can hold an
# older asleep, so check the version that is actually loaded.
asleep_min_version = "0.5.1"

installed_asleep_version = function() {
  metadata = reticulate::import("importlib.metadata")
  tryCatch(
    metadata$version("asleep"),
    error = function(e) {
      stop(
        "The asleep Python module is not installed in the Python ",
        "environment reticulate uses (", reticulate::py_exe(), ").  ",
        "Install it with reticulate::py_install(\"asleep>=",
        asleep_min_version, "\", pip = TRUE), or let reticulate manage ",
        "the environment with py_require_asleep().",
        call. = FALSE
      )
    }
  )
}

check_asleep_version = function(min_version = asleep_min_version) {
  installed = installed_asleep_version()
  # drop suffixes such as ".dev0" or "rc1" that numeric_version() rejects
  numeric = sub("^([0-9]+(\\.[0-9]+)*).*$", "\\1", installed)
  version = numeric_version(numeric, strict = FALSE)
  if (is.na(version) || version < min_version) {
    stop(
      "The asleep Python module is version ", installed, ", but version ",
      min_version, " or later is needed (earlier versions filter CSV and ",
      "data.frame input differently from device files).  Upgrade it in the ",
      "Python environment reticulate uses (", reticulate::py_exe(), "), ",
      "e.g. reticulate::py_install(\"asleep>=", min_version, "\", ",
      "pip = TRUE), or let reticulate manage the environment with ",
      "py_require_asleep().",
      call. = FALSE
    )
  }
  invisible(installed)
}
