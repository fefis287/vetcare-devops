# Instala as ferramentas da esteira (Docker Desktop, Helm, GitHub CLI)
# e as dependências de teste do Python.
. "$PSScriptRoot\_comum.ps1"
Passo 'winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements'
Passo 'winget install -e --id Helm.Helm --accept-package-agreements --accept-source-agreements'
Passo 'winget install -e --id GitHub.cli --accept-package-agreements --accept-source-agreements'
Passo 'py -3.12 -m pip install -r requirements-dev.txt'
Write-Host "`nFerramentas instaladas. Abra o Docker Desktop e habilite o Kubernetes." -ForegroundColor Cyan
