param(
    [string]$Directory,
    [switch]$Pandas,
    [switch]$Pytorch,
    [switch]$Httpx,
    [switch]$LlamaCppPython,
    [switch]$Argparse,
    [switch]$Uvicorn,
    [switch]$Fastapi,
    [switch]$Playwright
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Directory)) {
    throw "Usage: .\scaffold.ps1 python -Directory <path> [-Pandas] [-Pytorch] [-Httpx] [-LlamaCppPython] [-Argparse] [-Uvicorn] [-Fastapi] [-Playwright]"
}

Write-Host "Building Python project in $Directory."
Write-Host "Pandas: $Pandas"
Write-Host "PyTorch: $Pytorch"
Write-Host "HTTPX: $Httpx"
Write-Host "llama-cpp-python: $LlamaCppPython"
Write-Host "Argparse: $Argparse"
Write-Host "Uvicorn: $Uvicorn"
Write-Host "FastAPI: $Fastapi"
Write-Host "Playwright: $Playwright"

$projectPath = [IO.Path]::GetFullPath($Directory)
$projectName = Split-Path $projectPath -Leaf
$projectParent = Split-Path $projectPath -Parent
$scriptDirectory = $PSScriptRoot

New-Item -ItemType Directory -Path $projectParent -Force | Out-Null
Push-Location $projectParent
try {
    & uv.exe init --no-readme --no-workspace $projectName
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
}

Push-Location $projectPath
try {
    & uv.exe add pydantic python-dotenv
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $optionalDependencies = @()
    if ($Pandas) { $optionalDependencies += "pandas" }
    if ($Pytorch) { $optionalDependencies += "torch" }
    if ($Httpx) { $optionalDependencies += "httpx" }
    if ($LlamaCppPython) { $optionalDependencies += "llama-cpp-python" }
    if ($Uvicorn -or $Fastapi) { $optionalDependencies += "uvicorn[standard]" }
    if ($Fastapi) { $optionalDependencies += "fastapi" }
    if ($Playwright) { $optionalDependencies += "playwright" }

    if ($optionalDependencies.Count -gt 0) {
        & uv.exe add @optionalDependencies
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }

    $generatorArguments = @($projectPath)
    if ($Pandas) { $generatorArguments += "--pandas" }
    if ($Httpx) { $generatorArguments += "--httpx" }
    if ($LlamaCppPython) { $generatorArguments += "--llama-cpp-python" }
    if ($Argparse) { $generatorArguments += "--argparse" }
    if ($Uvicorn) { $generatorArguments += "--uvicorn" }
    if ($Fastapi) { $generatorArguments += "--fastapi" }
    if ($Playwright) { $generatorArguments += "--playwright" }

    & uv.exe run python "$scriptDirectory\python-template\generate.py" @generatorArguments
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if ($Playwright) {
        & uv.exe run playwright install chromium
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
}
finally {
    Pop-Location
}
