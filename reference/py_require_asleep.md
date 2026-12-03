# Command for `py_require` for `asleep`

Declares the Python requirements for `asleep`. The `asleep` module is
installed from GitHub at commit `d53f551`, which fixes the low-pass
filter used for CSV input (the fix is not yet in a PyPI release); this
needs `git`.

## Usage

``` r
py_require_asleep(
  python_version = Sys.getenv("ASLEEP_PYTHON_VERSION", "3.8"),
  ...
)
```

## Arguments

- python_version:

  the Python version to use. Defaults to the `ASLEEP_PYTHON_VERSION`
  environment variable, or `"3.8"` if it is not set. `asleep` works on
  Python 3.8 to 3.10; its dependencies do not install on Python 3.11 or
  later. `numpy` is kept below 2, as the compiled dependencies `asleep`
  gets on Python 3.9 and 3.10 do not work with `numpy` 2. On Windows
  with Python 3.9 or later, `torch` is pinned to 2.8.0, as newer
  releases can fail to load.

- ...:

  further arguments to pass to
  [`reticulate::py_require()`](https://rstudio.github.io/reticulate/reference/py_require.html)

## Value

A logical value indicating whether the package is available.
