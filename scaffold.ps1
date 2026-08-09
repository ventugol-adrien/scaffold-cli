param(
    [Parameter(Position = 0)]
    [ValidateSet("frontend")]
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
    [switch]$Shadcn
)

$ErrorActionPreference = "Stop"

switch ($Command) {
    "frontend" {
        & "$PSScriptRoot\scaffold-frontend.ps1" -Directory $Directory -Bundler $Bundler -Framework $Framework -Language $Language -Electron:$Electron -Capacitor:$Capacitor -Tailwind:$Tailwind -Shadcn:$Shadcn
        exit $LASTEXITCODE
    }
    default {
        throw "Usage: .\scaffold.ps1 frontend [options]"
    }
}
