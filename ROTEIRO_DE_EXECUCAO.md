# Roteiro de execução da esteira VetCare

Passo a passo para montar e executar tudo no computador do grupo e tirar os
prints do relatório. O número da figura de cada print está indicado como
**[Figura N]**, na mesma numeração do relatório.

Os comandos foram escritos para o **Git Bash** (Windows) ou terminal do
Linux/macOS. Troque `SEU-USUARIO` pelo seu usuário do GitHub.

---

## 0. Pré-requisitos

| Ferramenta | Como instalar (Windows) | Conferir |
| --- | --- | --- |
| Git (com Git Bash) | https://git-scm.com | `git --version` |
| Docker Desktop | https://www.docker.com/products/docker-desktop | `docker version` |
| Helm | `winget install Helm.Helm` | `helm version` |
| GitHub CLI (opcional, ajuda nos PRs) | `winget install GitHub.cli` | `gh --version` |
| Python 3.12 (para rodar os testes localmente) | https://python.org | `python --version` |

O `kubectl` já vem com o Docker Desktop.

---

## 1. Testes e contêiner local

```bash
cd vetcare
python -m pip install -r requirements-dev.txt
ruff check .
pytest -v                      # [Figura 3] 13 testes passando
docker compose up -d --build
docker compose ps              # [Figura 4] app e banco "healthy"
```

Abra http://localhost:8000 e entre com `admin@vetcare.vet` / `123456`.
**[Figura 5]** tela com a faixa "Ambiente de Local".

Depois: `docker compose down -v`.

---

## 2. Cluster Kubernetes e Traefik

1. Docker Desktop → Settings → Kubernetes → **Enable Kubernetes** → Apply.
   Espere o ícone do Kubernetes ficar verde.
2. No terminal:

```bash
kubectl config use-context docker-desktop
kubectl get nodes              # [Figura 6] nó "Ready"

helm upgrade --install traefik traefik \
  --repo https://traefik.github.io/charts \
  --namespace traefik --create-namespace
kubectl get svc -n traefik     # [Figura 7] EXTERNAL-IP = localhost, portas 80/443
```

> Se a porta 80 já estiver ocupada no computador (IIS, Skype, outro
> servidor), libere-a antes de instalar o Traefik.

---

## 3. Repositório no GitHub

1. Crie no site um repositório **público** chamado `vetcare-devops`, vazio.
2. Envie o código **sem** a pasta `.github` primeiro (os pipelines entram
   depois, pelo mesmo caminho de qualquer alteração):

```bash
mv .github ../github-temp
git init -b main
git add .
git commit -m "chore: VetCare com Docker e chart Helm"
git remote add origin https://github.com/SEU-USUARIO/vetcare-devops.git
git push -u origin main
git switch -c preproducao     && git push -u origin preproducao
git switch -c homologacao     && git push -u origin homologacao
git switch -c desenvolvimento && git push -u origin desenvolvimento
mv ../github-temp .github
```

---

## 4. Configurações do repositório (no site do GitHub)

### 4.1 Environments — Settings → Environments → New environment

Crie os quatro: `desenvolvimento`, `homologacao`, `preproducao`, `producao`.
Em cada um, em **Deployment branches and tags**, escolha *Selected branches*
e adicione só a branch do ambiente (`desenvolvimento`, `homologacao`,
`preproducao` e `main`, respectivamente).

No `producao`, marque também **Required reviewers** e adicione você (ou um
colega do grupo). **[Figura 9]**

### 4.2 Actions — Settings → Actions → General

Em *Fork pull request workflows from outside collaborators*, escolha
**Require approval for all outside collaborators**. Isso impede que alguém
de fora rode código no runner do computador do grupo.

### 4.3 Runner self-hosted — Settings → Actions → Runners → New self-hosted runner

Escolha o sistema do computador e siga os comandos que o GitHub mostra. Na
etapa `config`, quando perguntar por labels adicionais, digite **vetcare**.
No fim, rode `run.cmd` (Windows) ou `./run.sh` e deixe a janela aberta.
**[Figura 10]** runner "Idle".

No Windows, o runner usa o Git Bash: confira que `C:\Program Files\Git\bin`
está no PATH (Configurações → Variáveis de ambiente) e que `helm` e
`kubectl` respondem nesse mesmo terminal.

---

## 5. Primeiro pipeline: desenvolvimento

```bash
git switch desenvolvimento
git add .github
git commit -m "ci: pipelines por ambiente com GitHub Actions"
git push
```

Abra a aba **Actions**. O "Pipeline · Desenvolvimento" vai rodar.

**Atenção na primeira vez:** a imagem nasce **privada** no GHCR e o cluster
não consegue baixá-la. Se o job "Implantar" falhar com `ImagePullBackOff`:
perfil → Packages → `vetcare` → Package settings → **Change visibility →
Public**. Depois, na execução que falhou, clique em **Re-run failed jobs**.

**[Figura 12]** grafo do pipeline concluído.
Abra http://dev.vetcare.127.0.0.1.nip.io → **[Figura 13]** faixa azul
"Ambiente de Desenvolvimento · versão dev-xxxxxxx-N".

> Se o endereço `*.nip.io` não abrir (alguns roteadores bloqueiam), adicione
> ao arquivo `C:\Windows\System32\drivers\etc\hosts` (como administrador):
> `127.0.0.1 dev.vetcare.127.0.0.1.nip.io hml.vetcare.127.0.0.1.nip.io pre.vetcare.127.0.0.1.nip.io vetcare.127.0.0.1.nip.io`

---

## 6. Proteção das branches — Settings → Rules → Rulesets → New branch ruleset

- Nome: `promocao-por-pr`; Enforcement: **Active**; sem bypass.
- Target branches: `homologacao`, `preproducao` e `main` (Include by pattern).
- Marque: **Restrict deletions**, **Require a pull request before merging**
  (0 aprovações), **Require status checks to pass** → adicione
  `Ordem de promoção` e `Testes`, **Block force pushes**.

**[Figura 8]** tela do ruleset.

Teste:

```bash
git switch main && git pull
git commit --allow-empty -m "teste: push direto"
git push                        # [Figura 11] recusado pelo GitHub
git reset --hard origin/main
```

---

## 7. Promoções

```bash
gh pr create --base homologacao --head desenvolvimento --title "Promoção: desenvolvimento → homologação" --body "Primeira promoção"
```

**[Figura 14]** PR com "Ordem de promoção" e "Testes" verdes. Aceite (Merge).
O "Pipeline · Homologação" roda. **[Figura 16]** log do passo
"Verificação pós-implantação (completo)" com todos os `[OK]`.

Teste da ordem: abra um PR **errado**, de `desenvolvimento` direto para
`main`. **[Figura 15]** "Ordem de promoção" falha e o merge fica bloqueado.
Feche esse PR sem aceitar.

```bash
gh pr create --base preproducao --head homologacao --title "Promoção: homologação → pré-produção" --body "Validado em homologação"
```

Aceite. **[Figura 17]** pipeline de pré-produção com o passo do Trivy.

```bash
gh pr create --base main --head preproducao --title "Promoção: pré-produção → produção" --body "Liberação da versão"
```

Aceite. O pipeline para em **Waiting**. **[Figura 18]** botão
"Review deployments" → marque `producao` → **Approve and deploy**.
**[Figura 19]** pipeline concluído e a release `v1.0.N` em *Releases*.

Abra http://vetcare.127.0.0.1.nip.io → **[Figura 20]** sem faixa e sem a
lista de contas de teste. A senha do admin de produção é sorteada:

```bash
kubectl get secret vetcare-prd-segredos -n vetcare-prd -o jsonpath="{.data.senha-admin}" | base64 -d
```

---

## 8. Evidências finais

```bash
helm list -A                                      # [Figura 21]
kubectl get pods -A -l app.kubernetes.io/name=vetcare
```

**[Figura 22]** página inicial do repositório, quadro *Deployments* (ou
`/deployments`) com os quatro ambientes.

Atualização e volta de versão (rollback):

1. Mude um texto visível (ex.: o título do painel em `templates/painel.html`),
   faça commit e push na `desenvolvimento`. Só o ambiente de desenvolvimento
   muda; homologação continua na versão anterior.
2. Volte uma versão em desenvolvimento:

```bash
helm history vetcare-dev -n vetcare-dev
helm rollback vetcare-dev -n vetcare-dev           # volta para a revisão anterior
helm history vetcare-dev -n vetcare-dev            # [Figura 23]
```

---

## Problemas comuns

| Sintoma | Causa provável | Solução |
| --- | --- | --- |
| Job "Implantar" fica em *Queued* | runner desligado ou sem a label `vetcare` | rode `run.cmd` / confira a label |
| `ImagePullBackOff` | pacote do GHCR privado | torne o pacote público (passo 5) |
| `bash: command not found` no runner Windows | Git Bash fora do PATH | adicione `C:\Program Files\Git\bin` ao PATH e reinicie o runner |
| `exceeded quota` | cota do namespace pequena | aumente `cota` em `deploy/ambientes/<ambiente>.yaml` |
| Endereço `.nip.io` não abre | DNS do roteador bloqueia | use o arquivo hosts (passo 5) |
