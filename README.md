# Voice Analytics

An experimental platform supporting oral reading assessment in Brazilian Portuguese. It combines speech recognition, acoustic processing, temporal alignment and human review to help teachers and educational specialists monitor literacy development.

**Status:** functional MVP 6.0 reference with Keycloak/OIDC integration, containerized on UBI9. It is not a clinical diagnostic instrument, an automated student classification system or a reading comprehension assessment. Local mode has no institutional authentication.

## Features

- Manage classes, students and reading activities; preserve history through archiving.
- Record audio in the browser or upload WAV files (up to 3 minutes and 50 MiB).
- Analyze recordings using two Whisper models, temporal evidence and candidate reading discrepancies.
- Teacher review, playback of audio excerpts and TXT summary export.
- Class, individual progress and activity analysis dashboards.
- Portuguese, English and Spanish interface; speech analysis in Portuguese.

## Architecture

```mermaid
flowchart LR
    A[Teacher / browser] --> B[Streamlit]
    A <-->|OIDC login/logout| IDP[Keycloak]
    B <-->|OIDC discovery and token exchange| IDP
    B --> C[Python 3.11 pipeline]
    C --> D[Librosa / Praat / Silero VAD]
    C --> E[Whisper small and large-v2]
    E --> F[eSpeak NG / G2P]
    E --> G[MFA / Conda Python 3.14]
    D --> H[Deterministic educational engine]
    F --> H
    G --> H
    H --> I[Human review]
    I --> J[(SQLite and WAV)]
    J --> K[Plotly dashboards]
    K --> A
```

DeepFilterNet is part of the experimental noise reduction tool, explicitly enabled through the CLI; the reference educational workflow uses original audio. MFA is invoked as a subprocess rather than imported into the application Python environment. The current workflow uses no LLMs or agents.

## Essential dependencies

| Layer | Technology |
|---|---|
| System | Linux x86_64, Python 3.11, libsndfile, eSpeak NG 1.52.0, CA certificates |
| AI | PyTorch 2.0.1 CPU, TorchAudio 2.0.2 CPU, Faster-Whisper 1.1.1, CTranslate2 4.6.0, Silero VAD 5.1.2, DeepFilterNet 0.5.6 |
| Acoustics | NumPy 1.26.4, SciPy 1.11.4, Librosa 0.10.2.post1, Praat-Parselmouth 0.4.3 |
| Alignment | MFA 3.3.10, separate Conda environment with Python 3.14, Portuguese models |
| Application | Streamlit, Plotly, Pandas, PyArrow 19.0.1, python-dotenv, SQLite |
| Authentication | Keycloak (OIDC mode), Streamlit auth extra, Authlib >=1.3.2 |
| Container | `registry.access.redhat.com/ubi9/python-314:9.9-1796922603` |

The consolidated `requirements.txt` is the reference for Python dependencies. Do not install MFA in this virtual environment. See [installation](docs/installation.md) for versions, configuration and native dependencies.

## Authentication and Keycloak configuration

Keycloak is an external runtime dependency when `LEIA_AUTH_MODE=oidc` (the reference default). It is not bundled in the application image. For development without login, explicitly set `LEIA_AUTH_MODE=local`; this bypasses authentication and uses a shared demo identity. Use fictional data only and bind to loopback. Keycloak and OIDC secrets are not required in local mode.

Install the authentication extra in `requirements.txt`:

```text
streamlit[auth]>=1.52.2
```

Pin `streamlit[auth]==1.52.2` if that is the version validated in your environment. The extra installs Authlib (required version >=1.3.2); plain `streamlit` does not guarantee it.

### Keycloak client

Create realm `voice-analytics` and an OpenID Connect client named `voice-analytics`. Create or assign test users in that realm.

| Client setting | Value |
|---|---|
| Client type | OpenID Connect |
| Client ID | `voice-analytics` |
| Client authentication | ON |
| Authorization | OFF |
| Standard flow | ON |
| Direct access grants | OFF |
| Implicit flow | OFF |
| Service accounts roles | OFF |
| Root URL | `http://127.0.0.1:8501` |
| Home URL | `http://127.0.0.1:8501` |
| Valid redirect URIs | `http://127.0.0.1:8501/oauth2callback` |
| Valid post logout redirect URIs | `http://127.0.0.1:8501/*` |
| Web origins | `http://127.0.0.1:8501` |

The post-logout wildcard above is the local configuration reported by the project owner to address logout behavior. For deployed environments, restrict it to the application origin and preferably the exact required paths after testing. Do not use a global wildcard. Copy the client secret from Credentials.

### Application configuration

Set `.env` (replace the example Keycloak hostname with the actual issuer):

```dotenv
LEIA_AUTH_MODE=oidc
LEIA_OIDC_ISSUER=https://<keycloak.example.com>/realms/voice-analytics
```

Create `.streamlit/secrets.toml`:

```toml
[auth]
redirect_uri = "http://127.0.0.1:8501/oauth2callback"
cookie_secret = "REPLACE_WITH_RANDOM_SECRET"
client_id = "voice-analytics"
client_secret = "REPLACE_WITH_KEYCLOAK_CLIENT_SECRET"
server_metadata_url = "https://<keycloak.example.com>/realms/voice-analytics/.well-known/openid-configuration"
client_kwargs = { scope = "openid profile email", prompt = "login" }
```

Generate the cookie secret with `openssl rand -hex 32`. Keep it stable across restarts. Never commit `.env` or `secrets.toml` or bake them into images. Use the same application origin in the browser, callback and Keycloak settings; `localhost` and `127.0.0.1` are distinct origins. The issuer must exactly match the discovery document and token issuer. The browser and application backend must reach the advertised Keycloak endpoints; use trusted TLS for remote deployments.

Start the application and open http://127.0.0.1:8501. Sign in through Keycloak and use the sidebar Sign out action. For containers, see [containerization](docs/container.md). For authentication troubleshooting, see [troubleshooting](docs/troubleshooting.md).

## Quick start — local development

From the repository root, with Python 3.11 and system dependencies installed:

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m pip check
```

Install the MFA environment and three models as described in [installation](docs/installation.md). Set `LEIA_MFA` to a valid executable or wrapper. eSpeak NG must be on PATH.

```bash
LEIA_AUTH_MODE=local python -m streamlit run app_product.py --server.address 127.0.0.1 --server.port 8501
```

Open **http://127.0.0.1:8501** and allow microphone access. Create a class, student and activity; record or upload a WAV, analyze and review the reading.

## Container build and execution

The reference Dockerfile preserves the inherited WORKDIR `/opt/app-root/src`, applies `dnf upgrade --security` before installing RPMs, uses a Python 3.11 virtual environment and a separate Conda environment for MFA. eSpeak NG is built from source when unavailable in UBI repositories.

```bash
podman build -f Dockerfile -t voice-analytics:6.0 .
podman volume create voice-analytics-data
podman volume create voice-analytics-cache
podman run -d --name voice-analytics \
  -p 127.0.0.1:8501:8501 \
  -e LEIA_AUTH_MODE=local \
  -v voice-analytics-data:/data/voice-analytics:Z,U \
  -v voice-analytics-cache:/data/cache:Z,U \
  voice-analytics:6.0
podman logs -f voice-analytics
```

The command above explicitly selects unauthenticated local development. For OIDC, use the secret-mounted command in [containerization](docs/container.md).

> [!NOTE]
> 
> If you want to run using OIDC don't forget to change the port mapping for `--network=host` or create a separate network for this architecture.

Open http://127.0.0.1:8501, **not** http://0.0.0.0:8501. `0.0.0.0` is the server bind address, not a secure browser context for microphone capture. For remote access, use trusted HTTPS or an SSH tunnel. Do not expose local mode publicly.

See [containerization](docs/container.md) for builds, wrappers, permissions, volumes, health checks and OpenShift. These commands assume the Dockerfile has been adjusted according to that guide.

## Tests

```bash
python -m unittest discover -s tests -v
```

In addition to unit tests, perform a complete assessment and verify persistence, microphone capture and review. See [validation](docs/testing.md).

## Documentation

| Guide | Contents |
|---|---|
| [Architecture](docs/architecture.md) | Components, workflow, AI and code organization |
| [Installation and configuration](docs/installation.md) | Local environment, models, versions and variables |
| [Containerization](docs/container.md) | UBI9, build, execution and OpenShift |
| [User guide](docs/user-guide.md) | Step-by-step instructions for teachers |
| [Metrics and interpretation](docs/metrics.md) | Formulas, denominators and limitations |
| [Development](docs/development.md) | CLI, data contracts and internationalization |
| [Testing and acceptance](docs/testing.md) | Regression, smoke tests and acceptance criteria |
| [Operations and troubleshooting](docs/troubleshooting.md) | Diagnosis, logs and recovery |
| [Security and privacy](docs/security.md) | Student data, limitations and controls |
| [Roadmap](docs/roadmap.md) | History and next steps |

## Documentation scope

Based on development patches through MVP 5.2 and the subsequent MVP 6.0 authentication changes, consolidated requirements and agreed containerization decisions. The final repository tree and actual Dockerfile were not available for inspection; container paths and commands represent a reference configuration, not build certification. Legacy technical configuration and persistence identifiers are retained for compatibility. This documentation changes no code or database.
