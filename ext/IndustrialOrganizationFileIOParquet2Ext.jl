module IndustrialOrganizationFileIOParquet2Ext

using IndustrialOrganizationFileIO
using Parquet2
using Tables
using DataFrames

IndustrialOrganizationFileIO.columnheaders( fn, ::Val{:parquet} ) = Tables.columnnames( Parquet2.Dataset( fn ) )

function IndustrialOrganizationFileIO.readdatafile( fn, cols, ::Val{:parquet} )
    ds = Parquet2.Dataset( fn )
    tc = Tables.columns( ds )
    DataFrame( [c => Tables.getcolumn(tc, c) for c in cols] )
end

end
