#!/usr/bin/env bash

set -euo pipefail

CONDA_HOME="${CONDA_HOME:-/opt/conda}"
MFA_ENV="${MFA_ENV:-voice-mfa}"

exec "${CONDA_HOME}/bin/conda" run \
    --no-capture-output \
    -n "${MFA_ENV}" \
    mfa "$@"