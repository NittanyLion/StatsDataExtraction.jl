module StatsDataExtractionArrowExt

using StatsDataExtraction
using Arrow
using Tables
using DataFrames

StatsDataExtraction.columnheaders( fn, ::Val{:arrow} ) = Tables.columnnames( Arrow.Table( fn ) )

function StatsDataExtraction.readdatafile( fn, cols, ::Val{:arrow} )
    t = Arrow.Table( fn )
    DataFrame( [c => Tables.getcolumn(t, c) for c ∈ cols] )
end

end
