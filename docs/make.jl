using ForwardErrorCorrection
using Documenter

DocMeta.setdocmeta!(ForwardErrorCorrection, :DocTestSetup, :(using ForwardErrorCorrection); recursive=true)

makedocs(;
    modules=[ForwardErrorCorrection],
    authors="Sammybro11",
    sitename="ForwardErrorCorrection.jl",
    format=Documenter.HTML(;
        canonical="https://Sammybro11.github.io/ForwardErrorCorrection.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/Sammybro11/ForwardErrorCorrection.jl",
    devbranch="main",
)
