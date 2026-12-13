# Troubleshooting and operations

[Back to README](../README.md)

## Quick diagnosis

| Symptom | Check / action |
|---|---|
| Microphone does not work | Use localhost or HTTPS; check browser permission |
| `No match for argument: espeak-ng` | RPM unavailable in enabled UBI9 repositories; build from source as described in guide |
| `Unable to read consumer identity` | subscription-manager warning; not itself the cause of a missing RPM |
| `FileNotFoundError: mfa` | Check `LEIA_MFA`, executable wrapper, CONDA_HOME and environment |
| CTranslate2 `ImportError` | Verify Python 3.11, CTranslate2 4.6.0 and native libraries |
| Packaging/DeepFilterNet conflict | Preserve Packaging 23.0 with DeepFilterNet 0.5.6 |
| NumPy/PyArrow error | Verify NumPy 1.26.4 and PyArrow 19.0.1 in same interpreter |
| SciPy wheel unavailable | Check Python 3.11 and architecture; do not use Python 3.14 for application |
| Incompatible alignment | Compare ASR/MFA tokens, OOV coverage, duration and logs; do not bypass validation |
| Assessment missing from performance | Resolve words and additional occurrences; check group and filters |
| Incorrect time | Configure LEIA_TIMEZONE; dates stored in UTC |
| Data missing after recreation | Check mounted volume and LEIA_DATA_DIR; do not initialize over backup without checking |
| Permission denied | Check UID/GID, volume permissions, SELinux and MFA/cache directories |
| Slow first analysis | Model downloads and initialization; check disk, network and resources |

## Microphone: confirmed case

The server listens on `0.0.0.0:8501`, but the browser must access `http://localhost:8501` or `http://127.0.0.1:8501` locally. `http://0.0.0.0:8501` did not allow capture in the reported test; switching to localhost resolved it. For remote access, use trusted HTTPS. Do not enable `/dev/snd`, `--privileged` or disable CORS/XSRF to resolve this case.

In the browser console:

```javascript
window.isSecureContext
navigator.mediaDevices
```

If the context is insecure, correct the URL. If secure, check site permission, selected device and operating system permissions. Capture test (immediately stops tracks):

```javascript
navigator.mediaDevices.getUserMedia({audio: true})
  .then(s => s.getTracks().forEach(t => t.stop()))
  .catch(e => console.error(e.name, e.message));
```

For a remote server with its port published only on loopback:

```bash
ssh -L 8501:127.0.0.1:8501 user@server
```

## Container diagnosis

```bash
podman ps -a
podman logs --tail 100 voice-analytics
podman inspect voice-analytics --format '{{json .Mounts}}'
podman exec voice-analytics id
podman exec voice-analytics python -m pip check
podman exec voice-analytics ./run-mfa.sh version
podman exec voice-analytics df -h /data
```

For build failures, identify the first failing instruction. Do not automatically use `--no-cache`: instruction changes invalidate corresponding cache. To reapply security updates, rebuild without cache and with an updated base according to policy. Do not remove essential dependencies merely to make a build pass.

## Alignment diagnosis

Run the CLI workflow in a new directory as described in [development](development.md). Check `transcription.json`, `alignment.json`, `mfa.log` and, when generated, `alignment_diagnostic.json`. Words without phonemes may indicate OOV; check the MFA dictionary and G2P. Do not confuse eSpeak G2P with the MFA G2P model. If tokens do not match, preserve the failure and investigate; do not invent timestamps. The product pipeline uses temporary directories and may show a generic message, so container logs may not contain the complete cause.

## Backup and recovery

Stop the application before copying the complete data directory. Podman volume example (verify support in installed version):

```bash
podman stop voice-analytics
podman volume export voice-analytics-data --output voice-analytics-data-backup.tar
podman start voice-analytics
```

Protect the backup. To test restoration, create a new volume, import the tar and run an isolated instance on another port. Never import over the only existing copy. Verify records, audio and review; do not restore SQLite alone without WAV files. Cache can be rebuilt but requires model access. Define authorized retention and disposal.

## Authentication troubleshooting

- `StreamlitMissingAuthlibError`: use `streamlit[auth]>=1.52.2` in requirements, rebuild and recreate the container. Check `python -m pip show Authlib` in the actual application interpreter.
- `httpcore2.ConnectError: All connection attempts failed`: check discovery and advertised token endpoint connectivity from the container, not just the host. For example:

```bash
podman exec voice-analytics curl -fsS --connect-timeout 5 \
  https://keycloak.example.com/realms/voice-analytics/.well-known/openid-configuration
```

- Redirect errors: use exactly the same browser origin and callback URI as configured in Keycloak and Streamlit. For local OIDC use `http://127.0.0.1:8501/oauth2callback`.
- Logout redirect: the project owner changed Valid post logout redirect URIs to `http://127.0.0.1:8501/*`. Verify provider logout and subsequent sign-in; restrict production redirects to the application origin and necessary paths.
- Missing records after enabling OIDC: local and authenticated identities have different owners; no automatic migration is performed.
- TLS errors: install the appropriate trusted CA rather than disabling certificate validation. Never log tokens or secrets.
