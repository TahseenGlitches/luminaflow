# LuminaFlow - Environment Check Script
# Run: powershell -ExecutionPolicy Bypass -File scripts/setup-check.ps1

param([switch]$Fix)

Write-Host ""
Write-Host "  ✨ LuminaFlow Environment Check" -ForegroundColor Cyan
Write-Host "  ================================" -ForegroundColor Cyan
Write-Host ""

$allGood = $true

# 1. Check Flutter
Write-Host "Checking Flutter..." -ForegroundColor Gray
$flutter = Get-Command flutter -ErrorAction SilentlyContinue
if ($flutter) {
    $flutterVersion = (flutter --version 2>&1 | Select-String "Flutter").ToString().Trim()
    Write-Host "  [✓] Flutter: $flutterVersion" -ForegroundColor Green
} else {
    Write-Host "  [✗] Flutter NOT FOUND" -ForegroundColor Red
    Write-Host "      → Install: https://docs.flutter.dev/get-started/install/windows/web" -ForegroundColor Yellow
    $allGood = $false
}

# 2. Check Git
Write-Host "Checking Git..." -ForegroundColor Gray
$git = Get-Command git -ErrorAction SilentlyContinue
if ($git) {
    Write-Host "  [✓] Git: $(git --version)" -ForegroundColor Green
} else {
    Write-Host "  [✗] Git NOT FOUND" -ForegroundColor Red
    Write-Host "      → Install: https://git-scm.com" -ForegroundColor Yellow
    $allGood = $false
}

# 3. Check Node/npm (for Vercel CLI)
Write-Host "Checking Node.js..." -ForegroundColor Gray
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) {
    Write-Host "  [✓] Node.js: $(node --version)" -ForegroundColor Green
    Write-Host "  [✓] npm: $(npm --version)" -ForegroundColor Green
} else {
    Write-Host "  [✗] Node.js NOT FOUND" -ForegroundColor Yellow
    Write-Host "      → Install: https://nodejs.org (optional, for Vercel CLI)" -ForegroundColor Yellow
}

# 4. Check Dart
Write-Host "Checking Dart..." -ForegroundColor Gray
$dart = Get-Command dart -ErrorAction SilentlyContinue
if ($dart) {
    Write-Host "  [✓] Dart: $(dart --version 2>&1)" -ForegroundColor Green
} else {
    Write-Host "  [✗] Dart NOT FOUND (comes with Flutter)" -ForegroundColor Red
    $allGood = $false
}

Write-Host ""
if ($allGood) {
    Write-Host "  🎉 All checks passed! Ready to run LuminaFlow." -ForegroundColor Green
    Write-Host ""
    Write-Host "  Next steps:" -ForegroundColor Cyan
    Write-Host "    flutter pub get" -ForegroundColor White
    Write-Host "    flutter run -d chrome" -ForegroundColor White
} else {
    Write-Host "  ⚠  Some dependencies are missing. Install them and re-run this script." -ForegroundColor Yellow
}
Write-Host ""
