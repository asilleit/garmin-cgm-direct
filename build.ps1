param(
    [string]$Device = 'fenix6xpro'
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$javaBin = Join-Path $projectRoot 'tools\jdk-17\bin'
$javaExe = Join-Path $javaBin 'java.exe'
$privateKey = Join-Path $projectRoot 'tools\developer_key'
$sdkRoot = Join-Path $projectRoot 'tools\connectiq-sdk'
$sdkConfig = Join-Path $env:APPDATA 'Garmin\ConnectIQ\current-sdk.cfg'
$outputDirectory = Join-Path $projectRoot 'bin'

if (-not (Test-Path $javaExe)) {
    $java = Get-Command java.exe -ErrorAction SilentlyContinue
    if ($null -eq $java) {
        throw "Java 17 not found."
    }
    $javaExe = $java.Source
}

if (-not (Test-Path $privateKey)) {
    throw "Developer key missing: $privateKey"
}

if (-not (Test-Path (Join-Path $sdkRoot 'bin\monkeyc.bat'))) {
    if (-not (Test-Path $sdkConfig)) {
        throw "Connect IQ SDK not found."
    }
    $sdkRoot = (Get-Content $sdkConfig -Raw).Trim()
}

$compiler = Join-Path $sdkRoot 'bin\monkeyc.bat'
New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null
$env:PATH = "$(Split-Path -Parent $javaExe);$env:PATH"
Push-Location $projectRoot
try {
    [xml]$manifest = Get-Content (Join-Path $projectRoot 'manifest.xml')
    $products = @($manifest.manifest.application.products.product | ForEach-Object { $_.id })
    if ($Device -notin $products) {
        throw "Device '$Device' is not declared in manifest.xml."
    }
    $output = Join-Path $outputDirectory "Garmin-CGM-Direct-$Device.prg"
    & $compiler -d $Device -f monkey.jungle -o $output -y $privateKey -w
    if ($LASTEXITCODE -ne 0) {
        throw "Compiler failed with exit code $LASTEXITCODE."
    }

    $package = Join-Path $outputDirectory 'Garmin-CGM-Direct.iq'
    & $compiler -e -r -f monkey.jungle -o $package -y $privateKey -w
    if ($LASTEXITCODE -ne 0) {
        throw "Application package export failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
