# Rename data for `asleep`

Rename data for `asleep`

## Usage

``` r
sl_rename_data(data)

sl_write_csv(data, path = tempfile(fileext = ".csv"), chunk_size = 1e+06)
```

## Arguments

- data:

  a `data.frame` of raw accelerometry

- path:

  path to the CSV output file

- chunk_size:

  number of rows formatted and written at a time, which bounds the
  memory used for long recordings. The file is the same for any
  `chunk_size`.

## Value

A `data.frame` of renamed columns
