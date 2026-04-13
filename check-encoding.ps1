# check-encoding.ps1 - Diagnosa encoding dan raw content erp-backend\.env

$EnvFile = Join-Path $PSScriptRoot "erp-backend\.env"

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Diagnosa Encoding erp-backend\.env" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Write-Host "[ERR] File tidak ditemukan: $EnvFile" -ForegroundColor Red
    exit 1
}

# 1. Baca raw bytes untuk deteksi BOM / encoding
$bytes = [System.IO.File]::ReadAllBytes($EnvFile)
$totalBytes = $bytes.Length
Write-Host "Ukuran file : $totalBytes bytes" -ForegroundColor Gray

# Deteksi BOM
if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    Write-Host "Encoding    : UTF-8 dengan BOM" -ForegroundColor Yellow
    Write-Host "  [!!!] Hapus BOM agar file bisa dibaca dengan benar." -ForegroundColor Yellow
} elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
    Write-Host "Encoding    : UTF-16 LE (BOM FF FE)" -ForegroundColor Red
    Write-Host "  [ERR] File harus disimpan sebagai UTF-8 tanpa BOM!" -ForegroundColor Red
    Write-Host "  Buka file di Notepad -> Save As -> pilih encoding 'UTF-8' (bukan UTF-16)" -ForegroundColor Yellow
} elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) {
    Write-Host "Encoding    : UTF-16 BE (BOM FE FF)" -ForegroundColor Red
    Write-Host "  [ERR] File harus disimpan sebagai UTF-8 tanpa BOM!" -ForegroundColor Red
} else {
    Write-Host "Encoding    : UTF-8 tanpa BOM (OK)" -ForegroundColor Green
}

Write-Host ""

# 2. Cek null bytes (tanda UTF-16)
$nullCount = 0
foreach ($b in $bytes) {
    if ($b -eq 0x00) { $nullCount++ }
}
if ($nullCount -gt 0) {
    Write-Host "[ERR] Ditemukan $nullCount null byte (0x00) -- file kemungkinan UTF-16!" -ForegroundColor Red
    Write-Host "      Simpan ulang file sebagai UTF-8." -ForegroundColor Yellow
} else {
    Write-Host "[OK ] Tidak ada null byte -- encoding normal." -ForegroundColor Green
}

Write-Host ""

# 3. Baca ulang sebagai teks lalu cari baris Google
Write-Host "------------------------------------------------" -ForegroundColor DarkGray
Write-Host "Raw baris yang mengandung 'GOOGLE':" -ForegroundColor White
Write-Host ""

$found = $false
$allLines = [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)
$lineNum  = 0

foreach ($rawLine in $allLines) {
    $lineNum++
    if ($rawLine -match "GOOGLE") {
        $found = $true

        # Tampilkan hex dari setiap karakter untuk deteksi invisible chars
        $eqPos = $rawLine.IndexOf("=")
        if ($eqPos -ge 0) {
            $key   = $rawLine.Substring(0, $eqPos)
            $value = $rawLine.Substring($eqPos + 1)

            $keyClean   = $key.Trim()
            $valueClean = $value.Trim()

            $valDisplay = if ($valueClean.Length -gt 0) {
                "ADA ($($valueClean.Length) karakter) -- preview: $($valueClean.Substring(0,[Math]::Min(20,$valueClean.Length)))..."
            } else {
                "KOSONG"
            }

            $valColor = if ($valueClean.Length -gt 0) { "Green" } else { "Red" }

            Write-Host "  Baris $($lineNum): $keyClean" -ForegroundColor Gray
            Write-Host "    Value : $valDisplay" -ForegroundColor $valColor

            # Cek karakter tersembunyi di key
            $hasHidden = $false
            foreach ($c in $key.ToCharArray()) {
                $code = [int]$c
                if ($code -lt 32 -and $code -ne 9) { $hasHidden = $true }
            }
            if ($hasHidden) {
                Write-Host "    [!!!] Key mengandung karakter tersembunyi!" -ForegroundColor Red
            }

            # Cek trailing whitespace di value
            if ($value.Length -gt 0 -and $value -ne $valueClean) {
                Write-Host "    [!!!] Value punya spasi di awal/akhir -- akan di-trim otomatis." -ForegroundColor Yellow
            }

            # Cek apakah value pakai tanda kutip
            if ($valueClean.StartsWith('"') -or $valueClean.StartsWith("'")) {
                Write-Host "    [!!!] Value diawali tanda kutip -- HAPUS tanda kutip dari .env!" -ForegroundColor Red
                Write-Host "          Contoh salah : GOOGLE_CLIENT_IDS=`"nilai`"" -ForegroundColor Yellow
                Write-Host "          Contoh benar : GOOGLE_CLIENT_IDS=nilai" -ForegroundColor Green
            }
        } else {
            Write-Host "  Baris $($lineNum): $rawLine  [tidak ada tanda '=']" -ForegroundColor Yellow
        }

        Write-Host ""
    }
}

if (-not $found) {
    Write-Host "  Tidak ditemukan baris yang mengandung kata 'GOOGLE'." -ForegroundColor Red
    Write-Host "  Pastikan nama variabel ditulis dengan benar:" -ForegroundColor Yellow
    Write-Host "    GOOGLE_CLIENT_IDS" -ForegroundColor Yellow
    Write-Host "    GOOGLE_OAUTH_DESKTOP_CLIENT_ID" -ForegroundColor Yellow
    Write-Host "    GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET" -ForegroundColor Yellow
}

Write-Host "------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

# 4. Saran perbaikan
Write-Host "Jika ada masalah encoding, ikuti langkah berikut:" -ForegroundColor White
Write-Host ""
Write-Host "  Cara 1 - VS Code:" -ForegroundColor Cyan
Write-Host "    1. Buka erp-backend\.env di VS Code"
Write-Host "    2. Klik 'UTF-16 LE' / 'UTF-8 BOM' di status bar kanan bawah"
Write-Host "    3. Pilih 'Save with Encoding' -> pilih 'UTF-8'"
Write-Host ""
Write-Host "  Cara 2 - PowerShell (otomatis):" -ForegroundColor Cyan
Write-Host "    Jalankan: .\fix-env-encoding.ps1"
Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
