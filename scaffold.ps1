param(
    [Parameter(Position = 0)]
    [ValidateSet("frontend", "python")]
    [string]$Command,
    [string]$Directory,
    [ValidateSet("vite")]
    [string]$Bundler = "vite",
    [ValidateSet("react")]
    [string]$Framework = "react",
    [ValidateSet("typescript")]
    [string]$Language = "typescript",
    [switch]$Electron,
    [switch]$Capacitor,
    [switch]$Tailwind,
    [switch]$Shadcn,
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

switch ($Command) {
    "frontend" {
        & "$PSScriptRoot\scaffold-frontend.ps1" -Directory $Directory -Bundler $Bundler -Framework $Framework -Language $Language -Electron:$Electron -Capacitor:$Capacitor -Tailwind:$Tailwind -Shadcn:$Shadcn
        exit $LASTEXITCODE
    }
    "python" {
        & "$PSScriptRoot\scaffold-python.ps1" -Directory $Directory -Pandas:$Pandas -Pytorch:$Pytorch -Httpx:$Httpx -LlamaCppPython:$LlamaCppPython -Argparse:$Argparse -Uvicorn:$Uvicorn -Fastapi:$Fastapi -Playwright:$Playwright
        exit $LASTEXITCODE
    }
    default {
        throw "Usage: .\scaffold.ps1 {frontend|python} [options]"
    }
}
