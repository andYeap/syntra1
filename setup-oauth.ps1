# setup-oauth.ps1 - Setup Google OAuth credentials
# Usage (langsung):    .\setup-oauth.ps1 -ClientId "xxx.apps.googleusercontent.com" -ClientSecret "GOCSPX-xxx"
# Usage (interaktif):  .\setup-oauth.ps1

param(
    [string] $ClientId     = "",
    [string] $ClientSecret = ""
)

$EnvFile = Join-Path $PSScriptRoot "erp-backend\.env"

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Setup Google OAuth Credentials" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $EnvFile)) {
    Write-Host "[ERR] File tidak ditemukan: $EnvFile" -ForegroundColor Red
    Write-Host "      Buat dulu dengan: copy erp-backend\.env.example erp-backend\.env" -ForegroundColor Yellow
    exit 1
}

# ==============================================================================
# 1. Client ID
# ==============================================================================
Write-Host "[ 1 ] Google OAuth Desktop Client ID" -ForegroundColor White
Write-Host "      Format: 123456789-abcdefghij.apps.googleusercontent.com" -ForegroundColor Gray
Write-Host ""

if ($ClientId -eq "") {
    $ClientId = Read-Host "  Paste Client ID"
}
$ClientId = $ClientId.Trim()

if (-not $ClientId.Contains("-")) {
    Write-Host ""
    Write-Host "  [ERR] Client ID tidak mengandung tanda '-'" -ForegroundColor Red
    Write-Host "        Format yang benar: 123456789-abcdefgh.apps.googleusercontent.com" -ForegroundColor Yellow
    Write-Host "        Gunakan tombol copy di Google Cloud Console, bukan select-drag." -ForegroundColor Yellow
    exit 1
}

if (-not $ClientId.EndsWith(".apps.googleusercontent.com")) {
    Write-Host ""
    Write-Host "  [ERR] Client ID harus diakhiri '.apps.googleusercontent.com'" -ForegroundColor Red
    exit 1
}

Write-Host "  [OK ] $($ClientId.Substring(0, [Math]::Min(30,$ClientId.Length)))..." -ForegroundColor Green
Write-Host ""

# ==============================================================================
# 2. Client Secret
# ==============================================================================
Write-Host "[ 2 ] Google OAuth Desktop Client Secret" -ForegroundColor White
Write-Host "      Format: GOCSPX-xxxxxxxxxxxxxxxxxxxxxxxx" -ForegroundColor Gray
Write-Host ""

if ($ClientSecret -eq "") {
    $ClientSecret = Read-Host "  Paste Client Secret"
}
$ClientSecret = $ClientSecret.Trim()

if (-not $ClientSecret.StartsWith("GOCSPX-")) {
    Write-Host ""
    Write-Host "  [ERR] Client Secret harus dimulai dengan 'GOCSPX-'" -ForegroundColor Red
    Write-Host "        Pastikan kamu salin Client Secret, bukan Client ID." -ForegroundColor Yellow
    exit 1
}

if ($ClientSecret.Length -lt 30) {
    Write-Host ""
    Write-Host "  [ERR] Client Secret terlalu pendek ($($ClientSecret.Length) karakter), kemungkinan terpotong." -ForegroundColor Red
    exit 1
}

$preview = $ClientSecret.Substring(0, 12) + "****"
Write-Host "  [OK ] $preview ($($ClientSecret.Length) karakter)" -ForegroundColor Green
Write-Host ""

# ==============================================================================
# 3. Tulis ke .env
# ==============================================================================
Write-Host "[ 3 ] Menulis ke erp-backend\.env ..." -ForegroundColor White
Write-Host ""

$lines    = [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)
$newLines = [System.Collections.Generic.List[string]]::new()

$doneClientIds = $false
$doneClientId  = $false
$doneSecret    = $false

foreach ($line in $lines) {
    $trimmed = $line.Trim()
    $eqPos   = $trimmed.IndexOf("=")

    if ($eqPos -gt 0) {
        $key = $trimmed.Substring(0, $eqPos).Trim()

        if ($key -eq "GOOGLE_CLIENT_IDS") {
            $newLines.Add("GOOGLE_CLIENT_IDS=$ClientId")
            $doneClientIds = $true
            continue
        }
        if ($key -eq "GOOGLE_OAUTH_DESKTOP_CLIENT_ID") {
            $newLines.Add("GOOGLE_OAUTH_DESKTOP_CLIENT_ID=$ClientId")
            $doneClientId = $true
            continue
        }
        if ($key -eq "GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET") {
            $newLines.Add("GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET=$ClientSecret")
            $doneSecret = $true
            continue
        }
    }

    $newLines.Add($line)
}

if (-not $doneClientIds)  { $newLines.Add("GOOGLE_CLIENT_IDS=$ClientId") }
if (-not $doneClientId)   { $newLines.Add("GOOGLE_OAUTH_DESKTOP_CLIENT_ID=$ClientId") }
if (-not $doneSecret)     { $newLines.Add("GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET=$ClientSecret") }

[System.IO.File]::WriteAllLines($EnvFile, $newLines, [System.Text.Encoding]::UTF8)

Write-Host "  [OK ] File berhasil ditulis." -ForegroundColor Green
Write-Host ""

# ==============================================================================
# 4. Verifikasi
# ==============================================================================
Write-Host "[ 4 ] Verifikasi ..." -ForegroundColor White
Write-Host ""

$verify = @{}
foreach ($rawLine in [System.IO.File]::ReadAllLines($EnvFile, [System.Text.Encoding]::UTF8)) {
    $l     = $rawLine.Trim()
    $eq    = $l.IndexOf("=")
    if ($eq -lt 1) { continue }
    $k     = $l.Substring(0, $eq).Trim()
    $v     = $l.Substring($eq + 1).Trim()
    $verify[$k] = $v
}

$allOk = $true
foreach ($k in @("GOOGLE_CLIENT_IDS","GOOGLE_OAUTH_DESKTOP_CLIENT_ID","GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET")) {
    if ($verify.ContainsKey($k) -and $verify[$k].Length -gt 0) {
        $prev = $verify[$k].Substring(0, [Math]::Min(20, $verify[$k].Length)) + "..."
        Write-Host ("  [OK ] {0,-45} {1}" -f $k, $prev) -ForegroundColor Green
    } else {
        Write-Host "  [ERR] $k kosong setelah ditulis!" -ForegroundColor Red
        $allOk = $false
    }
}

Write-Host ""

if ($allOk) {
    Write-Host "================================================" -ForegroundColor DarkGreen
    Write-Host "  Berhasil! Jalankan sekarang:" -ForegroundColor Green
    Write-Host ""
    Write-Host "    .\run.ps1" -ForegroundColor Cyan
    Write-Host "================================================" -ForegroundColor DarkGreen
} else {
    Write-Host "================================================" -ForegroundColor Red
    Write-Host "  Verifikasi gagal. Coba jalankan script lagi." -ForegroundColor Red
    Write-Host "================================================" -ForegroundColor Red
    exit 1
}

Write-Host ""
```

Sekarang kamu bisa jalankan dari terminal PowerShell milikmu sendiri dengan cara ini — **paste nilai langsung sebagai parameter, tidak perlu buka text editor sama sekali**:

```D:\Code\Syntra\setup-oauth.ps1#L1-3
# Ganti nilai di bawah dengan Client ID dan Secret dari Google Cloud Console
.\setup-oauth.ps1 `
  -ClientId "76572414748-rn4hr3jf6r8p7p7r35qr1u0qtl36sip8.apps.googleusercontent.com" `
  -ClientSecret "GOCSPX-pJWoWc23zPPgpIxxxxxxxxxx"
```

Atau mode interaktif (akan minta input satu per satu):

```D:\Code\Syntra\setup-oauth.ps1#L1-1
.\setup-oauth.ps1
```

Script akan:
1. Validasi format (ada `-` di Client ID, diawali `GOCSPX-` di Secret)
2. Tulis langsung ke `.env` dengan encoding UTF-8 yang benar
3. Verifikasi hasil baca ulang
4. Kalau semua `[OK]`, langsung jalankan `.\run.ps1`
