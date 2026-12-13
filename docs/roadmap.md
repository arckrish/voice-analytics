# Evolução do projeto

[Voltar ao README](../README.md)

## Histórico funcional

| Etapa | Entrega |
|---|---|
| MVP 1.x | Análise acústica, VAD, redução de ruído opcional, visualizações |
| MVP 2.0/2.0.1 | ASR, comparação de modelos, qualidade temporal |
| MVP 2.1 | G2P e candidatos fonéticos |
| MVP 3.0 | Alinhamento forçado MFA e tratamento de vocabulário |
| MVP 4.0 | Consolidação de evidências e revisão pedagógica |
| MVP 5.0/5.1 | Produto Streamlit, SQLite, cadastros, revisão, dashboards |
| MVP 5.2 | Internacionalização e consolidação da interface |
| Containerização | UBI9, isolamento Python 3.11/MFA 3.14, volumes e execução local |

A containerização está em validação incremental; a captura por localhost foi confirmada pelo usuário. Não há certificação de produção ou homologação institucional registrada nesta documentação.

## Próxima etapa: prontidão institucional

Priorizar autenticação Keycloak/OIDC, autorização por perfil, segregação de dados, trilha de auditoria, retenção e exclusão, backup/restore, testes de segurança, observabilidade e homologação pedagógica. O modo local deve permanecer restrito. Preparar manifests OpenShift e automatizar builds reproduzíveis com CI/CD e análise de vulnerabilidades.

## Evoluções futuras

- Agentes de apoio ao professor: sugerir atividades, resumir evolução e auxiliar planejamento com evidências revisadas, sempre sujeitos à aprovação humana.
- Integrações com sistemas de gestão escolar, plataformas de aprendizagem e relatórios institucionais por contratos de API autenticados.
- Processamento assíncrono e filas para avaliações demoradas, limites de concorrência e eventual serviço MFA independente se houver gargalo comprovado.
- Persistência multiusuário e banco relacional gerenciado quando os requisitos de escala e concorrência justificarem.
- Avaliação contínua dos modelos em diferentes condições acústicas e perfis de fala, com monitoramento de qualidade e vieses.

Nenhum agente, LLM, integração escolar ou autenticação institucional é apresentado como funcionalidade já entregue. Antes de introduzir IA generativa, estabelecer avaliação de qualidade, limites de acesso, proteção contra vazamento de dados e revisão humana de recomendações.
