# check-oauth.ps1 - Validasi format Google OAuth credentials di erp-backend\.env

$EnvFile = Join-Path $PSScriptRoot "erp-backend\.env"

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Validasi Google OAuth Credentials" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Write-Host "[ERR] File tidak ditemukan: $EnvFile" -ForegroundColor Red
    exit 1
}

# Baca .env dengan ReadAllLines (konsisten, tidak bergantung default encoding PowerShell)
$cfg = @{}
foreach ($rawLine in [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)) {
    $line = $rawLine.Trim()
    if ($line.Length -eq 0)    { continue }
    if ($line.StartsWith("#")) { continue }
    $eqPos = $line.IndexOf("=")
    if ($eqPos -lt 1)          { continue }
    $key         = $line.Substring(0, $eqPos).Trim()
    $value       = $line.Substring($eqPos + 1).Trim()
    $cfg[$key]   = $value
}

$clientId     = if ($cfg.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_ID"))     { $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_ID"] }     else { "" }
$clientSecret = if ($cfg.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET")) { $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET"] } else { "" }
$clientIds    = if ($cfg.ContainsKey("GOOGLE_CLIENT_IDS"))                  { $cfg["GOOGLE_CLIENT_IDS"] }                  else { "" }

$ok = $true

# ==============================================================================
# 1. Validasi GOOGLE_OAUTH_DESKTOP_CLIENT_ID
# ==============================================================================
Write-Host "[ 1 ] GOOGLE_OAUTH_DESKTOP_CLIENT_ID" -ForegroundColor White
Write-Host ""

if ($clientId.Length -eq 0) {
    Write-Host "  [ERR] Kosong." -ForegroundColor Red
    $ok = $false
} else {
    Write-Host "  Nilai (raw) : $clientId" -ForegroundColor Gray
    Write-Host ""

    # Format yang benar: {angka}-{string}.apps.googleusercontent.com
    # Contoh         : 76572414748-rn4hr3jf6abcdefgh.apps.googleusercontent.com

    $hasDash      = $clientId.Contains("-")
    $hasDomain    = $clientId.EndsWith(".apps.googleusercontent.com")
    $dashPos      = $clientId.IndexOf("-")
    $prefixOk     = $dashPos -gt 0 -and ($clientId.Substring(0, $dashPos) -match "^\d+$")

    if (-not $hasDomain) {
        Write-Host "  [ERR] Tidak diakhiri '.apps.googleusercontent.com'" -ForegroundColor Red
        Write-Host "        Format yang benar:" -ForegroundColor Yellow
        Write-Host "          123456789-abcdefghij.apps.googleusercontent.com" -ForegroundColor Yellow
        $ok = $false
    } else {
        Write-Host "  [OK ] Diakhiri '.apps.googleusercontent.com'" -ForegroundColor Green
    }

    if (-not $hasDash) {
        Write-Host "  [ERR] Tidak ada tanda '-' (dash) di Client ID!" -ForegroundColor Red
        Write-Host "        Client ID Google selalu berformat:" -ForegroundColor Yellow
        Write-Host "          {angka_project}-{kode_random}.apps.googleusercontent.com" -ForegroundColor Yellow
        Write-Host "        Pastikan kamu salin nilai yang lengkap dari Google Cloud Console." -ForegroundColor Yellow
        $ok = $false
    } elseif (-not $prefixOk) {
        Write-Host "  [ERR] Bagian sebelum '-' bukan angka murni." -ForegroundColor Red
        Write-Host "        Contoh yang benar: 76572414748-rn4hr3jf..." -ForegroundColor Yellow
        $ok = $false
    } else {
        Write-Host "  [OK ] Mengandung '-' dan prefix angka valid" -ForegroundColor Green
    }

    # Panjang wajar: biasanya 50-80 karakter
    if ($clientId.Length -lt 40) {
        Write-Host "  [!!!] Panjang hanya $($clientId.Length) karakter -- kemungkinan terpotong saat copy-paste." -ForegroundColor Yellow
        $ok = $false
    } else {
        Write-Host "  [OK ] Panjang $($clientId.Length) karakter (wajar)" -ForegroundColor Green
    }

    # Cek tanda kutip
    if ($clientId.StartsWith('"') -or $clientId.StartsWith("'")) {
        Write-Host "  [ERR] Diawali tanda kutip -- hapus tanda kutip dari .env!" -ForegroundColor Red
        $ok = $false
    }
    if ($clientId.EndsWith('"') -or $clientId.EndsWith("'")) {
        Write-Host "  [ERR] Diakhiri tanda kutip -- hapus tanda kutip dari .env!" -ForegroundColor Red
        $ok = $false
    }
}

Write-Host ""

# ==============================================================================
# 2. Validasi GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET
# ==============================================================================
Write-Host "[ 2 ] GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET" -ForegroundColor White
Write-Host ""

if ($clientSecret.Length -eq 0) {
    Write-Host "  [ERR] Kosong." -ForegroundColor Red
    $ok = $false
} else {
    # Sensor nilai: tampilkan hanya 6 karakter pertama + ****
    $preview = $clientSecret.Substring(0, [Math]::Min(12, $clientSecret.Length)) + "****"
    Write-Host "  Nilai (sensor) : $preview" -ForegroundColor Gray
    Write-Host ""

    # Format yang benar: dimulai dengan GOCSPX-
    if (-not $clientSecret.StartsWith("GOCSPX-")) {
        Write-Host "  [ERR] Tidak diawali 'GOCSPX-'" -ForegroundColor Red
        Write-Host "        Client Secret Desktop Google selalu dimulai dengan 'GOCSPX-'" -ForegroundColor Yellow
        Write-Host "        Pastikan kamu salin Client Secret (bukan Client ID) dari Google Cloud Console." -ForegroundColor Yellow
        $ok = $false
    } else {
        Write-Host "  [OK ] Diawali 'GOCSPX-'" -ForegroundColor Green
    }

    # Panjang wajar: biasanya 35-45 karakter
    if ($clientSecret.Length -lt 30) {
        Write-Host "  [!!!] Panjang hanya $($clientSecret.Length) karakter -- kemungkinan terpotong." -ForegroundColor Yellow
        $ok = $false
    } else {
        Write-Host "  [OK ] Panjang $($clientSecret.Length) karakter (wajar)" -ForegroundColor Green
    }

    # Cek tanda kutip
    if ($clientSecret.StartsWith('"') -or $clientSecret.StartsWith("'")) {
        Write-Host "  [ERR] Diawali tanda kutip -- hapus tanda kutip dari .env!" -ForegroundColor Red
        $ok = $false
    }
}

Write-Host ""

# ==============================================================================
# 3. Konsistensi CLIENT_IDS vs CLIENT_ID
# ==============================================================================
Write-Host "[ 3 ] Konsistensi GOOGLE_CLIENT_IDS vs GOOGLE_OAUTH_DESKTOP_CLIENT_ID" -ForegroundColor White
Write-Host ""

if ($clientIds.Length -gt 0 -and $clientId.Length -gt 0) {
    $firstId = $clientIds.Split(",")[0].Trim()
    if ($firstId -eq $clientId) {
        Write-Host "  [OK ] Nilai sama -- backend dan Flutter akan pakai Client ID yang identik." -ForegroundColor Green
    } else {
        Write-Host "  [ERR] TIDAK SAMA!" -ForegroundColor Red
        Write-Host "        GOOGLE_CLIENT_IDS (item pertama) : $firstId" -ForegroundColor Yellow
        Write-Host "        GOOGLE_OAUTH_DESKTOP_CLIENT_ID   : $clientId" -ForegroundColor Yellow
        Write-Host "        Kedua nilai HARUS identik agar backend bisa validasi token dari Flutter." -ForegroundColor Yellow
        $ok = $false
    }
} elseif ($clientIds.Length -eq 0) {
    Write-Host "  [!!!] GOOGLE_CLIENT_IDS kosong -- backend tidak bisa validasi Google token." -ForegroundColor Yellow
    $ok = $false
}

Write-Host ""
Write-Host "------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

# ==============================================================================
# Ringkasan
# ==============================================================================
if ($ok) {
    Write-Host "  SEMUA VALID -- Jalankan: .\run.ps1" -ForegroundColor Green
} else {
    Write-Host "  ADA MASALAH -- Perbaiki nilai di erp-backend\.env lalu jalankan ulang script ini." -ForegroundColor Red
    Write-Host ""
    Write-Host "  Cara mendapatkan nilai yang benar:" -ForegroundColor White
    Write-Host "    1. Buka https://console.cloud.google.com/apis/credentials" -ForegroundColor Gray
    Write-Host "    2. Klik nama credential Desktop app kamu" -ForegroundColor Gray
    Write-Host "    3. Salin 'Client ID'     -> GOOGLE_CLIENT_IDS dan GOOGLE_OAUTH_DESKTOP_CLIENT_ID" -ForegroundColor Gray
    Write-Host "    4. Salin 'Client secret' -> GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET" -ForegroundColor Gray
    Write-Host "    5. Pastikan copy LENGKAP, tidak ada karakter yang terpotong" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Contoh format yang benar di .env:" -ForegroundColor White
    Write-Host "    GOOGLE_CLIENT_IDS=76572414748-rn4hr3jf6abcdef.apps.googleusercontent.com" -ForegroundColor Gray
    Write-Host "    GOOGLE_OAUTH_DESKTOP_CLIENT_ID=76572414748-rn4hr3jf6abcdef.apps.googleusercontent.com" -ForegroundColor Gray
    Write-Host "    GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET=GOCSPX-AbCdEfGhIjKlMnOpQrStUv" -ForegroundColor Gray
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
