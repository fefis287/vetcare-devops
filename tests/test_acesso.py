"""Login e controle de acesso por perfil."""

from conftest import entrar


def test_pagina_de_login_abre(cliente):
    assert cliente.get("/login").status_code == 200


def test_rota_protegida_sem_login_volta_para_o_login(cliente):
    resposta = cliente.get("/")
    assert resposta.status_code == 302
    assert "/login" in resposta.headers["Location"]


def test_admin_entra_e_ve_o_painel(cliente):
    resposta = entrar(cliente, "admin@vetcare.vet")
    assert resposta.status_code == 302
    assert cliente.get("/").status_code == 200


def test_senha_errada_nao_entra(cliente):
    resposta = entrar(cliente, "admin@vetcare.vet", "senha-errada")
    assert resposta.status_code == 200
    assert "não conferem" in resposta.get_data(as_text=True)


def test_recepcao_nao_acessa_prontuario(cliente):
    entrar(cliente, "recepcao@vetcare.vet")
    assert cliente.get("/prontuarios").status_code == 403


def test_veterinario_nao_acessa_usuarios(cliente):
    entrar(cliente, "helena@vetcare.vet")
    assert cliente.get("/admin/usuarios").status_code == 403
