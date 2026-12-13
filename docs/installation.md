# Installation and configuration

[Back to README](../README.md)

## Prerequisites

Linux x86_64, Python 3.11, Conda/Miniforge, access to package and model repositories, and disk space for two environments and Whisper models (especially large-v2). No validated minimum RAM or CPU requirement exists; size resources using representative recordings. The reference configuration uses CPU, with no mandatory GPU.

On Fedora, if available in distribution repositories:

```bash
sudo dnf install -y python3.11 libsndfile espeak-ng ffmpeg
```

FFmpeg is supplementary; Faster-Whisper uses PyAV. Compilers and headers may be necessary if wheels are unavailable. On UBI9, eSpeak NG was not found in enabled repositories; see [containerization](container.md). Do not mix Fedora RPMs with UBI9.

## Python environment

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python --version
python -m pip install -r requirements.txt
python -m pip check
```

Do not indiscriminately upgrade pip, setuptools and wheel. If installation fails because of build tooling, pin a compatible version and record the change. Use consolidated requirements, not historical partial files.

| Package | Reference version |
|---|---|
| numpy | 1.26.4 |
| scipy | 1.11.4 |
| soundfile | 0.12.1 |
| librosa | 0.10.2.post1 |
| praat-parselmouth | 0.4.3 |
| matplotlib | 3.8.4 |
| packaging | 23.0 |
| deepfilternet | 0.5.6 |
| torch / torchaudio | 2.0.1+cpu / 2.0.2+cpu |
| silero-vad | 5.1.2 |
| onnxruntime | 1.20.1 |
| faster-whisper | 1.1.1 |
| ctranslate2 | 4.6.0 |
| streamlit[auth] | >=1.52.2 |
| Authlib | >=1.3.2 (installed by the auth extra) |
| pandas | >=2,<3 |
| plotly | >=5.24,<7 |
| pyarrow | 19.0.1 |
| python-dotenv | >=1,<2 |

Requirements include the additional index `https://download.pytorch.org/whl/cpu`. Preserve NumPy 1.26.4 and Packaging 23.0 for compatibility with the validated stack. Do not install the application stack on Python 3.14. Version ranges are not a complete lock; after validation, record `python -m pip freeze > requirements.lock.txt`.

## Isolated MFA environment

```bash
conda create -n voice-mfa -c conda-forge --strict-channel-priority \
  python=3.14 montreal-forced-aligner=3.3.10 -y
conda run -n voice-mfa mfa version
conda run -n voice-mfa mfa model download acoustic portuguese_mfa
conda run -n voice-mfa mfa model download dictionary portuguese_brazil_mfa
conda run -n voice-mfa mfa model download g2p portuguese_brazil_mfa
```

The Python 3.14/MFA combination was reported working locally; resolution on a fresh installation depends on available packages. If necessary, export the working environment instead of changing versions arbitrarily:

```bash
conda env export -n voice-mfa --no-builds > environment-mfa.yml
conda list -n voice-mfa --explicit > mfa-linux-64.lock.txt
```

The explicit lock is platform-specific and excludes downloaded models. Record model versions and checksums separately. Remove personal paths from YAML before committing.

Create `run-mfa.sh` as described in [containerization](container.md) if it does not exist. Locally:

```bash
export CONDA_HOME="$(conda info --base)"
chmod +x run-mfa.sh
./run-mfa.sh version
./run-mfa.sh model list acoustic
./run-mfa.sh model list dictionary
./run-mfa.sh model list g2p
espeak-ng -q --ipa -v pt-br dificuldades
```

Downloading the G2P model does not guarantee that the alignment script uses it: verify the option/configuration variable in the current script revision and test out-of-dictionary words.

## Environment variables

Local `.env` example (adjust paths as needed):

```dotenv
LEIA_DATA_DIR=.leia-data
LEIA_TIMEZONE=America/Maceio
LEIA_DEFAULT_LANGUAGE=pt-BR
LEIA_AUTH_MODE=local
LEIA_AI_PYTHON=.venv/bin/python
LEIA_MFA=./run-mfa.sh
LEIA_MFA_DICTIONARY=portuguese_brazil_mfa
LEIA_MFA_MODEL=portuguese_mfa
LEIA_MFA_G2P_MODEL=portuguese_brazil_mfa
```

| Variable | Purpose |
|---|---|
| `LEIA_DATA_DIR` | Persistence root; local default `.leia-data` |
| `LEIA_TIMEZONE` | Display time zone; UTC storage |
| `LEIA_DEFAULT_LANGUAGE` | pt-BR, en-US or es-ES |
| `LEIA_AUTH_MODE` | `oidc` (reference default) or `local` (unauthenticated development) |
| `LEIA_OIDC_ISSUER` | Exact Keycloak realm issuer; required in OIDC mode |
| `LEIA_AI_PYTHON` | Subprocess interpreter; default `sys.executable` |
| `LEIA_MFA` | Single executable or wrapper; not a command string with arguments |
| `LEIA_MFA_DICTIONARY` | MFA dictionary |
| `LEIA_MFA_MODEL` | MFA acoustic model |
| `LEIA_MFA_G2P_MODEL` | G2P model in OOV-supporting revision; verify actual usage |
| `CONDA_HOME`, `MFA_ENV` | Conda location and environment name in wrapper |
| `MFA_ROOT_DIR` | MFA working/model directory |
| `HF_HOME`, `TORCH_HOME`, `XDG_CACHE_HOME` | Model and library caches |
| `MPLCONFIGDIR` | Writable Matplotlib cache |

Existing technical variables retain their names for compatibility. Do not commit `.env`; maintain a secret-free `.env.example`. Prefer absolute paths in containers. The reference pipeline uses CPU int8 and four threads per ASR; these values are in code, not documented environment variables.

## Authentication prerequisites

For OIDC, provision an external Keycloak instance, configure its confidential client, set the issuer and create `.streamlit/secrets.toml` as described in the [README](../README.md#authentication-and-keycloak-configuration). For local development, the `.env` example above explicitly disables authentication; no Keycloak connection is needed. Never use real student data in local mode.

## Startup

```bash
.venv/bin/python -m streamlit run app_product.py --server.address 127.0.0.1 --server.port 8501
```

The first assessment may download models and take longer. Check cache, connectivity and disk space. Open http://127.0.0.1:8501. For full validation see [testing](testing.md).
