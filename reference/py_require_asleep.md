# Command for `py_require` for `asleep`

Declares the Python requirements for `asleep`. The `asleep` module
version 0.5.1 or later is installed from PyPI; 0.5.1 is the first
release that filters CSV input with the same low-pass filter as device
files.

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
