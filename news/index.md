# Changelog

## asleep 0.5.0

- [`py_require_asleep()`](https://jhuwit.github.io/asleep/reference/py_require_asleep.md)
  now installs the `asleep` Python module (\>= 0.5.1) from PyPI instead
  of from GitHub commit `d53f551`. `asleep` 0.5.1 is the first release
  with the CSV 15 Hz filter fix (OxWearables/asleep#81), so `git` is no
  longer needed.
- [`asleep()`](https://jhuwit.github.io/asleep/reference/asleep.md) and
  [`sl_read()`](https://jhuwit.github.io/asleep/reference/sl_read.md)
  now stop with an error if the `asleep` Python module is older than
  0.5.1.
  [`py_require_asleep()`](https://jhuwit.github.io/asleep/reference/py_require_asleep.md)
  has no effect when you choose your own environment
  (e.g. [`reticulate::use_condaenv()`](https://rstudio.github.io/reticulate/reference/use_python.html)
  or `RETICULATE_PYTHON`), so such an environment could hold an older
  `asleep` that filters CSV and `data.frame` input differently from
  device files. If the module is not installed at all, the error now
  says so.
- [`sl_write_csv()`](https://jhuwit.github.io/asleep/reference/sl_rename_data.md)
  no longer spends about 4 seconds per chunk building a table of every
  possible 6-digit fraction of a second; it formats only the fractions
  in the data.
- [`asleep()`](https://jhuwit.github.io/asleep/reference/asleep.md)
  checks `time_shift` and `min_wear_hours` before starting Python.
- Tests no longer start Python on CRAN, and the slowest tests are
  smaller there.

## asleep 0.4.2

- [`py_require_asleep()`](https://jhuwit.github.io/asleep/reference/py_require_asleep.md)
  (run when the package loads) now installs the `asleep` Python module
  from GitHub at commit `d53f551`, which filters CSV input at 15 Hz like
  device files (OxWearables/asleep#81). Before, a data frame or CSV gave
  different sleep estimates than the same recording as a device file.
  The fix is not yet on PyPI; installing it needs `git`.
- [`py_require_asleep()`](https://jhuwit.github.io/asleep/reference/py_require_asleep.md)
  has a `python_version` argument, which defaults to the
  `ASLEEP_PYTHON_VERSION` environment variable, or 3.8. Python 3.8 to
  3.10 work; `asleep`’s dependencies do not install on 3.11 or later.
- `numpy` is now required to be below 2: on Python 3.9 and 3.10, `numpy`
  2 broke `asleep` with “numpy.dtype size changed”.
- On Windows with Python 3.9 or later, `torch` is pinned to 2.8.0 (and
  `torchvision` to 0.23.0), as newer `torch` releases failed to load
  there.
- `actipy` (\>= 3.8) and `stepcount` (\>= 3.20) are now required, so uv
  does not fall back to old releases: with `actipy` 1.1.0, calibration
  failed on Windows with a `PermissionError` on a temporary file.

## asleep 0.4.1

- [`sl_write_csv()`](https://jhuwit.github.io/asleep/reference/sl_rename_data.md)
  formats times about five times faster with much less memory, and
  writes the CSV in chunks (`chunk_size`, default 1e6 rows), so writing
  a data frame for
  [`asleep()`](https://jhuwit.github.io/asleep/reference/asleep.md) no
  longer needs a full character copy of every time. The file written is
  identical to before.

## asleep 0.4.0

CRAN release: 2026-10-22

- Now requires the `asleep` Python module version 0.5.0 or higher (from
  PyPI).
- [`asleep()`](https://jhuwit.github.io/asleep/reference/asleep.md) now
  passes `sample_rate` to `asleep`. If not specified, it uses
  `attr(file, "sample_rate")`; if neither is set, the sample rate is
  inferred.
- Times returned by
  [`asleep()`](https://jhuwit.github.io/asleep/reference/asleep.md) are
  the recorded clock times without a time zone; they are no longer
  shifted for non-UTC data or by the system time zone, and clock times
  in a daylight-saving gap are kept. For `data.frame` input,
  `attr(result, "tzone")` gives the time zone of `file$time`. `times`,
  `sleep_windows` and `sleep_windows_long` are now character clock times
  too; they were `POSIXct` that displayed in the system time zone.
- `dplyr` (\>= 1.2.0) is now in Imports;
  [`asleep()`](https://jhuwit.github.io/asleep/reference/asleep.md)
  always uses it. `lubridate` moved to Suggests.
- `sample_rate` no longer has to be an integer (e.g. GENEActiv 85.7 Hz).
- [`sl_write_csv()`](https://jhuwit.github.io/asleep/reference/sl_rename_data.md)
  writes time stamps to the microsecond; rounding to the millisecond
  made the sample interval of non-integer-rate data irregular.

## asleep 0.3.0

CRAN release: 2026-08-21

- Failing gracefully for asleep tests with internet and python out of
  memory.
- Added `py_require_asleep`.
- Removed pipe requirement.

## asleep 0.2.0

- Added `py_asleep` for python calling and execution inside environment.

## asleep 0.1.0

CRAN release: 2026-08-04

- Initial submission.
- Added all the functions and tests.
