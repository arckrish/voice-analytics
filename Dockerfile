FROM registry.access.redhat.com/ubi9/python-314:9.9-1796922603

LABEL name="voice-analytics" \
      version="6.0" \
      description="AI-powered reading assessment platform"

# ---------------------------------------------------------
# Build arguments
# ---------------------------------------------------------

ARG MFA_VERSION=3.3.10
ARG MFA_PYTHON_VERSION=3.14
ARG MINIFORGE_VERSION=latest
ARG ESPEAK_NG_VERSION=1.52.0

# ---------------------------------------------------------
# Environment variables
# ---------------------------------------------------------

ENV VIRTUAL_ENV=/opt/app-root/venv-311 \
    CONDA_HOME=/opt/conda \
    MFA_ROOT_DIR=/opt/app-root/mfa \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

ENV PATH="${VIRTUAL_ENV}/bin:${PATH}"

# ---------------------------------------------------------
# Application configuration
# ---------------------------------------------------------

ENV LEIA_AI_PYTHON=/opt/app-root/venv-311/bin/python \
    LEIA_MFA=/opt/app-root/src/run-mfa.sh \
    LEIA_MFA_DICTIONARY=portuguese_brazil_mfa \
    LEIA_MFA_MODEL=portuguese_mfa \
    LEIA_MFA_G2P_MODEL=portuguese_brazil_mfa \
    LEIA_DATA_DIR=/data/voice-analytics \
    LEIA_TIMEZONE=America/Sao_Paulo \
    LEIA_DEFAULT_LANGUAGE=pt-BR \
    LEIA_AUTH_MODE=oidc \
    LEIA_OIDC_ISSUER=http://127.0.0.1:8080/realms/voice-analytics

# ---------------------------------------------------------
# AI model caches
# ---------------------------------------------------------

ENV XDG_CACHE_HOME=/data/cache \
    HF_HOME=/data/cache/huggingface \
    TORCH_HOME=/data/cache/torch \
    MPLCONFIGDIR=/data/cache/matplotlib

# ---------------------------------------------------------
# Streamlit configuration
# ---------------------------------------------------------

ENV STREAMLIT_SERVER_ADDRESS=0.0.0.0 \
    STREAMLIT_SERVER_PORT=8501 \
    STREAMLIT_SERVER_HEADLESS=true \
    STREAMLIT_BROWSER_GATHER_USAGE_STATS=false

# ---------------------------------------------------------
# Privileged build operations
# ---------------------------------------------------------

USER 0

# ---------------------------------------------------------
# Operating system security updates
# ---------------------------------------------------------

RUN dnf upgrade --security -y \
    && dnf clean all \
    && rm -rf /var/cache/dnf

# ---------------------------------------------------------
# System dependencies
# ---------------------------------------------------------

RUN dnf install -y \
        python3.11 \
        python3.11-pip \
        python3.11-devel \
        gcc \
        gcc-c++ \
        make \
        cmake \
        libsndfile \
        libgomp \
        ca-certificates \
        tar \
        gzip \
        bzip2 \
        findutils \
        shadow-utils \
    && dnf clean all \
    && rm -rf /var/cache/dnf

# ---------------------------------------------------------
# Build and install eSpeak NG
# ---------------------------------------------------------

RUN mkdir -p /tmp/espeak-ng \
    && curl -fsSL \
        "https://github.com/espeak-ng/espeak-ng/archive/refs/tags/${ESPEAK_NG_VERSION}.tar.gz" \
        -o /tmp/espeak-ng.tar.gz \
    && tar -xzf /tmp/espeak-ng.tar.gz \
        -C /tmp/espeak-ng \
        --strip-components=1 \
    && cmake \
        -S /tmp/espeak-ng \
        -B /tmp/espeak-ng/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DUSE_LIBPCAUDIO=OFF \
        -DUSE_LIBSONIC=OFF \
    && cmake --build /tmp/espeak-ng/build \
        --parallel 2 \
    && cmake --install /tmp/espeak-ng/build \
    && ldconfig \
    && echo "eSpeak NG version:" && espeak-ng --version \
    && echo "Testing eSpeak NG..." && espeak-ng -q --ipa -v pt-br "dificuldades" \
    && rm -rf /tmp/espeak-ng /tmp/espeak-ng.tar.gz

# ---------------------------------------------------------
# Application directories
# ---------------------------------------------------------

RUN mkdir -p \
        ${MFA_ROOT_DIR} \
        /data/voice-analytics \
        /data/cache

# ---------------------------------------------------------
# Voice Analytics Python 3.11 environment
# ---------------------------------------------------------

RUN /usr/bin/python3.11 -m venv ${VIRTUAL_ENV}

COPY requirements.txt .

RUN ${VIRTUAL_ENV}/bin/python --version \
    && ${VIRTUAL_ENV}/bin/python -m pip install -r requirements.txt \
    && ${VIRTUAL_ENV}/bin/python -m pip check

# ---------------------------------------------------------
# Install Miniforge
# ---------------------------------------------------------

RUN if [ "${MINIFORGE_VERSION}" = "latest" ]; then \
        URL="https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh"; \
    else \
        URL="https://github.com/conda-forge/miniforge/releases/download/${MINIFORGE_VERSION}/Miniforge3-Linux-x86_64.sh"; \
    fi \
    && curl -fsSL "${URL}" -o /tmp/miniforge.sh \
    && bash /tmp/miniforge.sh -b -p ${CONDA_HOME} \
    && rm -f /tmp/miniforge.sh

# ---------------------------------------------------------
# Montreal Forced Aligner environment
# ---------------------------------------------------------

RUN ${CONDA_HOME}/bin/conda create \
        --yes \
        --name voice-mfa \
        --override-channels \
        --channel conda-forge \
        --strict-channel-priority \
        "python=${MFA_PYTHON_VERSION}" \
        "montreal-forced-aligner=${MFA_VERSION}" \
    && ${CONDA_HOME}/bin/conda clean --all --yes

# ---------------------------------------------------------
# Application source code
# ---------------------------------------------------------

COPY --chown=1001:0 . .

RUN chmod +x run-mfa.sh

# ---------------------------------------------------------
# OpenShift-compatible directory permissions
# ---------------------------------------------------------

RUN chown -R 1001:0 \
        /opt/app-root/src \
        ${MFA_ROOT_DIR} \
        /data \
    && chmod -R g=u \
        /opt/app-root/src \
        ${MFA_ROOT_DIR} \
        /data \
    && chmod -R a+rX \
        ${VIRTUAL_ENV} \
        ${CONDA_HOME}

RUN mkdir -p /opt/app-root/src/.streamlit \
    && chown -R 1001:0 /opt/app-root/src/.streamlit \
    && chmod -R g=u /opt/app-root/src/.streamlit

# ---------------------------------------------------------
# Non-root execution
# ---------------------------------------------------------

USER 1001

# ---------------------------------------------------------
# Download MFA models
# ---------------------------------------------------------

RUN ./run-mfa.sh model download \
        acoustic portuguese_mfa \
    && ./run-mfa.sh model download \
        dictionary portuguese_brazil_mfa \
    && ./run-mfa.sh model download \
        g2p portuguese_brazil_mfa

# ---------------------------------------------------------
# Build-time validation
# ---------------------------------------------------------

RUN ${VIRTUAL_ENV}/bin/python --version \
    && ${CONDA_HOME}/bin/conda run \
        -n voice-mfa python --version \
    && ./run-mfa.sh version \
    && espeak-ng --version \
    && ${VIRTUAL_ENV}/bin/python -c \
        "import streamlit, faster_whisper, torch, torchaudio, librosa, parselmouth, silero_vad, df.enhance, pyarrow; print('Dependencies validated successfully')"

# ---------------------------------------------------------
# Application port and health check
# ---------------------------------------------------------

EXPOSE 8501

HEALTHCHECK --interval=30s \
            --timeout=5s \
            --start-period=60s \
            --retries=3 \
    CMD curl -fsS http://127.0.0.1:8501/_stcore/health || exit 1

# ---------------------------------------------------------
# Application startup
# ---------------------------------------------------------

ENTRYPOINT ["/opt/app-root/venv-311/bin/python", "-m", "streamlit", "run", "--logger.level", "INFO", "--server.port", "8501"]

CMD ["app_product.py"]