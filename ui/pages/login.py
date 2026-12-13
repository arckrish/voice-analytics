
import streamlit as st

from i18n import tr, language_selector
from product.auth import login


def render():
    language_selector()

    _, center, _ = st.columns([1, 2, 1])

    with center:
        st.title("🎙️ Voice Analytics")

        st.subheader(tr("auth.welcome"))

        st.write(tr("auth.description"))

        st.divider()

        if st.button(
            tr("auth.sign_in"),
            type="primary",
            use_container_width=True,
            key="oidc-login"
        ):
            login()

        st.caption(tr("auth.secure_access"))
