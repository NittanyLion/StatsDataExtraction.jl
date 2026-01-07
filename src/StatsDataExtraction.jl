module StatsDataExtraction

using Pkg

Pkg.develop( path = expanduser( "~/.julia/dev/VerifyMacros.jl/" ) )

using DataFrames, CSV, StyledStrings, DataStructures, DocStringExtensions, Tables, PrecompileTools, StatFiles, VerifyMacros

# Include extension functions needed by file.jl
include( "extension.jl" )
include( "file.jl" )
include( "precompile.jl" )


# Export all symbols defined in current module (not imported)
for n ∈ names(@__MODULE__; all=true, imported=false)
    if isdefined(@__MODULE__, n) && !startswith(string(n), "#")
        @eval export $n
    end
end

end 
