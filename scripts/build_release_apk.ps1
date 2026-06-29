param(
    [string]$Version = "1.0.1",
    [int]$BuildNumber = 2
)

$ErrorActionPreference = 'Stop'

$artifactName = "PinesphereERP_V$Version_Build$BuildNumber.apk"
$sourceApk = Join-Path $PSScriptRoot '..\build\app\outputs\flutter-apk\app-release.apk'
$targetApk = Join-Path $PSScriptRoot "..\build\app\outputs\flutter-apk\$artifactName"

Write-Host "Cleaning previous build artifacts..."
flutter clean
flutter pub get

Write-Host "Building release APK..."
flutter build apk --release

if (-not (Test-Path $sourceApk)) {
    throw "Release APK not found at $sourceApk"
}

Copy-Item -Path $sourceApk -Destination $targetApk -Force

$sizeInMB = [math]::Round(((Get-Item $targetApk).Length / 1MB), 2)
Write-Host "Generated APK: $artifactName"
Write-Host "APK size: $sizeInMB MB"

if ($sizeInMB -gt 200) {
    Write-Warning "APK exceeds 200 MB. Optimize assets/dependencies before distribution."
} elseif ($sizeInMB -gt 100) {
    Write-Warning "APK is above 100 MB. Review optimization opportunities."
} else {
    Write-Host "APK size is within recommended release limits."
}
