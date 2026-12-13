# Containerization

[Back to README](../README.md)

## Image contract

- Base: `registry.access.redhat.com/ubi9/python-314:9.9-1796922603`.
- Name: `voice-analytics:5.2`; inherit WORKDIR and HOME from UBI9. Do not redefine WORKDIR.
- Python 3.11 at `/opt/app-root/venv-311`; MFA at `/opt/conda/envs/voice-mfa` with Python 3.14.
- First DNF command: security update. Final execution as non-root (1001), with an additional arbitrary UID test.
- Port 8501, data `/data/voice-analytics`, cache `/data/cache`, MFA `/opt/app-root/mfa`.

## Dockerfile: reference blocks

The following blocks describe the agreed configuration; they do not automatically replace the working Dockerfile in your repository. This composition was not built during documentation preparation.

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

 eSpeak NG was unavailable in the enabled UBI9 repositories in the reported build. The chosen alternative was to compile version 1.52.0 without EPEL. Example block (validate CMake options and dependencies against the actual version):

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

For production, pin the tarball checksum and validate phonetic output. The application does not require server-side audio playback.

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

There is no need to run `source activate` between RUN instructions: `ENV PATH` persists and `conda run` selects the MFA environment per process. Do not upgrade pip/setuptools/wheel unnecessarily. `latest` is a development convenience; pin Miniforge version and checksum for validated builds.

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

Group 0 requires write access to runtime directories. Model files created after `chmod` may require additional permission adjustments after download; validate with an arbitrary UID. Mounted volumes override image directory permissions. Avoid making the entire application writable unnecessarily.

## MFA wrapper

Create `run-mfa.sh` at the repository root if it does not already exist:

```bash
#!/usr/bin/env bash
set -euo pipefail
CONDA_HOME="${CONDA_HOME:-/opt/conda}"
MFA_ENV="${MFA_ENV:-voice-mfa}"
exec "${CONDA_HOME}/bin/conda" run --no-capture-output -n "${MFA_ENV}" mfa "$@"
```

## Build context

Exclude `.git`, `.venv*`, `__pycache__`, `.env`, `.env.*` (except example), `.streamlit/secrets.toml`, `.leia-data/`, `.leia-debug/`, `results/`, `outputs/`, SQLite databases, recordings, caches, local models and archives in `.dockerignore`. Review exceptions for resources actually needed by the application; never send student data into the build context.

## Build and execution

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

`:Z` applies private SELinux relabeling and `:U` adjusts volume ownership (which can recursively change files; do not use indiscriminately on personal directories). With Docker, remove Podman-specific options as appropriate. Back up existing data before mounting it. To run diagnostic commands without starting Streamlit, use `podman run --rm --entrypoint /bin/bash voice-analytics:5.2 -c 'python --version'`.

## Models and persistence

MFA: download at build time. Whisper: on-demand download and persistent cache. Silero VAD and DeepFilterNet: loading depends on the library; verify actual cache locations. Do not mount an empty volume over bundled MFA models. For offline operation, prepare and test all models beforehand.

To recreate without losing data: `podman stop voice-analytics`, `podman rm voice-analytics`, then repeat the run command with the same volumes. Do not remove volumes. For backups, stop the application and copy the complete data directory (database and WAV files together).

## OpenShift (future reference)

Publish the image to an authorized registry. Use a Deployment with one initial replica, Service on 8501, PVC for data and optional PVC for cache. Configure HTTP startup/readiness/liveness probes at `/_stcore/health`; this endpoint indicates server availability, not inference validity. Do not fix the UID in the manifest if the SCC assigns an arbitrary UID. Test PVC and MFA permissions; do not use a privileged SCC to bypass problems. SQLite is not a shared horizontal scaling strategy without concurrency evaluation.

Reference Route (Service must expose port 8501):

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

TLS must be trusted by the browser. Edge termination ends TLS at the router; internal traffic remains HTTP. For internal encryption requirements, evaluate reencrypt. Local mode must not be published for real users before authentication and authorization are implemented. See [security](security.md).
