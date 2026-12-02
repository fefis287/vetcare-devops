# Contêineres locais com Docker Compose (Figura 4)
. "$PSScriptRoot\_comum.ps1"
Passo 'docker compose up -d --build 2>&1 | Select-Object -Last 8'
Start-Sleep -Seconds 20
Clear-Host
Passo 'docker image ls vetcare'
Passo 'docker compose ps'
Passo 'docker compose logs app --no-log-prefix | Select-Object -Last 4'
Start-Process "http://localhost:8000"
