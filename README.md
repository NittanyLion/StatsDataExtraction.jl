# StatsDataExtraction

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://NittanyLion.github.io/StatsDataExtraction.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://NittanyLion.github.io/StatsDataExtraction.jl/dev/)
[![Build Status](https://github.com/NittanyLion/StatsDataExtraction.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/NittanyLion/StatsDataExtraction.jl/actions/workflows/CI.yml?query=branch%3Amain)

**StatsDataExtraction.jl** is a Julia package designed to facilitate the selective extraction of data columns from various file formats. It is particularly useful when working with large datasets where you only need a subset of columns, allowing you to define your data requirements in a configuration dictionary and load everything in one go.

## Features

- **Selective Column Loading**: Read only the columns you need from large files.
- **Multiple Formats**: Supports `.csv`, `.arrow`, `.parquet`, and `.dta` (Stata).
- **Configuration-Driven**: Define filenames and column groups in a dictionary, and let the package handle the loading.
- **Type Safety**: Validates file existence and column availability before loading.

## Installation

This package is in development. You can install it using the Julia Package Manager.

```julia
using Pkg
Pkg.add("StatsDataExtraction")
```

## Usage

### The `readdf!` Workflow

The primary workflow involves using a dictionary to store both your file paths and the column groups you wish to extract. The `readdf!` function then processes this dictionary, replacing file paths with loaded `DataFrame`s.

```julia
using StatsDataExtraction
using DataFrames

# 1. Define your configuration dictionary
# Keys can be arbitrary symbols.
# Values can be:
# - Strings: File paths to data files.
# - Symbols or Vectors of Symbols: Column names to extract.
D = Dict(
    # Data files
    :sales_data => "data/sales_2023.csv",
    :inventory_data => "data/inventory.dta",
    
    # Column groups
    :id_cols => [:store_id, :product_id],
    :metric_cols => :revenue,
    :stock_cols => [:quantity, :warehouse_loc]
)

# 2. Define the extraction plan
# Map the file key to the list of column group keys you want from that file.
pairs = [
    :sales_data => [:id_cols, :metric_cols],      # From sales.csv, read store_id, product_id, revenue
    :inventory_data => [:id_cols, :stock_cols]    # From inventory.dta, read store_id, product_id, quantity, warehouse_loc
]

# 3. Execute extraction
# This modifies D in-place. D[:sales_data] and D[:inventory_data] become DataFrames.
readdf!(D, pairs)

# Access your data
first(D[:sales_data], 5)
```

### Low-Level API

You can also use lower-level functions for direct file access:

- **`columnheaders(fn)`**: Get the list of columns in a file.
- **`readdatafile(fn, cols)`**: Read specific columns from a file into a DataFrame.
- **`checkcolumns(fn, cols)`**: Verify that specific columns exist in a file.
- **`readdf(fn, cols)`**: Wrapper around `readdatafile` that checks for column existence first.

```julia
fn = "data.csv"

# Check what columns are inside
println(columnheaders(fn))

# Read specific columns
df = readdf(fn, [:col1, :col2])
```

## Supported File Formats

- **CSV** (`.csv`): via `CSV.jl`
- **Arrow** (`.arrow`): via `Arrow.jl` (requires `using Arrow`)
- **Parquet** (`.parquet`): via `Parquet2.jl` (requires `using Parquet2`)
- **Stata** (`.dta`): via `StatFiles.jl`
