"""Configuração comum dos testes.

Cada teste recebe uma aplicação nova, com um banco SQLite temporário e os
mesmos dados de demonstração do seed.py. Nada encosta no vetcare.db de quem
está desenvolvendo nem no PostgreSQL dos ambientes.
"""

import os
import sys

import pytest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from app import criar_app  # noqa: E402
from extensions import db  # noqa: E402


@pytest.fixture
def fabrica(tmp_path):
    def _criar(ambiente="local", povoar_dados=True):
        app = criar_app({
            "TESTING": True,
            "SQLALCHEMY_DATABASE_URI": f"sqlite:///{tmp_path / 'teste.db'}",
            "AMBIENTE": ambiente,
            "VERSAO": "teste",
        })
        with app.app_context():
            db.create_all()
            if povoar_dados:
                from seed import povoar
                povoar()
        return app
    return _criar


@pytest.fixture
def cliente(fabrica):
    return fabrica().test_client()


def entrar(cliente, email, senha="123456"):
    return cliente.post("/login", data={"email": email, "senha": senha})
