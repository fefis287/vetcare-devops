"""Rotas de saúde usadas pelas probes do Kubernetes e pelos pipelines."""


def test_vivo_responde_sem_consultar_banco(cliente):
    resposta = cliente.get("/saude/vivo")
    assert resposta.status_code == 200
    assert resposta.get_json() == {"status": "ok"}


def test_pronto_informa_banco_ambiente_e_versao(fabrica):
    cliente = fabrica(ambiente="homologacao").test_client()
    resposta = cliente.get("/saude/pronto")
    assert resposta.status_code == 200
    corpo = resposta.get_json()
    assert corpo["banco"] == "ok"
    assert corpo["ambiente"] == "homologacao"
    assert corpo["versao"] == "teste"
