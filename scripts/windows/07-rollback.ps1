# Volta de versão do ambiente de desenvolvimento (Figura 23)
. "$PSScriptRoot\_comum.ps1"
Clear-Host
Passo 'helm history vetcare-dev -n vetcare-dev'
Passo 'helm rollback vetcare-dev -n vetcare-dev --wait'
Passo 'helm history vetcare-dev -n vetcare-dev'
