# check-env.ps1 - Diagnosa isi .env tanpa menampilkan nilai asli
# Usage: .\check-env.ps1

$EnvFile = Join-Path $PSScriptRoot "erp-backend\.env"

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Diagnosa erp-backend\.env" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Write-Host "[ERR] File tidak ditemukan: $EnvFile" -ForegroundColor Red
    exit 1
}

Write-Host "Lokasi : $EnvFile" -ForegroundColor Gray
Write-Host ""

$keys = @{}
$lineNum = 0
$skipped = 0

foreach ($rawLine in [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)) {
    $lineNum++
    $line = $rawLine.Trim()

    if ($line.Length -eq 0)      { continue }
    if ($line.StartsWith("#"))   { $skipped++; continue }

    $eqPos = $line.IndexOf("=")
    if ($eqPos -lt 1) {
        Write-Host "  Baris $lineNum : (format tidak valid, tidak ada '=')" -ForegroundColor Yellow
        continue
    }

    $key   = $line.Substring(0, $eqPos).Trim()
    $value = $line.Substring($eqPos + 1).Trim()

    $keys[$key] = $value
}

Write-Host "Semua key yang terbaca:" -ForegroundColor White
Write-Host ""

foreach ($k in ($keys.Keys | Sort-Object)) {
    $v = $keys[$k]
    if ($v.Length -eq 0) {
        $status = "KOSONG"
        $color  = "Red"
    } else {
        $preview = $v.Substring(0, [Math]::Min(6, $v.Length)) + "..."
        $status  = "ADA  ($($v.Length) karakter)  [$preview]"
        $color   = "Green"
    }
    Write-Host ("  {0,-45} {1}" -f $k, $status) -ForegroundColor $color
}

Write-Host ""
Write-Host "------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

# Cek khusus key Google OAuth
$required = @(
    "GOOGLE_CLIENT_IDS",
    "GOOGLE_OAUTH_DESKTOP_CLIENT_ID",
    "GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET"
)

Write-Host "Cek key Google OAuth:" -ForegroundColor White
Write-Host ""

foreach ($r in $required) {
    if (-not $keys.ContainsKey($r)) {
        Write-Host "  [TIDAK ADA] $r" -ForegroundColor Red
    } elseif ($keys[$r].Length -eq 0) {
        Write-Host "  [KOSONG   ] $r" -ForegroundColor Yellow
    } else {
        Write-Host "  [OK       ] $r" -ForegroundColor Green
    }
}

Write-Host ""

# Cek kesamaan CLIENT_ID dan CLIENT_IDS
if ($keys.ContainsKey("GOOGLE_CLIENT_IDS") -and $keys.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_ID")) {
    $ids  = $keys["GOOGLE_CLIENT_IDS"].Split(",")[0].Trim()
    $cid  = $keys["GOOGLE_OAUTH_DESKTOP_CLIENT_ID"].Trim()

    Write-Host "Konsistensi CLIENT_ID:" -ForegroundColor White
    Write-Host ""

    if ($ids -eq $cid) {
        Write-Host "  [OK] GOOGLE_CLIENT_IDS (item pertama) == GOOGLE_OAUTH_DESKTOP_CLIENT_ID" -ForegroundColor Green
    } else {
        Write-Host "  [!!!] TIDAK SAMA!" -ForegroundColor Red
        Write-Host "        GOOGLE_CLIENT_IDS (item pertama) : $($ids.Substring(0,[Math]::Min(30,$ids.Length)))..." -ForegroundColor Yellow
        Write-Host "        GOOGLE_OAUTH_DESKTOP_CLIENT_ID   : $($cid.Substring(0,[Math]::Min(30,$cid.Length)))..." -ForegroundColor Yellow
        Write-Host "        Kedua nilai harus identik agar backend bisa memvalidasi token." -ForegroundColor Yellow
    }
    Write-Host ""
}

Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
