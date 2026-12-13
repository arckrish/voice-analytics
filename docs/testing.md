# Testing and acceptance

[Back to README](../README.md)

## Automated tests

```bash
python -m pip check
python -m unittest discover -s tests -v
```

The historical suite covers normalization and linguistic comparison, temporal quality, G2P, alignment, educational engine, persistence, CRUD, dashboard aggregates and i18n catalogs. Some tests may require external dependencies; run in the configured environment. Passing unit tests is not educational validation or a guarantee of browser functionality.

## Dependency smoke test

```bash
python - <<'PYTEST'
import sys
assert sys.version_info[:2] == (3, 11)
import numpy, scipy, soundfile, librosa, parselmouth, matplotlib
import torch, torchaudio, silero_vad, onnxruntime, df.enhance
import faster_whisper, ctranslate2, streamlit, pandas, plotly, pyarrow, dotenv
print('Imports OK')
PYTEST
./run-mfa.sh version
./run-mfa.sh model list acoustic
./run-mfa.sh model list dictionary
./run-mfa.sh model list g2p
espeak-ng -q --ipa -v pt-br dificuldades
```

In the container, run `podman exec voice-analytics /opt/app-root/venv-311/bin/python --version` and `podman exec voice-analytics /opt/conda/bin/conda run -n voice-mfa python --version`. Expected: 3.11 and 3.14, respectively. Also verify `podman exec voice-analytics ./run-mfa.sh version`.

## Acceptance scenarios

| Scenario | Expected result |
|---|---|
| Create class, student and activity | Records available in new assessment |
| Record on localhost | Browser requests permission; WAV reaches application |
| Upload valid WAV | Analysis saved and available for review |
| Invalid or oversized file | Controlled error; no completed assessment |
| Text containing names or OOV words | Alignment handled; uncertain localization not presented as reliable |
| ASR models disagree | Candidate for listening, not automatic error |
| Mark correct/discrepancy/uncertain | State and progress updated |
| Confirm remaining items | Only unflagged pending items confirmed |
| Unreviewed insertion | Assessment excluded from confirmed performance |
| Reopen decision | Final metrics exclude incomplete assessment |
| Two distinct comparable recordings | Progress available |
| Resubmit same audio | Deduplication in confirmed aggregates |
| Archive student/activity with history | History preserved; unavailable for new assessment |
| Change language | Labels change; data not translated |
| Restart and recreate container | Data preserved in volumes |
| Arbitrary UID | Startup, recording, MFA and persistence without root |

## Authentication acceptance

- Verify `python -c "import streamlit, authlib"` locally and inside the image.
- In OIDC mode, confirm unauthenticated users cannot access data pages; test valid and invalid credentials, issuer validation and expiration.
- Create records with two test identities and verify isolation, including audio and review access. Confirm local records are not automatically visible.
- Test sidebar logout, provider logout, and subsequent sign-in using the configured post-logout URI. Check other open sessions separately.
- Repeat login/logout in the container and on the HTTPS Route. Test local mode explicitly with fictional data and without Keycloak.

These are acceptance criteria, not recorded test results.

## Reading regression

Use known fictional text and authorized test recordings. Include complete reading, omission, substitution, insertion, noise, pauses, repeated words and out-of-dictionary words. Compare decisions with human listening, not an assumed transcription. Record processing time, memory, failures and alignment coverage. Test different ages, accents and acoustic conditions separately before institutional use.

## Container and browser

```bash
curl -fsS http://localhost:8501/_stcore/health
podman logs voice-analytics
podman run --rm --user 1000670000:0 -e LEIA_AUTH_MODE=local -p 127.0.0.1:8502:8501 voice-analytics:6.0
```

The last command tests an arbitrary UID with disposable data; open localhost:8502 and perform a complete assessment. Opening the page alone is insufficient. Remotely, test trusted HTTPS, microphone permission, upload, WebSocket and persistence. For the reference build, record image digest, environment versions and results. This documentation did not execute the current test suite or build.
