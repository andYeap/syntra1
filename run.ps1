# ==============================================================================
#  run.ps1 - Syntra ERP Dev Launcher
# ==============================================================================
#  Satu perintah untuk menjalankan backend Go + Flutter.
#  Semua credentials dibaca otomatis dari erp-backend\.env
#
#  Usage:
#    .\run.ps1                    -> jalankan backend + Flutter (Windows)
#    .\run.ps1 -Platform chrome   -> jalankan backend + Flutter (Chrome)
#    .\run.ps1 -SkipBackend       -> hanya Flutter (backend sudah jalan)
#    .\run.ps1 -BackendOnly       -> hanya backend
# ==============================================================================

param(
    [string] $Platform    = "windows",
    [switch] $SkipBackend = $false,
    [switch] $BackendOnly = $false
)

$ErrorActionPreference = "Stop"
$Root    = $PSScriptRoot
$EnvFile = Join-Path $Root "erp-backend\.env"

function Print-Header {
    Write-Host ""
    Write-Host "================================================" -ForegroundColor DarkCyan
    Write-Host "   Syntra ERP  --  Dev Launcher" -ForegroundColor Cyan
    Write-Host "================================================" -ForegroundColor DarkCyan
    Write-Host ""
}

function Print-Step { param([string]$msg) Write-Host "[...] $msg" -ForegroundColor Cyan }
function Print-Ok   { param([string]$msg) Write-Host "[ OK] $msg" -ForegroundColor Green }
function Print-Warn { param([string]$msg) Write-Host "[!!!] $msg" -ForegroundColor Yellow }
function Print-Fail { param([string]$msg) Write-Host "[ERR] $msg" -ForegroundColor Red }

# ==============================================================================
# 1. Baca .env
# ==============================================================================
Print-Header
Write-Host "--- [1/4] Membaca .env ---" -ForegroundColor White
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Print-Fail ".env tidak ditemukan: $EnvFile"
    Write-Host ""
    Write-Host "Jalankan perintah berikut untuk membuat .env dari template:"
    Write-Host "  copy erp-backend\.env.example erp-backend\.env"
    Write-Host "Lalu isi nilainya."
    Write-Host ""
    exit 1
}

# Parse .env - hindari regex agar tidak ada masalah parsing
$cfg = @{}
$lines = [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)
foreach ($rawLine in $lines) {
    $line = $rawLine.Trim()

    # Lewati baris kosong dan komentar
    if ($line.Length -eq 0)        { continue }
    if ($line.StartsWith("#"))      { continue }

    $eqPos = $line.IndexOf("=")
    if ($eqPos -lt 1)              { continue }

    $key   = $line.Substring(0, $eqPos).Trim()
    $value = $line.Substring($eqPos + 1).Trim()
    $cfg[$key] = $value
}

Print-Ok "$($cfg.Count) variabel berhasil dibaca dari .env"

# ==============================================================================
# 2. Ekstrak credentials
# ==============================================================================
Write-Host ""
Write-Host "--- [2/4] Menyiapkan credentials ---" -ForegroundColor White
Write-Host ""

$appPort = "8080"
if ($cfg.ContainsKey("APP_PORT") -and $cfg["APP_PORT"] -ne "") {
    $appPort = $cfg["APP_PORT"]
}

# GOOGLE_OAUTH_DESKTOP_CLIENT_ID bisa diisi langsung,
# atau diambil dari item pertama GOOGLE_CLIENT_IDS sebagai fallback.
$clientId = ""
if ($cfg.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_ID") -and $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_ID"] -ne "") {
    $clientId = $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_ID"].Trim()
} elseif ($cfg.ContainsKey("GOOGLE_CLIENT_IDS") -and $cfg["GOOGLE_CLIENT_IDS"] -ne "") {
    $parts    = $cfg["GOOGLE_CLIENT_IDS"].Split(",")
    $clientId = $parts[0].Trim()
}

$clientSecret = ""
if ($cfg.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET") -and $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET"] -ne "") {
    $clientSecret = $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET"].Trim()
}

# Tampilkan status credentials (sensor nilai asli)
$idDisplay = if ($clientId -ne "") {
    $preview = $clientId.Substring(0, [Math]::Min(20, $clientId.Length))
    "$preview... [OK]"
} else { "(kosong) -- login Google tidak akan tersedia" }

$skDisplay = if ($clientSecret -ne "") { "GOCSPX-**** [OK]" } else { "(kosong) -- login Google tidak akan tersedia" }

Write-Host "  CLIENT_ID     : $idDisplay"
Write-Host "  CLIENT_SECRET : $skDisplay"
Write-Host "  APP_PORT      : $appPort"
Write-Host ""

if ($clientId -eq "" -or $clientSecret -eq "") {
    Print-Warn "Credentials Google belum lengkap."
    Write-Host "  Isi GOOGLE_OAUTH_DESKTOP_CLIENT_ID dan GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET"
    Write-Host "  di file erp-backend\.env  (lihat .env.example untuk panduan)"
    Write-Host ""
}

# Bangun dart-define args
$dartDefines = @()
if ($clientId -ne "") {
    $dartDefines += "--dart-define=GOOGLE_OAUTH_DESKTOP_CLIENT_ID=$clientId"
}
if ($clientSecret -ne "") {
    $dartDefines += "--dart-define=GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET=$clientSecret"
}
if ($cfg.ContainsKey("API_BASE_URL") -and $cfg["API_BASE_URL"] -ne "") {
    $dartDefines += "--dart-define=API_BASE_URL=$($cfg["API_BASE_URL"])"
}

$dartDefineStr = $dartDefines -join " "
Print-Ok "$($dartDefines.Count) dart-define siap"

# ==============================================================================
# 3. Jalankan backend Go
# ==============================================================================
Write-Host ""
Write-Host "--- [3/4] Backend Go ---" -ForegroundColor White
Write-Host ""

if ($SkipBackend) {
    Print-Warn "Backend dilewati (-SkipBackend). Pastikan backend sudah berjalan di :$appPort"
} else {
    # Cek apakah backend sudah berjalan
    $alreadyUp = $false
    try {
        $probe = Invoke-WebRequest `
            -Uri "http://127.0.0.1:$appPort/api/v1/health" `
            -TimeoutSec 2 `
            -UseBasicParsing `
            -ErrorAction Stop
        if ($probe.StatusCode -eq 200) { $alreadyUp = $true }
    } catch { }

    if ($alreadyUp) {
        Print-Ok "Backend sudah berjalan di :$appPort -- tidak perlu restart."
    } else {
        $backendDir = Join-Path $Root "erp-backend"
        $backendCmd = "Set-Location '$backendDir'; Write-Host '=== Backend Go [:$appPort] ===' -ForegroundColor Cyan; go run main.go"

        Start-Process powershell `
            -ArgumentList "-NoExit", "-Command", $backendCmd `
            -WindowStyle Normal

        Print-Step "Menunggu backend siap di :$appPort ..."

        $maxWait = 30
        $waited  = 0
        $ready   = $false
        while ($waited -lt $maxWait) {
            Start-Sleep -Seconds 1
            $waited++
            try {
                $r = Invoke-WebRequest `
                    -Uri "http://127.0.0.1:$appPort/api/v1/health" `
                    -TimeoutSec 1 `
                    -UseBasicParsing `
                    -ErrorAction Stop
                if ($r.StatusCode -eq 200) { $ready = $true; break }
            } catch { }
        }

        if ($ready) {
            Print-Ok "Backend siap! (${waited}s)"
        } else {
            Print-Warn "Backend belum merespons setelah ${maxWait}s -- Flutter tetap diluncurkan."
        }
    }
}

# ==============================================================================
# 4. Jalankan Flutter
# ==============================================================================
Write-Host ""
Write-Host "--- [4/4] Flutter ($Platform) ---" -ForegroundColor White
Write-Host ""

if ($BackendOnly) {
    Print-Warn "Flutter dilewati (-BackendOnly)."
} else {
    $flutterDir = Join-Path $Root "erp_flutter"
    $flutterCmd = "Set-Location '$flutterDir'; Write-Host '=== Flutter [$Platform] ===' -ForegroundColor Cyan; flutter run -d $Platform $dartDefineStr"

    Start-Process powershell `
        -ArgumentList "-NoExit", "-Command", $flutterCmd `
        -WindowStyle Normal

    Print-Ok "Flutter diluncurkan di jendela baru."
}

# ==============================================================================
# Selesai
# ==============================================================================
Write-Host ""
Write-Host "================================================" -ForegroundColor DarkGreen
Write-Host "  Semua proses berjalan di jendela masing-masing" -ForegroundColor Green
Write-Host ""
Write-Host "  Hot reload  : tekan  r  di terminal Flutter" -ForegroundColor Green
Write-Host "  Hot restart : tekan  R  di terminal Flutter" -ForegroundColor Green
Write-Host "  Quit        : tekan  q  di terminal Flutter" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor DarkGreen
Write-Host ""
