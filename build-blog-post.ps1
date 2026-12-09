# Build a blog post (and its notebook, if it has one) in the post's own environment.
#
#   ./build-blog-post.ps1 posts/<post-folder>            # build
#   ./build-blog-post.ps1 posts/<post-folder> -Publish   # build, then publish the site

param(
    [Parameter(Mandatory)][string]$Folder,
    [switch]$Publish
)

$ErrorActionPreference = 'Stop'
$Folder = (Resolve-Path $Folder).Path   # fails if the folder doesn't exist
$Post = Join-Path $Folder 'index.qmd'
if (-not (Test-Path $Post)) { throw "No index.qmd in $Folder" }

$OldPython = $env:QUARTO_PYTHON
Push-Location $PSScriptRoot
try {
    # A pyproject.toml in the folder means the post has its own environment
    if (Test-Path (Join-Path $Folder 'pyproject.toml')) {
        $env:QUARTO_PYTHON = uv run --project $Folder python -c "import sys; print(sys.executable)"
        if ($LASTEXITCODE) { throw "Couldn't set up the environment in $Folder" }
    }

    # Rendering one post always runs its code, whatever the freeze setting
    quarto render $Post
    if ($LASTEXITCODE) { throw "Building $Post failed" }

    # Publishing renders the whole site (listings included) from _freeze/, without running code
    if ($Publish) {
        $env:QUARTO_PYTHON = $OldPython
        quarto publish gh-pages
        if ($LASTEXITCODE) { throw "Publishing failed" }
    }
} finally {
    $env:QUARTO_PYTHON = $OldPython
    Pop-Location
}
