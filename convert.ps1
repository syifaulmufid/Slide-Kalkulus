$root = $PSScriptRoot
$exe = Join-Path $root '.venv\Scripts\manim-slides.exe'
$folderPath = Join-Path $root $Dir

if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw 'manim-slides.exe tidak ditemukan di .venv proyek.'
}
if (-not (Test-Path -LiteralPath $folderPath -PathType Container)) {
    throw "Folder tidak ditemukan: $folderPath"
}

$folderPath = (Resolve-Path -LiteralPath $folderPath).ProviderPath
$slidesDir = Join-Path $folderPath 'slides'
$outputHtml = Join-Path $folderPath 'index.html'
$outputAssets = Join-Path $folderPath 'index_assets'

if (-not (Test-Path -LiteralPath $slidesDir -PathType Container)) {
    throw 'Folder slides/ belum ada. Jalankan render.ps1 terlebih dahulu.'
}

if ([string]::IsNullOrWhiteSpace($Scene)) {
    $jsonFiles = @(Get-ChildItem -LiteralPath $slidesDir -Filter '*.json' -File)
    if ($jsonFiles.Count -ne 1) {
        throw 'Scene tidak unik atau belum ada. Tentukan nama scene dengan -Scene.'
    }
    $Scene = $jsonFiles[0].BaseName
}

$slideJson = Join-Path $slidesDir "$Scene.json"
if (-not (Test-Path -LiteralPath $slideJson -PathType Leaf)) {
    throw "Metadata slide tidak ditemukan: $slideJson"
}

# Kerjakan konversi di folder sementara agar output sebelumnya tidak hilang
# apabila tahap konversi gagal.
$tempDir = Join-Path $folderPath ('.convert-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempDir -ErrorAction Stop | Out-Null
$tempHtml = Join-Path $tempDir 'index.html'
$tempAssets = Join-Path $tempDir 'index_assets'
$backupHtml = Join-Path $tempDir 'old-index.html'
$backupAssets = Join-Path $tempDir 'old-index_assets'

$oldHtmlMoved = $false
$oldAssetsMoved = $false
$newHtmlMoved = $false
$newAssetsMoved = $false
$canCleanup = $true

Write-Host "`nConverting: $Dir | $Scene" -ForegroundColor Cyan

try {
    Push-Location $root
    try {
        & $exe convert --folder $slidesDir $Scene $tempHtml
        if ($LASTEXITCODE -ne 0) {
            throw "Convert gagal (exit code $LASTEXITCODE)."
        }
    }
    finally {
        Pop-Location
    }

    if (-not (Test-Path -LiteralPath $tempHtml -PathType Leaf)) {
        throw 'Hasil index.html tidak ditemukan.'
    }
    if (-not (Test-Path -LiteralPath $tempAssets -PathType Container)) {
        throw 'Folder index_assets/ hasil convert tidak ditemukan.'
    }

    # Backup hasil lama, pasang hasil baru. Bila gagal, pulihkan backup.
    if (Test-Path -LiteralPath $outputHtml) {
        Move-Item -LiteralPath $outputHtml -Destination $backupHtml -ErrorAction Stop
        $oldHtmlMoved = $true
    }
    if (Test-Path -LiteralPath $outputAssets) {
        Move-Item -LiteralPath $outputAssets -Destination $backupAssets -ErrorAction Stop
        $oldAssetsMoved = $true
    }
    Move-Item -LiteralPath $tempAssets -Destination $outputAssets -ErrorAction Stop
    $newAssetsMoved = $true
    Move-Item -LiteralPath $tempHtml -Destination $outputHtml -ErrorAction Stop
    $newHtmlMoved = $true
}
catch {
    $originalError = $_
    try {
        if ($newHtmlMoved) {
            Remove-Item -LiteralPath $outputHtml -Force -ErrorAction Stop
        }
        if ($newAssetsMoved) {
            Remove-Item -LiteralPath $outputAssets -Recurse -Force -ErrorAction Stop
        }
        if ($oldHtmlMoved) {
            Move-Item -LiteralPath $backupHtml -Destination $outputHtml -ErrorAction Stop
        }
        if ($oldAssetsMoved) {
            Move-Item -LiteralPath $backupAssets -Destination $outputAssets -ErrorAction Stop
        }
    }
    catch {
        $canCleanup = $false
        Write-Warning "Pemulihan output lama gagal. Periksa backup di: $tempDir"
    }
    throw $originalError
}
finally {
    if ($canCleanup -and (Test-Path -LiteralPath $tempDir)) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
}

Write-Host "HTML diperbarui: $outputHtml" -ForegroundColor Green
if ($Open) {
    Start-Process -FilePath $outputHtml
}