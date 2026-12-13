# Architecture

[Back to README](../README.md)

## Responsibilities and limitations

Voice Analytics transforms a recording of a known reading passage into evidence for educational review. It does not independently determine whether a child pronounced a phoneme correctly. The teacher listens, interprets and confirms occurrences. The interface hides technical details that do not support educational decisions.

```mermaid
sequenceDiagram
    actor P as Teacher
    participant UI as Streamlit
    participant IDP as Keycloak
    participant O as Python 3.11 pipeline
    participant ASR as Whisper
    participant G as eSpeak NG
    participant M as MFA / Python 3.14
    participant E as Educational engine
    participant S as SQLite + WAV
    opt OIDC mode
        P->>UI: Sign in
        UI->>IDP: OIDC authorization via browser
        IDP-->>UI: Callback and validated identity
    end
    P->>UI: Select activity and submit WAV
    UI->>O: Audio and reference
    loop small and large-v2
        O->>ASR: Transcribe without reference prompt
        ASR-->>O: Text and estimated timestamps
        O->>G: Expected text and hypothesis
        G-->>O: Phonetic candidates
        O->>M: Audio and texts for alignment
        M-->>O: Word and phoneme intervals
    end
    O->>E: Evidence and VAD
    E-->>UI: Candidate report
    UI->>S: Save report and original audio
    P->>UI: Listen and confirm decisions
    UI->>S: Persist review
    S-->>UI: Metrics and history
```

## AI and processing components

| Component | Type | Role |
|---|---|---|
| Silero VAD | Neural model | Detect speech regions and support temporal validation |
| Whisper small / large-v2 | Neural ASR models | Independently transcribe Portuguese speech |
| Faster-Whisper / CTranslate2 | Inference runtime | Run CPU int8 ASR with four threads per call |
| DeepFilterNet | Neural model | Optional noise reduction in experimental CLI |
| MFA / Kaldi | Acoustic model and forced alignment | Estimate intervals conditioned on supplied text |
| eSpeak NG | Rule-based G2P engine | Convert words into IPA candidates; does not listen to audio |
| Librosa, SciPy, NumPy, Praat | Signal processing | RMS, pitch, spectrum, MFCC, formants and voice features |
| Educational engine | Deterministic rules | Consolidate evidence, candidates and reviewed metrics |
| Streamlit / Plotly | Application | Forms, review, charts and reports |

## Audio workflow

1. Validate WAV, positive duration up to 180 seconds and size up to 50 MiB.
2. Load and normalize the signal representation for mono 16 kHz analysis, preserving original recording.
3. Extract acoustic and temporal features; compare energy-based and neural VAD in the technical tool.
4. Transcribe with both models, language `pt`, word timestamps and no expected-text prompt. Reference text is used in subsequent comparison.
5. Normalize text and align sequences to identify matches, substitutions, omissions and insertions.
6. Run G2P and MFA; align hypothesis and reference separately. Verify dictionary coverage; MFA G2P for out-of-vocabulary words differs from eSpeak NG.
7. Consolidate the report, checking hash, duration and sequence compatibility. If MFA localization is unreliable, use ASR timestamps only with verified correspondence and temporal quality; otherwise do not present an excerpt as reliable.
8. Save audio and report; record human decisions and generate aggregates.

The product pipeline runs `main.py` without `--denoise`. Noise reduction is experimental, not mandatory for assessment. The reference engine uses original audio. There is no independent phoneme recognition, and correct alignment does not prove correct pronunciation.

## Logical code organization

| Path | Responsibility |
|---|---|
| `app_product.py` | Product initialization, configuration and navigation |
| `main.py` | Acoustic analysis and ASR CLI |
| `analyze_g2p.py`, `analyze_alignment.py`, `analyze_education.py` | Linguistic, temporal and educational stages |
| `audio/`, `analysis/`, `config/` | Input, VAD, signal and parameters |
| `linguistic/` | ASR, normalization, comparison and alignment |
| `educational/engine.py` | Consolidation and confirmed metrics |
| `product/` | Orchestration, persistence, identity and aggregates |
| `ui/pages/`, `ui/` | Screens, navigation, components and charts |
| `i18n/` | Catalogs and translation |
| `reporting/`, `visualization/` | Technical artifacts and exploratory charts |
| `tests/` | Automated tests |

## Deployment

```mermaid
flowchart TB
    B[Browser / microphone] -->|HTTP localhost or HTTPS| S
    subgraph UBI9[UBI9 container]
      S[Streamlit / Python 3.11] -->|subprocess| M[MFA / Conda Python 3.14]
      S -->|CLI| G[eSpeak NG]
      S --> C[Model cache]
      S --> D[SQLite and WAV]
    end
    C --> V1[(Cache volume)]
    D --> V2[(Data volume)]
```

One container is sufficient at this stage. Two interpreters do not conflict when communication uses CLI and files. Conda has its own native dependencies; avoid mixing `PYTHONPATH`, `PYTHONHOME` and `LD_LIBRARY_PATH`. Independent MFA scaling and an inference service are possible future developments, not current requirements.

## Persistence and lifecycle

The `classes`, `students`, `activities`, `evaluations` tables maintain relationships and logical owner identity. The database contains JSON reports and reviews; recordings are stored in per-assessment subdirectories. OIDC ownership uses the issuer and subject pair. Local identity is shared and is not authentication. Keycloak is external; authentication precedes store initialization. Role-based authorization is not yet implemented. Deleting a student or activity with history archives the record; this does not erase personal data. See [security](security.md).
