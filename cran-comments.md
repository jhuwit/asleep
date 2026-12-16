## R CMD check results

0 errors | 0 warnings | 1 note

* checking for future file timestamps ... NOTE
  unable to verify current time

  This note is due to the time server being unreachable during the local check.

## Changes in this version

This version follows 0.4.0 on CRAN (0.4.1 and 0.4.2 were not submitted).

* The 'asleep' Python module (>= 0.5.1) is now installed from PyPI; it fixes
  the low-pass filter used for CSV input, so a data frame gives the same
  sleep estimates as the same recording read from a device file.
  `asleep()` and `sl_read()` now stop with an informative error if an older
  version of the module is found.
* `py_require_asleep()` gains a `python_version` argument, and pins `numpy`
  (< 2) and other Python dependencies so that they install on Windows, macOS
  and Linux.
* `sl_write_csv()` formats time stamps about five times faster and with much
  less memory, and writes the CSV in chunks (new `chunk_size` argument,
  default 1e6 rows). The file written is identical to the previous version.

## Reverse dependencies

We checked 1 reverse dependency (actisomni) with R CMD check --as-cran
against this version.

 * We saw 0 new problems
 * We failed to check 0 packages
