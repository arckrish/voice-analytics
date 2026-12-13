# Containerização

[Voltar ao README](../README.md)

## Contrato da imagem

- Base: `registry.access.redhat.com/ubi9/python-314:9.9-1796922603`.
- Nome: `voice-analytics:5.2`; WORKDIR e HOME herdados da UBI9. Não redefinir WORKDIR.
- Python 3.11 em `/opt/app-root/venv-311`; MFA em `/opt/conda/envs/voice-mfa` com Python 3.14.
- Primeiro comando DNF: atualização de segurança. Execução final não root (1001), com teste adicional de UID arbitrário.
- Porta 8501, dados `/data/voice-analytics`, cache `/data/cache`, MFA `/opt/app-root/mfa`.

## Dockerfile: blocos de referência

Os blocos a seguir descrevem a configuração acordada; não substituem automaticamente o Dockerfile que já está funcionando no seu repositório. Não foi realizado build desta composição na preparação da documentação.

```dockerfile
FROM registry.access.redhat.com/ubi9/python-314:9.9-1796922603
LABEL name="voice-analytics" version="5.2"
ARG MFA_VERSION=3.3.10
ARG MFA_PYTHON_VERSION=3.14
ARG ESPEAK_NG_VERSION=1.52.0
ARG MINIFORGE_VERSION=latest
USER 0
RUN dnf upgrade --security -y && dnf clean all
RUN dnf install -y python3.11 python3.11-pip python3.11-devel \
    gcc gcc-c++ make cmake libsndfile libgomp ca-certificates \
    tar gzip bzip2 findutils shadow-utils curl \
    && dnf clean all && rm -rf /var/cache/dnf
```

O eSpeak NG não está disponível nos repositórios UBI9 habilitados no build relatado. A alternativa escolhida foi compilar a versão 1.52.0, sem EPEL. Exemplo de bloco (validar opções CMake e dependências contra a versão efetivamente usada):

```dockerfile
RUN mkdir -p /tmp/espeak-ng \
    && curl -fsSL "https://github.com/espeak-ng/espeak-ng/archive/refs/tags/${ESPEAK_NG_VERSION}.tar.gz" -o /tmp/espeak-ng.tar.gz \
    && tar -xzf /tmp/espeak-ng.tar.gz -C /tmp/espeak-ng --strip-components=1 \
    && cmake -S /tmp/espeak-ng -B /tmp/espeak-ng/build \
       -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr \
       -DUSE_LIBPCAUDIO=OFF -DUSE_LIBSONIC=OFF \
    && cmake --build /tmp/espeak-ng/build --parallel 2 \
    && cmake --install /tmp/espeak-ng/build \
    && ldconfig && espeak-ng --version \
    && espeak-ng -q --ipa -v pt-br dificuldades \
    && rm -rf /tmp/espeak-ng /tmp/espeak-ng.tar.gz
```

Para produção, fixe o checksum do tarball e valide a saída fonética. O aplicativo não precisa de reprodução de áudio no servidor.

```dockerfile
ENV VIRTUAL_ENV=/opt/app-root/venv-311
RUN /usr/bin/python3.11 -m venv ${VIRTUAL_ENV}
ENV PATH="${VIRTUAL_ENV}/bin:${PATH}"
COPY requirements.txt .
RUN python -m pip install -r requirements.txt && python -m pip check
ENV CONDA_HOME=/opt/conda MFA_ROOT_DIR=/opt/app-root/mfa
RUN if [ "${MINIFORGE_VERSION}" = latest ]; then \
      URL=https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh; \
    else \
      URL="https://github.com/conda-forge/miniforge/releases/download/${MINIFORGE_VERSION}/Miniforge3-Linux-x86_64.sh"; \
    fi \
    && curl -fsSL "$URL" -o /tmp/miniforge.sh \
    && bash /tmp/miniforge.sh -b -p "$CONDA_HOME" \
    && rm -f /tmp/miniforge.sh
RUN ${CONDA_HOME}/bin/conda create -y -n voice-mfa \
    --override-channels -c conda-forge --strict-channel-priority \
    "python=${MFA_PYTHON_VERSION}" "montreal-forced-aligner=${MFA_VERSION}" \
    && ${CONDA_HOME}/bin/conda clean --all -y
```

Não é necessário `source activate` entre instruções RUN: `ENV PATH` persiste, e `conda run` seleciona o ambiente MFA por processo. Não atualizar pip/setuptools/wheel sem necessidade. `latest` é conveniência de desenvolvimento; fixe a versão e checksum do Miniforge para builds homologados.

```dockerfile
ENV LEIA_AI_PYTHON=/opt/app-root/venv-311/bin/python \
    LEIA_MFA=/opt/app-root/src/run-mfa.sh \
    LEIA_MFA_DICTIONARY=portuguese_brazil_mfa \
    LEIA_MFA_MODEL=portuguese_mfa \
    LEIA_MFA_G2P_MODEL=portuguese_brazil_mfa \
    LEIA_DATA_DIR=/data/voice-analytics \
    LEIA_TIMEZONE=America/Maceio LEIA_DEFAULT_LANGUAGE=pt-BR LEIA_AUTH_MODE=local \
    XDG_CACHE_HOME=/data/cache HF_HOME=/data/cache/huggingface \
    TORCH_HOME=/data/cache/torch MPLCONFIGDIR=/data/cache/matplotlib \
    PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 PIP_NO_CACHE_DIR=1 \
    STREAMLIT_SERVER_ADDRESS=0.0.0.0 STREAMLIT_SERVER_PORT=8501 \
    STREAMLIT_SERVER_HEADLESS=true STREAMLIT_BROWSER_GATHER_USAGE_STATS=false
COPY --chown=1001:0 . .
RUN chmod +x run-mfa.sh \
    && mkdir -p "$MFA_ROOT_DIR" /data/voice-analytics /data/cache \
    && chown -R 1001:0 "$MFA_ROOT_DIR" /data \
    && chmod -R g=u "$MFA_ROOT_DIR" /data \
    && chmod -R a+rX "$VIRTUAL_ENV" "$CONDA_HOME"
USER 1001
RUN ./run-mfa.sh model download acoustic portuguese_mfa \
    && ./run-mfa.sh model download dictionary portuguese_brazil_mfa \
    && ./run-mfa.sh model download g2p portuguese_brazil_mfa
RUN python -c 'import sys; assert sys.version_info[:2] == (3,11)' \
    && ./run-mfa.sh version && espeak-ng --version
EXPOSE 8501
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8501/_stcore/health || exit 1
ENTRYPOINT ["/opt/app-root/venv-311/bin/python", "-m", "streamlit", "run"]
CMD ["app_product.py"]
```

O grupo 0 precisa de acesso de escrita nos diretórios de runtime. Arquivos de modelos criados depois do `chmod` podem exigir ajuste adicional após o download; valide com UID arbitrário. Volumes montados substituem as permissões do diretório da imagem. Evite tornar toda a aplicação gravável sem necessidade.

## Wrapper do MFA

Arquivo `run-mfa.sh` na raiz, se ainda não existir:

```bash
#!/usr/bin/env bash
set -euo pipefail
CONDA_HOME="${CONDA_HOME:-/opt/conda}"
MFA_ENV="${MFA_ENV:-voice-mfa}"
exec "${CONDA_HOME}/bin/conda" run --no-capture-output -n "${MFA_ENV}" mfa "$@"
```

## Contexto de build

Exclua `.git`, `.venv*`, `__pycache__`, `.env`, `.env.*` (exceto exemplo), `.streamlit/secrets.toml`, `.leia-data/`, `.leia-debug/`, `results/`, `outputs/`, bancos SQLite, gravações, caches, modelos locais e arquivos compactados no `.dockerignore`. Revise exceções para recursos realmente necessários à aplicação; não envie dados de estudantes ao contexto de build.

## Build e execução

```bash
podman build -t voice-analytics:5.2 -f Dockerfile .
podman volume create voice-analytics-data
podman volume create voice-analytics-cache
podman run -d --name voice-analytics -p 127.0.0.1:8501:8501 \
  -v voice-analytics-data:/data/voice-analytics:Z,U \
  -v voice-analytics-cache:/data/cache:Z,U voice-analytics:5.2
podman logs -f voice-analytics
curl -fsS http://localhost:8501/_stcore/health
```

`:Z` é relabel SELinux privado e `:U` ajusta propriedade do volume (pode alterar recursivamente arquivos; não use indiscriminadamente em diretórios pessoais). Em Docker, retire opções específicas do Podman conforme a plataforma. Use backup antes de montar dados existentes. Para executar comandos de diagnóstico sem iniciar Streamlit, use `podman run --rm --entrypoint /bin/bash voice-analytics:5.2 -c 'python --version'`.

## Modelos e persistência

MFA: download no build. Whisper: download sob demanda e cache persistente. Silero VAD e DeepFilterNet: carregamento conforme biblioteca; confirme localização efetiva dos caches. Não monte volume vazio sobre os modelos MFA já incorporados. Para operação offline, prepare e teste todos os modelos antecipadamente.

Para recriar sem perder dados: `podman stop voice-analytics`, `podman rm voice-analytics` e repita o comando run com os mesmos volumes. Não remova os volumes. Para backup, pare a aplicação e copie o diretório completo de dados (banco e WAVs juntos).

## OpenShift (referência futura)

Publique a imagem em registry autorizado. Use Deployment com uma réplica inicial, Service 8501, PVC para dados e opcionalmente PVC para cache. Configure startup/readiness/liveness HTTP em `/_stcore/health`; esse endpoint indica servidor ativo, não valida a inferência. Não fixe UID no manifest se a SCC atribuir UID arbitrário. Teste permissões dos PVCs e do MFA; não use SCC privilegiada para contornar problemas. SQLite não é uma estratégia de escala horizontal compartilhada sem avaliação de concorrência.

Route de referência (Service deve expor porta 8501):

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: voice-analytics
spec:
  to:
    kind: Service
    name: voice-analytics
  port:
    targetPort: 8501
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

TLS deve ser confiável pelo navegador. Edge termina TLS no router; o tráfego interno permanece HTTP. Para requisitos de criptografia interna, avalie reencrypt. O modo local não deve ser publicado para usuários reais antes da implementação de autenticação e autorização. Consulte [segurança](security.md).
