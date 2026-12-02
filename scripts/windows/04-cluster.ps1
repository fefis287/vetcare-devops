# Cluster Kubernetes do Docker Desktop e Traefik (Figuras 6 e 7)
. "$PSScriptRoot\_comum.ps1"
Passo 'docker compose down'
Clear-Host
Passo 'kubectl config use-context docker-desktop'
Passo 'kubectl get nodes -o wide'
Passo 'helm upgrade --install traefik traefik --repo https://traefik.github.io/charts --namespace traefik --create-namespace --wait'
Passo 'kubectl get svc -n traefik'
