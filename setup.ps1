
<#
.SYNOPSIS
    Setup Python environment untuk Manim Slides.

.EXAMPLE
    .\setup.ps1

.EXAMPLE
    .\setup.ps1 -PythonVersion "3.14"
#>

param(
    [string]$PythonVersion = "3.14"
)

$root = $PSScriptRoot
$venvDir = Join-Path $root ".venv"
$venvPython = Join-Path $venvDir "Scripts\python.exe"
$requirements = Join-Path $root "requirements.txt"

Write-Host "`nManim Slides | Setup" -ForegroundColor Cyan
Write-Host "Python : $PythonVersion"
Write-Host "Project: $root"
Write-Host ""

# ============================================
# 1. VALIDASI PYTHON
# ============================================

& py "-$PythonVersion" --version

if ($LASTEXITCODE -ne 0) {
    throw "Python $PythonVersion tidak tersedia."
}

if (-not (Test-Path -LiteralPath $requirements)) {
    throw "requirements.txt tidak ditemukan."
}

# ============================================
# 2. VIRTUAL ENVIRONMENT
# ============================================

if (-not (Test-Path -LiteralPath $venvPython)) {
    if (Test-Path -LiteralPath $venvDir) {
        throw ".venv sudah ada tetapi tidak valid. Periksa sebelum menghapusnya."
    }

    Write-Host "`nMembuat .venv..." -ForegroundColor Yellow

    & py "-$PythonVersion" -m venv $venvDir

    if ($LASTEXITCODE -ne 0) {
        throw "Gagal membuat virtual environment."
    }
}
else {
    Write-Host ".venv sudah tersedia." -ForegroundColor Gray
}

# Pastikan versi environment benar
$actualVersion = & $venvPython --version

if ($LASTEXITCODE -ne 0) {
    throw "Python di .venv tidak dapat dijalankan."
}

if ($actualVersion -notmatch "^Python $([regex]::Escape($PythonVersion))\.") {
    throw "Versi .venv adalah $actualVersion, bukan Python $PythonVersion. Hapus atau pindahkan .venv lama terlebih dahulu."
}

Write-Host "Environment: $actualVersion" -ForegroundColor Green

# ============================================
# 3. INSTALL DEPENDENCIES
# ============================================

Write-Host "`nMenginstal dependencies..." -ForegroundColor Yellow

& $venvPython -m pip install --upgrade pip

if ($LASTEXITCODE -ne 0) {
    throw "Gagal memperbarui pip."
}

& $venvPython -m pip install -r $requirements

if ($LASTEXITCODE -ne 0) {
    throw "Gagal menginstal dependencies."
}

# ============================================
# 4. VERIFY
# ============================================

& $venvPython -m pip check

if ($LASTEXITCODE -ne 0) {
    throw "Ditemukan konflik dependencies."
}

Write-Host "`nSetup berhasil!" -ForegroundColor Green
Write-Host "Aktifkan environment dengan:"
Write-Host '  .\.venv\Scripts\Activate.ps1'
