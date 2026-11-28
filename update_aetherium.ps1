param(
    [string]$InstanceDir = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ManifestUrl = "https://raw.githubusercontent.com/erielcosta2011-cmyk/aetherium-eclipse-of-realms/main/manifest.json"
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "  Aetherium: Eclipse of Realms - Auto Updater  " -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "Verificando atualizacoes no GitHub..."

$manifest = Invoke-RestMethod -Uri $ManifestUrl -UseBasicParsing
Write-Host "Versao disponivel: $($manifest.version)" -ForegroundColor Green

$updated = 0
$skipped = 0

foreach ($f in $manifest.files) {
    $localPath = Join-Path $InstanceDir ($f.path -replace '/', '\')
    $localDir = Split-Path $localPath -Parent
    if (-not (Test-Path $localDir)) {
        New-Item -ItemType Directory -Path $localDir -Force | Out-Null
    }

    $needsDownload = $true
    if (Test-Path $localPath) {
        $localHash = (Get-FileHash $localPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($localHash -eq $f.sha256) {
            $needsDownload = $false
        }
    }

    if ($needsDownload) {
        Write-Host " [BAIXANDO] $($f.path)..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri $f.url -OutFile $localPath -UseBasicParsing
        $newHash = (Get-FileHash $localPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($newHash -ne $f.sha256) {
            throw "Falha de integridade SHA256 em $($f.path)!"
        }
        $updated++
    } else {
        Write-Host " [OK] $($f.path)" -ForegroundColor DarkGray
        $skipped++
    }
}

Write-Host ""
if ($updated -eq 0) {
    Write-Host "Seu modpack ja esta 100% atualizado (v$($manifest.version))!" -ForegroundColor Green
} else {
    Write-Host "Atualizacao concluida para v$($manifest.version)! ($updated arquivo(s) atualizado(s), $skipped ja estavam em dia.)" -ForegroundColor Green
}