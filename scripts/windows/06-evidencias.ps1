# Situação final dos quatro ambientes (Figura 21)
. "$PSScriptRoot\_comum.ps1"
Clear-Host
Passo 'helm list -A'
Passo 'kubectl get pods -A -l app.kubernetes.io/name=vetcare'
