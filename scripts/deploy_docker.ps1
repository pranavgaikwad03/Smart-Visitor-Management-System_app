# Start VeriGo API + MySQL with Docker Compose (from repo root).
# Usage:
#   .\scripts\deploy_docker.ps1
#   .\scripts\deploy_docker.ps1 -Down

param([switch]$Down)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$envFile = Join-Path $root '.env'
$envExample = Join-Path $root '.env.example'
if (-not (Test-Path $envFile)) {
    if (Test-Path $envExample) {
        Copy-Item $envExample $envFile
        Write-Host "Created .env from .env.example — edit secrets before production." -ForegroundColor Yellow
    } else {
        throw "Missing .env and .env.example in repo root"
    }
}

if ($Down) {
    docker compose down
    exit 0
}

docker compose up -d --build
Write-Host ""
Write-Host "API:  http://localhost:8000" -ForegroundColor Green
Write-Host "Docs: http://localhost:8000/docs" -ForegroundColor Green
Write-Host "Logs: docker compose logs -f api" -ForegroundColor Cyan
