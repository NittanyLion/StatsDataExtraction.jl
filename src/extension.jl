"""
    getextension(fn::AbstractString)

Extract the file extension from the filename `fn`.

# Arguments
- `fn::AbstractString`: The filename.

# Returns
- `String`: The file extension including the period (e.g., ".csv").
"""
function getextension( fn :: AbstractString )
    s = splitext( fn )
    @assert length( s ) ≥ 2 #styled"Filename {red:$fn} lacks an extension"
    return s[2]
end


"""
    extensionval(fn)

Get the file extension as a `Val` type for dispatch, validating supported formats.

Supported extensions are `.csv`, `.arrow`, `.parquet`, and `.dta`.

# Arguments
- `fn`: The filename.

# Returns
- `Val`: A type-stable value corresponding to the extension (e.g., `Val(:csv)`).

# Throws
- `AssertionError`: If the extension is not in the supported list.
"""
function extensionval( fn ) 
    ext = lowercase( getextension( fn ) )
    @verifyin ext  [".csv", ".arrow", ".parquet", ".dta" ] 
    return Val( Symbol( ext[2:end] ) )
end
