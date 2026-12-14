param(
    [string]$Dir = "",
    [string]$Scene = "",
    [switch]$Help
)

if ($Help -or [string]::IsNullOrWhiteSpace($Dir)) {
    Write-Host "`nManim Slides | Present" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage:"
    Write-Host '  .\present.ps1 -Dir <folder> [-Scene <nama>]'
    Write-Host ""
    Write-Host "Examples:"
    Write-Host '  .\present.ps1 -Dir "Kalkulus 1\Bab 1"'
    Write-Host '  .\present.ps1 -Dir "Fisika\Gelombang" -Scene Gelombang'
    Write-Host ""
    return
}

$tool = Join-Path $PSScriptRoot ".venv\Scripts\manim-slides.exe"
$folder = Join-Path $PSScriptRoot $Dir
$slides = Join-Path $folder "slides"

if (-not (Test-Path -LiteralPath $tool -PathType Leaf)) {
    throw "Manim Slides tidak ditemukan di .venv."
}

if (-not (Test-Path -LiteralPath $slides -PathType Container)) {
    throw "Hasil render tidak ditemukan: $slides"
}

# Deteksi scene jika hanya ada satu
if (-not $Scene) {
    $scenes = @(Get-ChildItem -LiteralPath $slides -Filter "*.json" -File)

    if ($scenes.Count -ne 1) {
        throw "Scene tidak unik. Gunakan parameter -Scene."
    }

    $Scene = $scenes[0].BaseName
}

if (-not (Test-Path -LiteralPath (Join-Path $slides "$Scene.json"))) {
    throw "Scene $Scene tidak ditemukan."
}

Write-Host "Membuka presentasi: $Scene" -ForegroundColor Cyan

& $tool present --folder $slides $Scene

if ($LASTEXITCODE -ne 0) {
    throw "Gagal membuka presentasi."
}