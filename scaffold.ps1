param(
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

if ([string]::IsNullOrWhiteSpace($Directory)) {
    throw "Usage: .\scaffold.ps1 -Directory <path> [-Electron] [-Capacitor] [-Tailwind] [-Shadcn]"
}
if ($Shadcn -and -not $Tailwind) {
    throw "Shadcn requires -Tailwind."
}

Write-Host "Building $Directory with $Bundler and $Framework in $Language."
Write-Host "Electron: $Electron"
Write-Host "Capacitor: $Capacitor"
Write-Host "Tailwind: $Tailwind"
Write-Host "Shadcn: $Shadcn"

$projectPath = [IO.Path]::GetFullPath($Directory)
$projectName = Split-Path $projectPath -Leaf
$projectParent = Split-Path $projectPath -Parent
$scriptDirectory = $PSScriptRoot

New-Item -ItemType Directory -Path $projectParent -Force | Out-Null
Push-Location $projectParent
try {
    & npx --yes create-vite@latest $projectName --template react-ts --no-interactive --no-immediate
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
}

Push-Location $projectPath
try {
    & npm install --no-fund --no-audit
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $productionDependencies = @()
    $developmentDependencies = @("oxlint")

    if ($Tailwind) {
        $developmentDependencies += @("tailwindcss", "@tailwindcss/vite")
    }
    if ($Shadcn) {
        $productionDependencies += "@fontsource-variable/inter"
    }
    if ($Electron) {
        $developmentDependencies += @("electron", "concurrently", "wait-on")
    }
    if ($Capacitor) {
        $productionDependencies += "@capacitor/core"
        $developmentDependencies += "@capacitor/cli"
    }

    if ($productionDependencies.Count -gt 0) {
        & npm install @productionDependencies --no-fund --no-audit
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    & npm install -D @developmentDependencies --no-fund --no-audit
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if ($Tailwind) {
        $viteConfig = Get-Content vite.config.ts -Raw
        $viteConfig = $viteConfig -replace 'import react from', 'import tailwindcss from "@tailwindcss/vite"`r`nimport react from'
        $viteConfig = $viteConfig -replace 'plugins: \[react\(\)\]', 'plugins: [react(), tailwindcss()]'
        Set-Content vite.config.ts $viteConfig -NoNewline -Encoding utf8
        Add-Content src/index.css "`r`n@import \"tailwindcss\";"
    }

    if ($Shadcn) {
        $tsConfig = Get-Content tsconfig.app.json -Raw
        $tsConfig = $tsConfig -replace '"moduleResolution": "bundler",', '"moduleResolution": "bundler",`r`n    "paths": { "@/*": ["./src/*"] },'
        Set-Content tsconfig.app.json $tsConfig -NoNewline -Encoding utf8

        $viteConfig = Get-Content vite.config.ts -Raw
        $viteConfig = $viteConfig -replace 'import react from', 'import { fileURLToPath, URL } from "node:url"`r`nimport react from'
        $viteConfig = $viteConfig -replace 'plugins: \[', 'resolve: {`r`n    alias: {`r`n      "@": fileURLToPath(new URL("./src", import.meta.url)),`r`n    },`r`n  },`r`n  plugins: ['
        Set-Content vite.config.ts $viteConfig -NoNewline -Encoding utf8

        & npx --yes shadcn@latest init --preset b27GcrRo --template vite --yes
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        & npx --yes shadcn@latest add button card badge --yes
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Copy-Item "$scriptDirectory\shadcn-template\src\*" src -Recurse -Force
    }

    if ($Electron) {
        New-Item -ItemType Directory -Path electron -Force | Out-Null
        Copy-Item "$scriptDirectory\electronMain.cjs" electron\main.cjs -Force
        & npm pkg set main="electron/main.cjs"
        & npm pkg set 'scripts.electron:dev=concurrently -k "vite --host 127.0.0.1" "wait-on http://127.0.0.1:5173 && electron electron/main.cjs"'
    }

    if ($Capacitor) {
        $appIdName = $projectName -replace '[^a-zA-Z0-9_]', ''
        if ($appIdName -match '^[0-9]') { $appIdName = "app$appIdName" }
        $previousCi = $env:CI
        $env:CI = "1"
        try {
            & npx --yes cap init $projectName "com.example.$appIdName" --web-dir dist
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }
        finally {
            $env:CI = $previousCi
        }
    }
}
finally {
    Pop-Location
}
