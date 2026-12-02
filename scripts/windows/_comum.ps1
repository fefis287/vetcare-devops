# Funções comuns dos scripts de Windows: mostram o comando antes de executar,
# para que a saída sirva de evidência no relatório.
$ErrorActionPreference = "Continue"
$Host.UI.RawUI.WindowTitle = "VetCare DevOps"
$env:Path = "C:\Program Files\Docker\Docker\resources\bin;C:\Program Files\Git\bin;" +
  [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
  [Environment]::GetEnvironmentVariable("Path", "User")
Set-Location (Resolve-Path "$PSScriptRoot\..\..")

function Passo([string]$comando) {
  Write-Host ""
  Write-Host "PS> $comando" -ForegroundColor Green
  Invoke-Expression $comando
}
