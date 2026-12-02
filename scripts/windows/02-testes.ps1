# Análise estática e testes automatizados (Figura 3)
. "$PSScriptRoot\_comum.ps1"
Clear-Host
Passo 'py -3.12 -m ruff check .'
Passo 'py -3.12 -m pytest -v -p no:cacheprovider'
