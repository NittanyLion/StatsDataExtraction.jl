"""
    columnheaders( fn, val )
    columnheaders( fn )

Reads the file `fn` and returns the name of the columns in `fn`.  Will error
unceremoniously if `fn` does not exist.  If invoked without a second argument
then the filetype will be inferred from its filename extension. If a second
argument is provided then it should be one of `Val(:csv)`, `Val(:parquet)`,
`Val(:arrow)`, or `Val{:dta}`.
"""
columnheaders( fn, ::Val{:csv} ) = propertynames( CSV.File( fn; limit=1 ) )
columnheaders( fn, ::Val{S} ) where S = error("File type $S not supported or extension not loaded. (For parquet `using Parquet2`; for arrow `using Arrow`)")
columnheaders( fn, ::Val{:dta} ) = Tables.columnnames( StatFiles.load( fn ) )
columnheaders( fn ) = columnheaders( fn, extensionval( fn ) )

"""
    readdatafile( fn, cols, val )
    readdatafile( fn, cols )

Reads the data in columns `cols` from the file `fn`. If invoked without a third argument
then the filetype will be inferred from its filename extension. If a third
argument is provided then it should be one of `Val(:csv)`, `Val(:parquet)`,
`Val(:arrow)`, or `Val{:dta}`.   
"""
readdatafile( fn, cols, ::Val{:csv} ) = CSV.read( fn, DataFrame; select = cols, stringtype = String )


readdatafile( fn, cols, ::Val{S} ) where S = error("File type $S not supported or extension not loaded. (For parquet `using Parquet2`; for arrow `using Arrow`)")
readdatafile( fn, cols, ::Val{:dta} ) = DataFrame( StatFiles.load( fn ) )[:, cols]
readdatafile( fn, cols ) = readdatafile( fn, cols, extensionval( fn ) )

"""
    checkcolumns( fn, cols )

Throws an error if any of the columns in `cols` is missing from the file `fn`.  
Otherwise, it returns `nothing`.
"""
function checkcolumns( fn, cols )
    @assert isfile( fn ) styled"""{red:$fn} does not exist"""
    head = columnheaders( fn )
    for v ∈ cols
        @assert v ∈ head styled"""you requested column {red:$v}, but the only column names available in {green:$fn} are {green:$(join(head,", ")...)}"""
    end
    return nothing
end

"""
    $(TYPEDSIGNATURES)

Reads the columns `cols` from `fn` into a `Dataframe` and returns that `Dataframe`.
"""
function readdf( fn :: AbstractString, cols :: AbstractVector{ Symbol } )
    checkcolumns( fn, cols )
    df = readdatafile( fn, cols )
    return df
end



"""
    desiredcolumns( D, v )

Reads each key `v` in `V` from the dictionary `D` and returns a sorted vector of unique entries created from the contents of the union of the `D[v]` values.  
"""
function desiredcolumns( D, V )
    cols = Vector{Vector{Symbol}}(undef, length(V) )
    for (j,v) ∈ enumerate( V ) 
        if !haskey( D, v )
            cols[j] = Symbol[]
        else
            @verifytype D[v] Union{ Symbol, AbstractVector{Symbol} }
            cols[j] = D[v] isa Symbol ? [ D[v] ] : D[v]
        end
    end
    return sort( unique( vcat( cols... ) ) )
end

"""
    readdf!(D::AbstractDict, filename_column_pairs)

Read data from files into `DataFrame`s and store them in the dictionary `D`, replacing the original filename strings.

This function iterates over `filename_column_pairs`, where each pair consists of a key `k` (pointing to a filename in `D`) and a list of keys `v` (pointing to column identifiers in `D`). For each pair, it:
1. Checks if `D[k]` is a filename (String). If it is already a DataFrame, it skips it.
2. Identifies the required columns by looking up the keys in `v` within `D` using [`desiredcolumns`](@ref).
3. Reads the specified columns from the file at `D[k]` into a `DataFrame`.
4. Replaces the filename in `D[k]` with the resulting `DataFrame`.

# Arguments
- `D::AbstractDict`: A dictionary containing filenames (values are strings) and column mappings (values are Symbols or Vectors of Symbols).
- `filename_column_pairs`: An iterable of pairs (e.g., `Vector{Pair{Symbol, Vector{Symbol}}}`). Each pair `k => v` specifies:
    - `k`: The key in `D` where the filename is stored.
    - `v`: A vector of keys in `D`. The values at these keys specify which columns to read.

# Example
```julia
D = Dict(
    :my_data => "path/to/data.csv",
    :market_cols => [:market_id, :region],
    :product_cols => :product_name
)

# Read 'market_id', 'region', and 'product_name' columns from 'path/to/data.csv'
# and store the resulting DataFrame in D[:my_data].
readdf!(D, [:my_data => [:market_cols, :product_cols]])
```
"""
function readdf!( D :: AbstractDict, filename_column_pairs )
    for (k,v) ∈ filename_column_pairs
        haskey( D, k ) || continue
        @verifytype D[k] Union{ AbstractString, AbstractDataFrame }
        D[k] isa AbstractDataFrame && continue
        D[k] = readdf( D[k], desiredcolumns( D, v ) )
    end
    return nothing
end
