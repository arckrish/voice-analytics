
import os
import json
import time
from dataclasses import dataclass

import streamlit as st


@dataclass(frozen=True)
class Principal:
    issuer: str
    subject: str
    name: str

    @property
    def owner(self):
        return json.dumps(
            [self.issuer, self.subject],
            separators=(",", ":")
        )


def auth_mode():
    return os.getenv("LEIA_AUTH_MODE", "oidc").strip().lower()


def current_principal():
    mode = auth_mode()

    if mode == "local":
        return Principal(
            issuer="local-development",
            subject="demo-teacher",
            name="Professor"
        )

    if mode != "oidc":
        raise RuntimeError("Invalid authentication mode.")

    expected_issuer = os.getenv("LEIA_OIDC_ISSUER")

    if not expected_issuer:
        raise RuntimeError("OIDC issuer is not configured.")

    if not getattr(st.user, "is_logged_in", False):
        return None

    claims = st.user.to_dict()

    issuer = claims.get("iss")
    subject = claims.get("sub")
    expiration = claims.get("exp")

    if issuer != expected_issuer:
        raise RuntimeError("Invalid identity provider.")

    if not isinstance(subject, str) or not subject.strip():
        raise RuntimeError("Invalid user identity.")

    try:
        expired = (
            expiration is None
            or float(expiration) <= time.time()
        )
    except (TypeError, ValueError):
        expired = True

    if expired:
        logout()
        st.stop()

    name = (
        claims.get("name")
        or claims.get("preferred_username")
        or subject
    )

    return Principal(
        issuer=issuer,
        subject=subject,
        name=name
    )


def login():
    st.login()


def logout():
    st.session_state.clear()
    st.logout()
