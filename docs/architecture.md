# Arquitetura

[Voltar ao README](../README.md)

## Responsabilidades e limites

Voice Analytics transforma uma gravação de leitura de um texto conhecido em evidências para revisão pedagógica. O sistema não determina sozinho se uma criança pronunciou corretamente um fonema. O professor escuta, interpreta e confirma as ocorrências. A interface esconde detalhes técnicos que não ajudam a decisão pedagógica.

```mermaid
sequenceDiagram
    actor P as Professor
    participant UI as Streamlit
    participant O as Pipeline Python 3.11
    participant ASR as Whisper
    participant G as eSpeak NG
    participant M as MFA / Python 3.14
    participant E as Motor pedagógico
    participant S as SQLite + WAV
    P->>UI: Seleciona atividade e envia WAV
    UI->>O: Áudio e referência
    loop small e large-v2
        O->>ASR: Transcrição sem prompt de referência
        ASR-->>O: Texto e timestamps estimados
        O->>G: Texto esperado e hipótese
        G-->>O: Candidatos fonéticos
        O->>M: Áudio e textos para alinhamento
        M-->>O: Intervalos de palavras e fonemas
    end
    O->>E: Evidências e VAD
    E-->>UI: Relatório de candidatos
    UI->>S: Salva relatório e áudio original
    P->>UI: Escuta e confirma decisões
    UI->>S: Persiste revisão
    S-->>UI: Indicadores e histórico
```

## Componentes de IA e processamento

| Componente | Tipo | Papel |
|---|---|---|
| Silero VAD | Modelo neural | Detectar regiões de fala e apoiar validação temporal |
| Whisper small / large-v2 | Modelos neurais ASR | Transcrever independentemente em português |
| Faster-Whisper / CTranslate2 | Runtime de inferência | Executar ASR em CPU int8, quatro threads por chamada |
| DeepFilterNet | Modelo neural | Redução de ruído opcional na CLI experimental |
| MFA / Kaldi | Modelo acústico e alinhamento forçado | Estimar intervalos condicionados ao texto informado |
| eSpeak NG | Motor G2P baseado em regras | Converter palavras em candidatos IPA; não escuta áudio |
| Librosa, SciPy, NumPy, Praat | Processamento de sinais | RMS, pitch, espectro, MFCC, formantes e características vocais |
| Motor educacional | Regras determinísticas | Consolidar evidências, candidatos e métricas revisadas |
| Streamlit / Plotly | Aplicação | Formulários, revisão, gráficos e relatórios |

## Fluxo de áudio

1. Validar WAV, duração positiva até 180 s e tamanho até 50 MiB.
2. Carregar e normalizar a representação do sinal para análise mono a 16 kHz, preservando a gravação original.
3. Extrair características acústicas e temporais; comparar VAD por energia e neural na ferramenta técnica.
4. Transcrever com os dois modelos, idioma `pt`, timestamps por palavra, sem prompt com o texto esperado. O texto de referência entra na comparação posterior.
5. Normalizar texto e alinhar sequências para localizar igualdade, substituição, omissão e inserção.
6. Executar G2P e MFA; a hipótese e a referência são alinhadas separadamente. A cobertura do dicionário deve ser verificada; G2P do MFA para palavras fora do vocabulário é diferente do eSpeak NG.
7. Consolidar o relatório, verificando hash, duração e compatibilidade das sequências. Se a localização MFA não for confiável, usar timestamp ASR apenas com correspondência e qualidade temporal verificadas; caso contrário não apresentar trecho como seguro.
8. Salvar áudio e relatório; registrar decisões humanas e gerar agregações.

O pipeline de produto executa `main.py` sem `--denoise`. A redução de ruído é uma opção experimental, não uma etapa obrigatória da avaliação. O motor de referência utiliza o áudio original. Não há reconhecimento independente de fonemas nem prova de que um alinhamento correto implique pronúncia correta.

## Organização lógica do código

| Caminho | Responsabilidade |
|---|---|
| `app_product.py` | Inicialização, configuração e navegação do produto |
| `main.py` | CLI de análise acústica e ASR |
| `analyze_g2p.py`, `analyze_alignment.py`, `analyze_education.py` | Etapas linguística, temporal e educacional |
| `audio/`, `analysis/`, `config/` | Entrada, VAD, sinal e parâmetros |
| `linguistic/` | ASR, normalização, comparação e alinhamento |
| `educational/engine.py` | Consolidação e métricas confirmadas |
| `product/` | Orquestração, persistência, identidade e agregações |
| `ui/pages/`, `ui/` | Telas, navegação, componentes e gráficos |
| `i18n/` | Catálogos e tradução |
| `reporting/`, `visualization/` | Artefatos técnicos e gráficos exploratórios |
| `tests/` | Testes automatizados |

## Implantação

```mermaid
flowchart TB
    B[Navegador / microfone] -->|HTTP localhost ou HTTPS| S
    subgraph UBI9[Container UBI9]
      S[Streamlit / Python 3.11] -->|subprocess| M[MFA / Conda Python 3.14]
      S -->|CLI| G[eSpeak NG]
      S --> C[Cache de modelos]
      S --> D[SQLite e WAV]
    end
    C --> V1[(Volume cache)]
    D --> V2[(Volume dados)]
```

Um container é suficiente para a etapa atual. Dois interpretadores não conflitam quando a comunicação usa CLI e arquivos. O ambiente Conda tem dependências nativas próprias; evite misturar `PYTHONPATH`, `PYTHONHOME` e `LD_LIBRARY_PATH`. Escala independente do MFA e serviço de inferência são evoluções possíveis, não requisitos atuais.

## Persistência e ciclo de vida

As tabelas `classes`, `students`, `activities`, `evaluations` mantêm vínculos e identidade lógica do proprietário. O banco contém relatório e revisão JSON; a gravação fica em um subdiretório por avaliação. A identidade local é compartilhada e não constitui autenticação. A exclusão de aluno ou atividade com histórico arquiva o registro; não equivale a apagar dados pessoais. Consulte [segurança](security.md).
