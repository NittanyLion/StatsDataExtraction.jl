module StatFilesExt

using StatsDataExtraction
using StatFiles
using DataFrames
using Tables

# Override methods for Stata (.dta) files
function StatsDataExtraction.columnheaders(fn, ::Val{:dta})
    return Tables.columnnames(StatFiles.load(fn))
end

function StatsDataExtraction.readdatafile(fn, cols, ::Val{:dta})
    df = DataFrame(StatFiles.load(fn))[:, cols]
    return df
end

end