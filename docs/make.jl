using StatsDataExtraction
using Documenter

DocMeta.setdocmeta!(StatsDataExtraction, :DocTestSetup, :(using StatsDataExtraction); recursive=true)

makedocs(;
    modules=[StatsDataExtraction],
    authors="Joris Pinkse <pinkse@gmail.com> and contributors",
    sitename="StatsDataExtraction.jl",
    format=Documenter.HTML(;
        canonical="https://NittanyLion.github.io/StatsDataExtraction.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/NittanyLion/StatsDataExtraction.jl",
    devbranch="main",
)
