# Project roadmap

[Back to README](../README.md)

## Functional history

| Stage | Deliverable |
|---|---|
| MVP 1.x | Acoustic analysis, VAD, optional noise reduction, visualizations |
| MVP 2.0/2.0.1 | ASR, model comparison, temporal quality |
| MVP 2.1 | G2P and phonetic candidates |
| MVP 3.0 | MFA forced alignment and vocabulary handling |
| MVP 4.0 | Evidence consolidation and educational review |
| MVP 5.0/5.1 | Streamlit product, SQLite, record management, review, dashboards |
| MVP 5.2 | Internationalization and interface consolidation |
| MVP 6.0 | Keycloak/OIDC login, logout and identity-scoped persistence |
| Containerization | UBI9, Python 3.11/MFA 3.14 isolation, volumes and local execution |

Containerization is undergoing incremental validation; localhost recording was confirmed by the user. No production certification or institutional acceptance is recorded in this documentation.

## Next stage: institutional readiness

Validate Keycloak/OIDC authentication and prioritize role-based authorization, institutional data segregation, audit trails, retention and deletion, backup/restore, security testing, observability and educational validation. Local mode must remain restricted. Prepare OpenShift manifests and automate reproducible builds with CI/CD and vulnerability scanning.

## Future developments

- Teacher support agents: suggest activities, summarize progress and assist planning using reviewed evidence, always subject to human approval.
- Integrations with school management systems, learning platforms and institutional reporting through authenticated API contracts.
- Asynchronous processing and queues for lengthy assessments, concurrency limits and a possible independent MFA service if a bottleneck is demonstrated.
- Multi-user persistence and a managed relational database when scale and concurrency requirements justify them.
- Continuous model evaluation across acoustic conditions and speech profiles, with quality and bias monitoring.

No agent, LLM or school integration is presented as an already delivered feature. OIDC integration is documented, but institutional acceptance and RBAC remain pending. Before introducing generative AI, establish quality evaluation, access boundaries, data leakage protection and human review of recommendations.
