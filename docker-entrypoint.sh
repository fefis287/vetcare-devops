#!/bin/sh
# Ponto de entrada do contêiner.
# No Docker Compose, SEED_NA_INICIALIZACAO=1 cria as tabelas e os dados de
# demonstração antes de subir o servidor. No Kubernetes isso fica a cargo de
# um Job separado, para que várias réplicas não tentem criar o banco ao
# mesmo tempo.
set -e

if [ "${SEED_NA_INICIALIZACAO:-0}" = "1" ]; then
  python seed.py
fi

exec "$@"
