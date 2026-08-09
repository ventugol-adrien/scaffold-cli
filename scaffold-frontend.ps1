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
    throw "Usage: .\scaffold.ps1 frontend -Directory <path> [-Electron] [-Capacitor] [-Tailwind] [-Shadcn]"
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
    & npm.cmd exec --yes -- create-vite@latest $projectName --template react-ts --no-interactive --no-immediate
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
}

Push-Location $projectPath
try {
    & npm.cmd install --no-fund --no-audit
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
        & npm.cmd install @productionDependencies --no-fund --no-audit
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    & npm.cmd install -D @developmentDependencies --no-fund --no-audit
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if ($Tailwind) {
        $viteConfig = Get-Content vite.config.ts -Raw
        $viteConfig = $viteConfig -replace 'import react from', "import tailwindcss from `"@tailwindcss/vite`"`r`nimport react from"
        $viteConfig = $viteConfig -replace 'plugins: \[react\(\)\]', 'plugins: [react(), tailwindcss()]'
        Set-Content vite.config.ts $viteConfig -NoNewline -Encoding utf8
        Add-Content src/index.css "`r`n@import `"tailwindcss`";"
    }

    if ($Shadcn) {
        $tsConfig = Get-Content tsconfig.app.json -Raw
        $tsConfig = $tsConfig -replace '"moduleResolution": "bundler",', "`"moduleResolution`": `"bundler`",`r`n    `"paths`": { `"@/*`": [`"./src/*`"] },"
        Set-Content tsconfig.app.json $tsConfig -NoNewline -Encoding utf8

        $rootTsConfig = Get-Content tsconfig.json -Raw
        $rootTsConfig = $rootTsConfig -replace '"files": \[\],', "`"compilerOptions`": {`r`n    `"baseUrl`": `".`",`r`n    `"paths`": { `"@/*`": [`"./src/*`"] }`r`n  },`r`n  `"files`": [],"
        Set-Content tsconfig.json $rootTsConfig -NoNewline -Encoding utf8

        $viteConfig = Get-Content vite.config.ts -Raw
        $viteConfig = $viteConfig -replace 'import react from', "import { fileURLToPath, URL } from `"node:url`"`r`nimport react from"
        $viteConfig = $viteConfig -replace 'plugins: \[', "resolve: {`r`n    alias: {`r`n      `"@`": fileURLToPath(new URL(`"./src`", import.meta.url)),`r`n    },`r`n  },`r`n  plugins: ["
        Set-Content vite.config.ts $viteConfig -NoNewline -Encoding utf8

        & npm.cmd exec --yes -- shadcn@latest init --preset b27GcrRo --template vite --yes
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        & npm.cmd exec --yes -- shadcn@latest add button card badge --yes
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Copy-Item "$scriptDirectory\shadcn-template\src\*" src -Recurse -Force
    }

    if ($Electron) {
        New-Item -ItemType Directory -Path electron -Force | Out-Null
        Copy-Item "$scriptDirectory\electronMain.cjs" electron\main.cjs -Force
        $packageJson = Get-Content package.json -Raw | ConvertFrom-Json
        $packageJson | Add-Member -NotePropertyName main -NotePropertyValue "electron/main.cjs"
        $packageJson.scripts | Add-Member -NotePropertyName 'electron:dev' -NotePropertyValue 'concurrently -k "vite --host 127.0.0.1" "wait-on http://127.0.0.1:5173 && electron electron/main.cjs"'
        $packageJson | ConvertTo-Json -Depth 10 | Set-Content package.json -NoNewline -Encoding utf8
    }

    if ($Capacitor) {
        $appIdName = $projectName -replace '[^a-zA-Z0-9_]', ''
        if ($appIdName -match '^[0-9]') { $appIdName = "app$appIdName" }
        $previousCi = $env:CI
        $env:CI = "1"
        try {
            & npm.cmd exec --yes -- cap init $projectName "com.example.$appIdName" --web-dir dist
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
