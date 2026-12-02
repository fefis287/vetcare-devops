# Instala e registra o runner self-hosted do GitHub Actions (Figura 10).
# O token de registro é pedido pelo GitHub CLI (gh), sem passar pela tela.
. "$PSScriptRoot\_comum.ps1"
$repo = (git remote get-url origin) -replace '\.git$','' -replace '^https://github.com/',''
$pasta = "C:\actions-runner-vetcare"
if (-not (Test-Path "$pasta\config.cmd")) {
  New-Item -ItemType Directory -Force $pasta | Out-Null
  $versao = (Invoke-RestMethod https://api.github.com/repos/actions/runner/releases/latest).tag_name.TrimStart('v')
  Passo "Invoke-WebRequest https://github.com/actions/runner/releases/download/v$versao/actions-runner-win-x64-$versao.zip -OutFile $pasta\runner.zip"
  Expand-Archive "$pasta\runner.zip" -DestinationPath $pasta -Force
}
Set-Location $pasta
if (-not (Test-Path ".runner")) {
  $token = gh api -X POST "repos/$repo/actions/runners/registration-token" --jq .token
  Write-Host "PS> .\config.cmd --url https://github.com/$repo --token *** --labels vetcare --name $env:COMPUTERNAME --unattended" -ForegroundColor Green
  .\config.cmd --url "https://github.com/$repo" --token $token --labels vetcare --name $env:COMPUTERNAME --unattended --replace
}
Write-Host "`nIniciando o runner (deixe esta janela aberta)..." -ForegroundColor Cyan
.\run.cmd
