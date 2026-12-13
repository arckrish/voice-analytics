from i18n import tr, language_selector
import streamlit as st
from ui.components import complete,go
from product.auth import auth_mode, logout

def menu(db, principal):
    st.sidebar.title('🎙️ Voice Analytics')
    st.sidebar.caption(tr('ui.espaco_pedagogico'))
    language_selector()
    pending=sum(not complete(db,e) for e in db.rows('evaluations'))
    for group,items in [('VISÃO GERAL',[('Início',tr('ui.meu_painel.77d2a1e4'))]),('ORGANIZAÇÃO',[('Turmas',tr('ui.turmas.50344c51')),('Alunos',tr('ui.alunos.3f078d38')),('Atividades',tr('ui.atividades.4972e793'))]),('AVALIAÇÃO',[('Nova avaliação',tr('ui.nova_avaliacao.358e4b16')),('Revisar leitura',tr('ui.revisar_leituras_0', pending))]),('ACOMPANHAMENTO',[('Minha turma',tr('ui.minha_turma.9475a8b5')),('Evolução do aluno',tr('ui.evolucao_do_aluno.0184769e')),('Análise das atividades',tr('ui.analise_das_atividades.d74fdbbd'))])]:
        st.sidebar.caption(tr(group))
        for page,title in items: 
            st.sidebar.button(
                title,
                key='nav-'+page,use_container_width=True,type='primary' if st.session_state.page==page else 'secondary',
                on_click=go,
                args=(page,)
            )

        st.sidebar.divider()

    if auth_mode() == "oidc":
        st.sidebar.caption(tr("auth.authenticated_user"))

        st.sidebar.text(principal.name)

        st.sidebar.button(
            tr("auth.sign_out"),
            key="oidc-logout",
            use_container_width=True,
            on_click=logout
        )

    else:
        st.sidebar.warning(tr("auth.local_mode"))
