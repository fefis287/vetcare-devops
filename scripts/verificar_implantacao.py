"""Verificação pós-implantação do VetCare.

Roda DENTRO do contêiner que acabou de ser publicado (o pipeline usa
"kubectl exec"), por isso não depende de nada instalado na máquina do runner.

    python scripts/verificar_implantacao.py --ambiente homologacao \
        --versao hml-abc1234-7 --nivel completo

Níveis:
  basico   -> saúde, banco, ambiente, versão publicada e página de login
  completo -> o básico + login com as contas de demonstração e as regras
              de permissão por perfil (usado na homologação)
"""

import argparse
import http.cookiejar
import json
import sys
import urllib.error
import urllib.parse
import urllib.request

BASE = "http://127.0.0.1:8000"
falhas = []


def conferir(descricao, condicao):
    print(f"  [{'OK' if condicao else 'FALHOU'}] {descricao}")
    if not condicao:
        falhas.append(descricao)


def novo_navegador():
    return urllib.request.build_opener(
        urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar())
    )


def abrir(navegador, caminho, dados=None):
    corpo = urllib.parse.urlencode(dados).encode() if dados else None
    try:
        resposta = navegador.open(BASE + caminho, data=corpo, timeout=5)
        return resposta.status, resposta.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as erro:
        return erro.code, ""


def verificacao_basica(ambiente, versao):
    print("Verificação básica")
    navegador = novo_navegador()
    codigo, corpo = abrir(navegador, "/saude/pronto")
    saude = json.loads(corpo) if codigo == 200 else {}
    conferir("aplicação pronta (/saude/pronto devolve 200)", codigo == 200)
    conferir("conexão com o PostgreSQL", saude.get("banco") == "ok")
    conferir(f"ambiente informado = {ambiente}", saude.get("ambiente") == ambiente)
    conferir(f"versão em execução = {versao}", saude.get("versao") == versao)
    codigo, _ = abrir(navegador, "/login")
    conferir("página de login abre", codigo == 200)


def verificacao_completa():
    print("Verificação funcional (contas de demonstração)")
    admin = novo_navegador()
    codigo, corpo = abrir(admin, "/login", {"email": "admin@vetcare.vet", "senha": "123456"})
    conferir("administrador consegue entrar", codigo == 200 and "Olá" in corpo)
    for caminho in ("/agenda", "/tutores", "/animais", "/prontuarios", "/pagamentos"):
        codigo, _ = abrir(admin, caminho)
        conferir(f"administrador abre {caminho}", codigo == 200)

    recepcao = novo_navegador()
    abrir(recepcao, "/login", {"email": "recepcao@vetcare.vet", "senha": "123456"})
    codigo, _ = abrir(recepcao, "/prontuarios")
    conferir("recepção é barrada no prontuário (403)", codigo == 403)

    veterinaria = novo_navegador()
    abrir(veterinaria, "/login", {"email": "helena@vetcare.vet", "senha": "123456"})
    codigo, _ = abrir(veterinaria, "/admin/usuarios")
    conferir("veterinária é barrada na gestão de usuários (403)", codigo == 403)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ambiente", required=True)
    parser.add_argument("--versao", required=True)
    parser.add_argument("--nivel", choices=["basico", "completo"], default="basico")
    args = parser.parse_args()

    verificacao_basica(args.ambiente, args.versao)
    if args.nivel == "completo":
        verificacao_completa()

    if falhas:
        print(f"\n{len(falhas)} verificação(ões) falharam.")
        sys.exit(1)
    print("\nTodas as verificações passaram.")


if __name__ == "__main__":
    main()
