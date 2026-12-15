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
    $output = Join-Path $outputDirectory 'Garmin-CGM-Direct-fenix6xpro.prg'
    & $compiler -d fenix6xpro -f monkey.jungle -o $output -y $privateKey -w
    if ($LASTEXITCODE -ne 0) {
        throw "Compiler failed with exit code $LASTEXITCODE."
    }

    $package = Join-Path $outputDirectory 'Garmin-CGM-Direct-fenix6xpro.iq'
    & $compiler -d fenix6xpro -e -r -f monkey.jungle -o $package -y $privateKey -w
    if ($LASTEXITCODE -ne 0) {
        throw "Application package export failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
