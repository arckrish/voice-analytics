
import logging
import os
import streamlit as st

from dotenv import load_dotenv

from i18n import initialize, error_message, tr
from product.auth import current_principal
from product.store import Store

from ui.theme import apply
from ui.navigation import menu
from ui.pages import (
    home,
    manage,
    new_evaluation,
    review,
    dashboard,
    login
)

from config.logging_config import configure_logging

load_dotenv()
configure_logging()

logger = logging.getLogger(__name__)

st.set_page_config(
    page_title="Voice Analytics",
    page_icon="🎙️",
    layout="wide"
)

initialize()
apply()

# Authentication boundary
try:
    principal = current_principal()
except RuntimeError:
    st.error(tr("auth.error"))
    st.stop()

if principal is None:
    login.render()
    st.stop()

# Reset session data if the authenticated identity changes
previous_owner = st.session_state.get("_authenticated_owner")

if previous_owner is not None and previous_owner != principal.owner:
    st.session_state.clear()
    st.rerun()

st.session_state["_authenticated_owner"] = principal.owner

# Initialize the authenticated data store
try:
    db = Store(
        os.getenv("LEIA_DATA_DIR", ".leia-data"),
        principal
    )
except RuntimeError as exc:
    st.error(error_message(exc))
    st.stop()

st.session_state.setdefault("page", "Início")

menu(db, principal)

page = st.session_state.page

if page == "Início":
    home.render(db)

elif page in ("Turmas", "Alunos", "Atividades"):
    manage.render(
        db,
        {
            "Turmas": "classes",
            "Alunos": "students",
            "Atividades": "activities"
        }[page]
    )

elif page == "Nova avaliação":
    new_evaluation.render(db)

elif page == "Revisar leitura":
    review.render(db)

elif page == "Análise das atividades":
    dashboard.activity_dashboard(db)

else:
    dashboard.render(
        db,
        page == "Evolução do aluno"
    )
