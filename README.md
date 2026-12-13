# Voice Analytics

Plataforma experimental de apoio à avaliação da leitura oral em português brasileiro. Combina reconhecimento de fala, processamento acústico, alinhamento temporal e revisão humana para apoiar professores e pedagogos no acompanhamento da alfabetização.

**Estado:** referência funcional MVP 5.2, com containerização em UBI9. Não é instrumento de diagnóstico clínico, classificação automática de estudantes ou avaliação de compreensão textual. O modo local não possui autenticação institucional.

## Funcionalidades

- Cadastro de turmas, alunos e atividades de leitura; preservação do histórico por arquivamento.
- Gravação pelo navegador ou envio de WAV (até 3 minutos e 50 MiB).
- Análise por dois modelos Whisper, evidências temporais e candidatos a divergências.
- Revisão pelo professor, reprodução de trechos e exportação de síntese em TXT.
- Painéis de turma, evolução individual e análise de atividades.
- Interface em português, inglês e espanhol; análise de fala em português.

## Arquitetura

```mermaid
flowchart LR
    A[Professor / navegador] --> B[Streamlit]
    B --> C[Pipeline Python 3.11]
    C --> D[Librosa / Praat / Silero VAD]
    C --> E[Whisper small e large-v2]
    E --> F[eSpeak NG / G2P]
    E --> G[MFA / Conda Python 3.14]
    D --> H[Motor pedagógico determinístico]
    F --> H
    G --> H
    H --> I[Revisão humana]
    I --> J[(SQLite e WAV)]
    J --> K[Painéis Plotly]
    K --> A
```

O DeepFilterNet integra a ferramenta experimental de redução de ruído, ativada explicitamente na CLI; o fluxo pedagógico de referência usa o áudio original. O MFA é chamado por subprocesso, não importado no Python da aplicação. Não há LLM ou agentes no fluxo atual.

## Dependências essenciais

| Camada | Tecnologia |
|---|---|
| Sistema | Linux x86_64, Python 3.11, libsndfile, eSpeak NG 1.52.0, certificados CA |
| IA | PyTorch 2.0.1 CPU, TorchAudio 2.0.2 CPU, Faster-Whisper 1.1.1, CTranslate2 4.6.0, Silero VAD 5.1.2, DeepFilterNet 0.5.6 |
| Acústica | NumPy 1.26.4, SciPy 1.11.4, Librosa 0.10.2.post1, Praat-Parselmouth 0.4.3 |
| Alinhamento | MFA 3.3.10, Conda separado com Python 3.14, modelos de português |
| Aplicação | Streamlit, Plotly, Pandas, PyArrow 19.0.1, python-dotenv, SQLite |
| Container | `registry.access.redhat.com/ubi9/python-314:9.9-1796922603` |

O `requirements.txt` consolidado é a referência das dependências Python. Não instale MFA nesse virtualenv. Consulte [instalação](docs/installation.md) para versões, configuração e dependências nativas.

## Início rápido — desenvolvimento local

Na raiz do repositório, com Python 3.11 e as dependências de sistema instaladas:

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m pip check
```

Instale o ambiente MFA e os três modelos conforme [instalação](docs/installation.md). Configure `LEIA_MFA` para um executável ou wrapper válido. O eSpeak NG precisa estar no PATH.

```bash
python -m streamlit run app_product.py --server.address 127.0.0.1 --server.port 8501
```

Acesse **http://localhost:8501** e permita o microfone. Crie uma turma, um aluno e uma atividade; grave ou envie um WAV, analise e revise a leitura.

## Build e execução em container

O Dockerfile de referência mantém o WORKDIR herdado `/opt/app-root/src`, aplica `dnf upgrade --security` antes da instalação de RPMs, usa um virtualenv Python 3.11 e um ambiente Conda separado para MFA. O eSpeak NG é compilado de fonte quando não disponível nos repositórios UBI.

```bash
podman build -f Dockerfile -t voice-analytics:5.2 .
podman volume create voice-analytics-data
podman volume create voice-analytics-cache
podman run -d --name voice-analytics \
  -p 127.0.0.1:8501:8501 \
  -v voice-analytics-data:/data/voice-analytics:Z,U \
  -v voice-analytics-cache:/data/cache:Z,U \
  voice-analytics:5.2
podman logs -f voice-analytics
```

Acesse http://localhost:8501, **não** http://0.0.0.0:8501. O endereço `0.0.0.0` é de escuta do servidor; não é um contexto seguro para captura de microfone no navegador. Para acesso remoto use HTTPS confiável ou túnel SSH. Não exponha o modo local publicamente.

Veja [containerização](docs/container.md) para build, wrapper, permissões, volumes, health check e OpenShift. Os comandos pressupõem o Dockerfile ajustado conforme esse guia.

## Testes

```bash
python -m unittest discover -s tests -v
```

Além dos testes unitários, execute uma avaliação completa e confirme persistência, microfone e revisão. Veja [validação](docs/testing.md).

## Documentação

| Guia | Conteúdo |
|---|---|
| [Arquitetura](docs/architecture.md) | Componentes, fluxo, IA e organização do código |
| [Instalação e configuração](docs/installation.md) | Ambiente local, modelos, versões e variáveis |
| [Containerização](docs/container.md) | UBI9, build, execução e OpenShift |
| [Manual de funcionalidades](docs/user-guide.md) | Passo a passo para professores |
| [Indicadores e interpretação](docs/metrics.md) | Fórmulas, denominadores e limitações |
| [Desenvolvimento](docs/development.md) | CLI, contratos de dados e internacionalização |
| [Testes e homologação](docs/testing.md) | Regressão, smoke tests e critérios de aceite |
| [Operação e solução de problemas](docs/troubleshooting.md) | Diagnóstico, logs e recuperação |
| [Segurança e privacidade](docs/security.md) | Dados de estudantes, limites e controles |
| [Evolução](docs/roadmap.md) | Histórico e próximos passos |

## Escopo desta documentação

Baseada nos patches de desenvolvimento até o MVP 5.2, requirements consolidado e decisões de containerização discutidas. A árvore final do repositório e o Dockerfile efetivamente executado não foram disponibilizados para inspeção; caminhos e comandos de container são a configuração de referência, não uma certificação do build. Os identificadores técnicos legados de configuração e persistência são mantidos para compatibilidade. Nenhum código ou banco é alterado por esta documentação.
