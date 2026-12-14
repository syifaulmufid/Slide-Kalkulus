
<#
.SYNOPSIS
    Render Manim Slides dari folder apa pun.

.EXAMPLE
    .\render.ps1 -Dir "Kalkulus 1\Bab 1"

.EXAMPLE
    .\render.ps1 -Dir "Fisika\Gelombang" -Quality high
#>

param(
    [string]$Dir = "",
    [string]$Scene = "",
    [string]$File = "main.py",

    [ValidateSet("low", "medium", "high")]
    [string]$Quality = "low",

    [switch]$Help
)

# ============================================
# HELP
# ============================================

if ($Help -or [string]::IsNullOrWhiteSpace($Dir)) {
    Write-Host "`nManim Slides | Render" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage:"
    Write-Host '  .\render.ps1 -Dir <folder> [options]'
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -Dir       Path folder relatif dari root (wajib)"
    Write-Host "  -Scene     Nama class Slide (otomatis jika unik)"
    Write-Host "  -File      File Python (default: main.py)"
    Write-Host "  -Quality   low, medium, high (default: low)"
    Write-Host "  -Help      Tampilkan bantuan"
    Write-Host ""
    Write-Host "Examples:"
    Write-Host '  .\render.ps1 -Dir "Kalkulus 1\Bab 1"'
    Write-Host '  .\render.ps1 -Dir "Fisika\Gelombang"'
    Write-Host '  .\render.ps1 -Dir "Aljabar\Matriks" -Quality high'
    Write-Host '  .\render.ps1 -Dir "Topik A" -Scene Demo'
    Write-Host ""
    return
}

# ============================================
# PATH
# ============================================

$root = $PSScriptRoot
$manimSlides = Join-Path $root ".venv\Scripts\manim-slides.exe"
$folderPath = Join-Path $root $Dir

if (-not (Test-Path -LiteralPath $manimSlides)) {
    throw "Manim Slides tidak ditemukan di .venv."
}

if (-not (Test-Path -LiteralPath $folderPath -PathType Container)) {
    throw "Folder tidak ditemukan: $folderPath"
}

$folderPath = (Resolve-Path -LiteralPath $folderPath).ProviderPath
$mainFile = Join-Path $folderPath $File

if (-not (Test-Path -LiteralPath $mainFile -PathType Leaf)) {
    throw "File Python tidak ditemukan: $mainFile"
}

# ============================================
# SCENE DETECTION
# ============================================

if (-not $Scene) {
    $foundScenes = @(
        Select-String -LiteralPath $mainFile `
            -Pattern '^\s*class\s+(\w+)\s*\(\s*(?:Slide|ThreeDSlide)\s*\)' `
            -AllMatches |
        ForEach-Object {
            foreach ($match in $_.Matches) {
                $match.Groups[1].Value
            }
        } | Select-Object -Unique
    )

    if ($foundScenes.Count -eq 1) {
        $Scene = $foundScenes[0]
    }
    else {
        throw "Scene tidak dapat ditentukan secara unik. Gunakan -Scene <nama_class>."
    }
}

# ============================================
# QUALITY
# ============================================

$qualityFlags = @{
    low    = "-ql"
    medium = "-qm"
    high   = "-qh"
}

$qualityFlag = $qualityFlags[$Quality]

# ============================================
# RENDER
# ============================================

Write-Host "`nManim Slides | Rendering" -ForegroundColor Cyan
Write-Host "Folder  : $Dir"
Write-Host "File    : $File"
Write-Host "Scene   : $Scene"
Write-Host "Quality : $Quality"
Write-Host ""

Push-Location $root

try {
    & $manimSlides render $mainFile $Scene $qualityFlag

    if ($LASTEXITCODE -ne 0) {
        throw "Render gagal: $Scene"
    }
}
finally {
    Pop-Location
}

Write-Host "`nRender berhasil!" -ForegroundColor Green
