param(
    [string]$CondaRoot
)

$ErrorActionPreference = 'Stop'

# Keep the release matrix in one obvious place.
$PythonVersions = @('3.12', '3.13', '3.14', '3.15')
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RecipeDir = Join-Path $ProjectDir 'conda-recipes\MaBoSS'

function Resolve-CondaRoot {
    param([string]$RequestedRoot)

    if ($RequestedRoot) {
        return (Resolve-Path -LiteralPath $RequestedRoot).Path
    }

    if ($env:CONDA_EXE) {
        $exePath = (Resolve-Path -LiteralPath $env:CONDA_EXE).Path
        return (Split-Path -Parent (Split-Path -Parent $exePath))
    }

    $condaCommand = Get-Command conda.exe, conda.bat, conda -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($condaCommand) {
        $candidate = (& $condaCommand.Source info --base 2>$null | Select-Object -Last 1).Trim()
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    throw 'Could not locate Conda. Pass -CondaRoot D:\path\to\miniforge3.'
}

$CondaRoot = Resolve-CondaRoot $CondaRoot
$CondaBuildExe = Join-Path $CondaRoot 'Scripts\conda-build.exe'

if (-not (Test-Path -LiteralPath $CondaBuildExe)) {
    throw "conda-build executable not found: $CondaBuildExe. Install conda-build in this Conda installation."
}
if (-not (Test-Path -LiteralPath $RecipeDir)) {
    throw "MaBoSS recipe directory not found: $RecipeDir"
}

Write-Host "Conda root: $CondaRoot"
Write-Host "Recipe:    $RecipeDir"
Write-Host "Python:    $($PythonVersions -join ', ')"

foreach ($Version in $PythonVersions) {
    Write-Host "=== Building cc3dext-maboss for Python $Version ===" -ForegroundColor Cyan

    & $CondaBuildExe $RecipeDir --python $Version -c conda-forge --no-anaconda-upload
    if ($LASTEXITCODE -ne 0) {
        throw "conda-build failed for Python $Version with exit code $LASTEXITCODE"
    }
}

Write-Host 'All cc3dext-maboss builds completed successfully.' -ForegroundColor Green
