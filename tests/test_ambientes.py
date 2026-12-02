"""A mesma aplicação se comporta conforme o ambiente informado."""

import pytest


@pytest.mark.parametrize("ambiente, texto", [
    ("desenvolvimento", "Ambiente de Desenvolvimento"),
    ("homologacao", "Ambiente de Homologação"),
    ("preproducao", "Ambiente de Pré-produção"),
])
def test_faixa_aparece_fora_da_producao(fabrica, ambiente, texto):
    html = fabrica(ambiente=ambiente).test_client().get("/login").get_data(as_text=True)
    assert texto in html


def test_producao_sem_faixa_e_sem_contas_de_teste(fabrica):
    html = fabrica(ambiente="producao").test_client().get("/login").get_data(as_text=True)
    assert "faixa-ambiente" not in html
    assert "contas-teste" not in html


def test_seed_minimo_cria_somente_o_admin(fabrica, monkeypatch):
    from extensions import db
    from models import Usuario
    from seed import povoar_minimo

    monkeypatch.setenv("VETCARE_ADMIN_SENHA", "Senha-Forte-123")
    app = fabrica(povoar_dados=False)
    with app.app_context():
        povoar_minimo()
        usuarios = db.session.query(Usuario).all()
        assert len(usuarios) == 1
        assert usuarios[0].conferir_senha("Senha-Forte-123")
