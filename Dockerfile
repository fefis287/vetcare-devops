# syntax=docker/dockerfile:1
# ---------------------------------------------------------------------------
# Imagem do VetCare
#
# Construção em dois estágios:
#   1) "dependencias": compila as bibliotecas Python em pacotes (wheels);
#   2) "final": parte de uma imagem limpa, instala só os pacotes prontos e o
#      código. Ferramentas de compilação não vão para a imagem final.
# ---------------------------------------------------------------------------

FROM python:3.12-slim AS dependencias
WORKDIR /build
COPY requirements.txt .
RUN pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt


FROM python:3.12-slim AS final

# Etiqueta da versão, informada pelo pipeline no momento do build
ARG VERSAO=local

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VETCARE_VERSAO=${VERSAO} \
    PORTA=8000

LABEL org.opencontainers.image.title="VetCare" \
      org.opencontainers.image.description="Sistema de gestão para clínica veterinária" \
      org.opencontainers.image.version="${VERSAO}"

# Usuário sem privilégios: o processo da aplicação não roda como root
RUN groupadd --system vetcare && useradd --system --gid vetcare --home /app vetcare

WORKDIR /app
COPY --from=dependencias /wheels /wheels
RUN pip install --no-cache-dir /wheels/* && rm -rf /wheels

COPY --chown=vetcare:vetcare . .
RUN chmod +x docker-entrypoint.sh && chown vetcare:vetcare /app

USER vetcare
EXPOSE 8000

# O próprio Docker confere se a aplicação está respondendo
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request,sys; urllib.request.urlopen('http://127.0.0.1:8000/saude/vivo', timeout=2)" || exit 1

ENTRYPOINT ["./docker-entrypoint.sh"]
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "--access-logfile", "-", "app:app"]
