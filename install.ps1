#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

function Write-Step($msg) { Write-Host "  -> $msg" -ForegroundColor Cyan }
function Write-OK($msg)   { Write-Host "  OK: $msg" -ForegroundColor Green }
function Write-Fail($msg) { Write-Host "  EROARE: $msg" -ForegroundColor Red }

Clear-Host
Write-Host ""
Write-Host "===============================================" -ForegroundColor Yellow
Write-Host "   BibleWiki.brave - Installer Universal v1   " -ForegroundColor Yellow
Write-Host "===============================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Acest script configureaza Chrome sa afiseze:" -ForegroundColor White
Write-Host "   https://biblewiki.brave  in URL bar" -ForegroundColor Cyan
Write-Host ""

# --- Pas 1: Descarca si instaleaza certificatul CA ---
Write-Step "Descarcand certificatul BibleWiki CA..."
$caUrl  = "https://danielpetrupascu-cell.github.io/biblewiki-ca.crt"
$caPath = "$env:TEMP\biblewiki-ca.crt"
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    (New-Object System.Net.WebClient).DownloadFile($caUrl, $caPath)
    Write-OK "Certificat descarcat."
} catch {
    Write-Fail "Nu s-a putut descarca certificatul: $_"
    Read-Host "Apasa Enter pentru iesire"
    exit 1
}

Write-Step "Instaland certificatul in Windows Trust Store (Root)..."
try {
    $cert  = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($caPath)
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store("Root", "LocalMachine")
    $store.Open("ReadWrite")
    $exists = $store.Certificates | Where-Object { $_.Thumbprint -eq $cert.Thumbprint }
    if (-not $exists) {
        $store.Add($cert)
        Write-OK "Certificat instalat (thumbprint: $($cert.Thumbprint.Substring(0,16))...)"
    } else {
        Write-OK "Certificatul este deja instalat, se omite."
    }
    $store.Close()
} catch {
    Write-Fail "Eroare la instalarea certificatului: $_"
    Read-Host "Apasa Enter pentru iesire"
    exit 1
}

# --- Pas 2: Adauga intrare in hosts file ---
Write-Step "Adaugand biblewiki.brave in hosts file..."
$hostsPath = "C:\Windows\System32\drivers\etc\hosts"
$serverIP  = "46.225.215.151"
$domain    = "biblewiki.brave"
$entry     = "$serverIP`t$domain`t# BibleWiki"
try {
    $content = [System.IO.File]::ReadAllText($hostsPath)
    if ($content -match "biblewiki\.brave") {
        Write-OK "biblewiki.brave deja in hosts file, se omite."
    } else {
        $newContent = $content.TrimEnd() + "`r`n$entry`r`n"
        [System.IO.File]::WriteAllText($hostsPath, $newContent, [System.Text.Encoding]::ASCII)
        Write-OK "Adaugat: $entry"
    }
} catch {
    Write-Fail "Nu s-a putut edita hosts file: $_"
    Write-Host "  Adauga manual in C:\Windows\System32\drivers\etc\hosts:" -ForegroundColor Yellow
    Write-Host "  $entry" -ForegroundColor Yellow
}

# --- Pas 3: Curata cache DNS ---
Write-Step "Curatand cache DNS..."
& ipconfig /flushdns 2>$null | Out-Null
Write-OK "Cache DNS curatat."

# --- Gata! ---
Write-Host ""
Write-Host "===============================================" -ForegroundColor Green
Write-Host "   Instalare completa!                        " -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Green
Write-Host ""
Write-Host "Pasul urmator:" -ForegroundColor White
Write-Host "  1. Inchide TOATE ferestrele Chrome" -ForegroundColor Yellow
Write-Host "  2. Redeschide Chrome" -ForegroundColor Yellow
Write-Host "  3. Tasteaza in bara de adrese:  biblewiki.brave" -ForegroundColor Cyan
Write-Host ""
Write-Host "URL bar va afisa:  https://biblewiki.brave  [lacat verde]" -ForegroundColor Green
Write-Host ""

Read-Host "Apasa Enter pentru iesire"
