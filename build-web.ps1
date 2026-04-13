# build-web.ps1 - Build Flutter web untuk production
# Usage: .\build-web.ps1 -ApiUrl "https://your-app.railway.app/api/v1"
#
# Output: erp_flutter\build\web  (siap di-deploy ke Vercel / Netlify / Firebase)

param(
    [string] $ApiUrl          = "",
    [string] $GoogleClientId  = "",
    [string] $GoogleSecret    = ""
)

$Root       = $PSScriptRoot
$EnvFile    = Join-Path $Root "erp-backend\.env"
$FlutterDir = Join-Path $Root "erp_flutter"
$WebOut     = Join-Path $FlutterDir "build\web"
$VercelDir  = Join-Path $Root "vercel-deploy"

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Syntra ERP  --  Build Flutter Web" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# ==============================================================================
# 1. Baca .env sebagai fallback nilai default
# ==============================================================================
$cfg = @{}
if (Test-Path $EnvFile) {
    foreach ($rawLine in [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)) {
        $line  = $rawLine.Trim()
        if ($line.Length -eq 0)    { continue }
        if ($line.StartsWith("#")) { continue }
        $eq = $line.IndexOf("=")
        if ($eq -lt 1)             { continue }
        $k = $line.Substring(0, $eq).Trim()
        $v = $line.Substring($eq + 1).Trim()
        $cfg[$k] = $v
    }
}

# Gunakan parameter jika ada, fallback ke .env
if ($GoogleClientId -eq "" -and $cfg.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_ID")) {
    $GoogleClientId = $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_ID"]
}
if ($GoogleSecret -eq "" -and $cfg.ContainsKey("GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET")) {
    $GoogleSecret = $cfg["GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET"]
}

# ==============================================================================
# 2. Minta API_URL jika belum diisi
# ==============================================================================
Write-Host "--- [1/5] Konfigurasi URL Backend ---" -ForegroundColor White
Write-Host ""

if ($ApiUrl -eq "") {
    Write-Host "  API_BASE_URL belum diisi." -ForegroundColor Yellow
    Write-Host "  Contoh: https://your-app.up.railway.app/api/v1" -ForegroundColor Gray
    Write-Host ""
    $ApiUrl = Read-Host "  Paste URL backend production"
    $ApiUrl = $ApiUrl.Trim()
}

if ($ApiUrl -eq "") {
    Write-Host "  [ERR] API_BASE_URL tidak boleh kosong." -ForegroundColor Red
    exit 1
}

if (-not $ApiUrl.StartsWith("https://")) {
    Write-Host "  [!!!] URL tidak dimulai dengan https:// -- pastikan backend sudah pakai HTTPS." -ForegroundColor Yellow
}

Write-Host "  [OK ] API_BASE_URL : $ApiUrl" -ForegroundColor Green
Write-Host ""

# ==============================================================================
# 3. Tampilkan ringkasan build
# ==============================================================================
Write-Host "--- [2/5] Ringkasan Build ---" -ForegroundColor White
Write-Host ""
Write-Host "  Target        : Web (PWA)" -ForegroundColor Gray
Write-Host "  API_BASE_URL  : $ApiUrl" -ForegroundColor Gray

$clientIdDisplay = if ($GoogleClientId -ne "") {
    $GoogleClientId.Substring(0, [Math]::Min(20, $GoogleClientId.Length)) + "..."
} else { "(kosong -- login Google dinonaktifkan)" }
Write-Host "  Google ID     : $clientIdDisplay" -ForegroundColor Gray

$secretDisplay = if ($GoogleSecret -ne "") { "GOCSPX-****" } else { "(kosong)" }
Write-Host "  Google Secret : $secretDisplay" -ForegroundColor Gray
Write-Host "  Output        : erp_flutter\build\web" -ForegroundColor Gray
Write-Host ""

# ==============================================================================
# 4. Jalankan flutter build web
# ==============================================================================
Write-Host "--- [3/5] Flutter Build Web ---" -ForegroundColor White
Write-Host ""

Set-Location $FlutterDir

$dartDefines = @(
    "--dart-define=API_BASE_URL=$ApiUrl"
)

if ($GoogleClientId -ne "") {
    $dartDefines += "--dart-define=GOOGLE_OAUTH_DESKTOP_CLIENT_ID=$GoogleClientId"
}
if ($GoogleSecret -ne "") {
    $dartDefines += "--dart-define=GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET=$GoogleSecret"
}

$buildArgs = @("build", "web", "--release", "--web-renderer", "canvaskit") + $dartDefines

Write-Host "  Menjalankan: flutter $($buildArgs -join ' ')" -ForegroundColor Gray
Write-Host ""

& flutter @buildArgs

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "  [ERR] Build gagal. Periksa output di atas." -ForegroundColor Red
    Set-Location $Root
    exit 1
}

Write-Host ""
Write-Host "  [OK ] Build selesai." -ForegroundColor Green
Set-Location $Root

# ==============================================================================
# 5. Salin ke folder vercel-deploy + buat vercel.json
# ==============================================================================
Write-Host ""
Write-Host "--- [4/5] Siapkan folder Vercel ---" -ForegroundColor White
Write-Host ""

if (Test-Path $VercelDir) {
    Remove-Item $VercelDir -Recurse -Force
}
Copy-Item $WebOut $VercelDir -Recurse

# Buat vercel.json untuk SPA routing (Flutter web butuh semua path → index.html)
$vercelJson = @{
    version = 2
    routes  = @(
        @{
            src    = "^/(?!.*\\.(?:js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|json|map)$).*"
            dest   = "/index.html"
        }
    )
} | ConvertTo-Json -Depth 5

$vercelJsonPath = Join-Path $VercelDir "vercel.json"
[System.IO.File]::WriteAllText($vercelJsonPath, $vercelJson, [System.Text.Encoding]::UTF8)

Write-Host "  [OK ] vercel-deploy\ siap ($((Get-ChildItem $VercelDir -Recurse -File).Count) file)" -ForegroundColor Green

# ==============================================================================
# 6. Instruksi deploy
# ==============================================================================
Write-Host ""
Write-Host "--- [5/5] Cara Deploy ke Vercel ---" -ForegroundColor White
Write-Host ""
Write-Host "  Opsi A -- Vercel CLI (tercepat):" -ForegroundColor Cyan
Write-Host "    npm i -g vercel" -ForegroundColor Gray
Write-Host "    cd vercel-deploy" -ForegroundColor Gray
Write-Host "    vercel --prod" -ForegroundColor Gray
Write-Host ""
Write-Host "  Opsi B -- Vercel Dashboard (tanpa CLI):" -ForegroundColor Cyan
Write-Host "    1. Buka https://vercel.com/new" -ForegroundColor Gray
Write-Host "    2. Pilih 'Deploy from folder'" -ForegroundColor Gray
Write-Host "    3. Upload seluruh isi folder: vercel-deploy\" -ForegroundColor Gray
Write-Host ""
Write-Host "  Opsi C -- Netlify Drop:" -ForegroundColor Cyan
Write-Host "    1. Buka https://app.netlify.com/drop" -ForegroundColor Gray
Write-Host "    2. Drag & drop folder: vercel-deploy\" -ForegroundColor Gray
Write-Host ""
Write-Host "================================================" -ForegroundColor DarkGreen
Write-Host "  Build selesai!  Output: vercel-deploy\" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor DarkGreen
Write-Host ""
