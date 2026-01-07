using PrecompileTools
using Tables
import StatFiles

@setup_workload begin
    # Define paths to the test files
    testdir = joinpath(@__DIR__, "testfiles")
    test_csv = joinpath(testdir, "test.csv")
    test_arrow = joinpath(testdir, "test.arrow")
    test_parquet = joinpath(testdir, "test.parquet")
    test_dta = joinpath(testdir, "test.dta")

    # Define the dictionary containing filenames and column mappings
    # We map abstract names (e.g. :markets) to actual column names in the file (e.g. :market)
    test_dict = Dict{Symbol, Any}(
        :csv_data => test_csv,
        :dta_data => test_dta,
        :arrow_data => test_arrow,
        :parquet_data => test_parquet,
        
        # Column mappings
        :markets => :market,
        :products => :product,
        :shares => :share,
        :others => [:foo, :bar]
    )
    
    # Define the pairs for readdf!
    # Format: :dataset_key => [:column_key1, :column_key2, ...]
    filename_column_pairs = [
        :csv_data => [:markets, :products, :shares],
        :dta_data => [:markets, :others]
    ]
    
    # Columns directly for lower-level functions
    direct_cols = [:market, :product, :share]

    @compile_workload begin
        # Test lower-level functions for all file types
        for fn in [test_csv, test_arrow, test_parquet, test_dta]
            try
                extensionval(fn)
                getextension(fn)
                columnheaders(fn)
                # Note: readdatafile might fail for arrow/parquet if packages not loaded
                readdatafile(fn, direct_cols)
                checkcolumns(fn, direct_cols)
                readdf(fn, direct_cols)
            catch
            end
        end

        # Test readdf! (the main high-level function)
        try
            # Make a copy because readdf! modifies the dictionary (replaces filename with DataFrame)
            d_run = copy(test_dict)
            readdf!(d_run, filename_column_pairs)
        catch
        end
        
        # Test desiredcolumns separately
        try
            desiredcolumns(test_dict, [:markets, :products])
        catch
        end
    end
end
