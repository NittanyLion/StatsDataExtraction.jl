# StatsDataExtraction.jl: Agent Guide

This document is a guide for AI agents coding with `StatsDataExtraction.jl`.

## Overview

`StatsDataExtraction.jl` is designed for **selective data extraction**. Instead of loading entire datasets into memory, it allows the user to specify exactly which columns they need from various file formats (`.csv`, `.dta`, `.arrow`, `.parquet`).

The core philosophy is **configuration-driven data loading**:
1.  Define a dictionary `D` containing file paths and column definitions.
2.  Define a list of pairs mapping file keys to column keys.
3.  Call `readdf!(D, pairs)` to replace file paths with loaded `DataFrames`.

## Core Abstractions

### The Configuration Dictionary `D`
The dictionary `D` acts as a central repository for both data sources and column definitions.
- **Keys**: Usually `Symbol`s.
- **Values**:
    - `String`: Represents a file path (e.g., `"data.csv"`).
    - `Symbol` or `Vector{Symbol}`: Represents column names to be extracted.
    - `DataFrame`: The result after processing (replaces the `String`).

### The Extraction Plan `pairs`
The `pairs` object dictates which columns should be pulled from which file.
- Structure: `Vector{Pair{Symbol, Vector{Symbol}}}` (or any iterable of pairs).
- Format: `:file_key => [:col_group_1, :col_group_2]`.
- Logic: "For the file at `D[:file_key]`, extract the union of columns defined in `D[:col_group_1]` and `D[:col_group_2]`."

## Primary API

### `readdf!(D, pairs)`
This is the main entry point.
- **Input**: A dictionary `D` and a list of `pairs`.
- **Action**: Iterates through `pairs`. For each file key, it reads the requested columns and **mutates** `D`, replacing the file path string with a `DataFrame`.
- **Idempotency**: It checks if `D[key]` is already a `DataFrame` and skips it if so.

### `readdf(fn::String, cols::Vector{Symbol})`
The low-level function used by `readdf!`.
- **Input**: A filename and a list of columns.
- **Action**: Validates existence of file and columns, then loads the data.
- **Returns**: A `DataFrame`.

### `checkcolumns(fn, cols)`
- **Input**: Filename and columns.
- **Action**: Throws an informative error (using `StyledStrings`) if the file doesn't exist or if any requested column is missing.

## Coding Patterns

### Pattern 1: The "One-Shot" Load (Recommended)
When the user wants to load multiple files or manage complex column requirements.

```julia
using StatsDataExtraction, DataFrames

# 1. Setup Dictionary
D = Dict(
    # Files
    :sales => "raw/sales_2024.csv",
    :products => "raw/products.arrow",
    
    # Column Definitions
    :keys => [:date, :store_id, :sku],
    :metrics => [:units_sold, :revenue],
    :meta => [:product_name, :category]
)

# 2. Define Extraction
# Note: we can reuse column definitions across files if names match
load_plan = [
    :sales => [:keys, :metrics],
    :products => [:keys, :meta] # assuming :sku is in :keys and exists in products file
]

# 3. Execute
readdf!(D, load_plan)

# 4. Use Data
df_sales = D[:sales]
df_products = D[:products]
```

### Pattern 2: Single File Extraction
When the user just needs a quick load of specific columns.

```julia
using StatsDataExtraction

# Direct load with validation
df = readdf("large_data.parquet", [:id, :value])
```

## Important Constraints & Behaviors

1.  **Exact Column Names**: Column symbols in `D` must match the file's column names *exactly* (case-sensitive).
2.  **File Extensions**: The package infers format from extensions (`.csv`, `.arrow`, `.parquet`, `.dta`).
3.  **Dependencies via Extension Modules**:
    - `.csv` works out of the box (via `CSV.jl`).
    - `.dta` is loaded automatically when `StatFiles.jl` is available (weakdep extension).
    - `.arrow` is loaded automatically when `Arrow.jl` is available (weakdep extension).
    - `.parquet` is loaded automatically when `Parquet2.jl` is available (weakdep extension).
    - To enable DTA support: `using StatFiles` or `import StatFiles` before using StatsDataExtraction.
    - To enable Arrow support: `using Arrow` or `import Arrow` before using StatsDataExtraction.
    - To enable Parquet support: `using Parquet2` or `import Parquet2` before using StatsDataExtraction.
4.  **Error Handling**: The library uses `StyledStrings` for error messages. If writing code that catches errors, be aware that `readdf` will throw assertions if columns are missing.

## When to use `StatsDataExtraction`
Suggest this library when the user:
- Is working with files that are too large to load entirely into RAM.
- Has a complex schema where sets of columns (e.g., "identifiers", "controls") are used across multiple files.
- Needs to ensure fail-fast validation of column existence before starting a long processing job.
