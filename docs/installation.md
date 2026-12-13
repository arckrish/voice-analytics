# Instalação e configuração

[Voltar ao README](../README.md)

## Pré-requisitos

Linux x86_64, Python 3.11, Conda/Miniforge, acesso aos repositórios de pacotes e modelos, espaço em disco para dois ambientes e modelos Whisper (especialmente large-v2). Não há mínimo de RAM ou CPU homologado; dimensione com gravações representativas. A configuração de referência é CPU, sem GPU obrigatória.

Em Fedora, se disponíveis nos repositórios da distribuição:

```bash
sudo dnf install -y python3.11 libsndfile espeak-ng ffmpeg
```

FFmpeg é ferramenta complementar; Faster-Whisper utiliza PyAV. Compiladores e cabeçalhos podem ser necessários se não houver wheels. Em UBI9, eSpeak NG não foi encontrado nos repositórios habilitados; consulte [containerização](container.md). Não misture RPMs Fedora com UBI9.

## Ambiente Python

```bash
python3.11 -m venv .venv
source .venv/bin/activate
python --version
python -m pip install -r requirements.txt
python -m pip check
```

Não é necessário atualizar pip, setuptools e wheel indiscriminadamente. Se a instalação falhar por ferramenta de build, fixe uma versão compatível e registre a mudança. Use o requirements consolidado, não os arquivos parciais históricos.

| Pacote | Versão de referência |
|---|---|
| numpy | 1.26.4 |
| scipy | 1.11.4 |
| soundfile | 0.12.1 |
| librosa | 0.10.2.post1 |
| praat-parselmouth | 0.4.3 |
| matplotlib | 3.8.4 |
| packaging | 23.0 |
| deepfilternet | 0.5.6 |
| torch / torchaudio | 2.0.1+cpu / 2.0.2+cpu |
| silero-vad | 5.1.2 |
| onnxruntime | 1.20.1 |
| faster-whisper | 1.1.1 |
| ctranslate2 | 4.6.0 |
| streamlit | >=1.40,<1.46 |
| pandas | >=2,<3 |
| plotly | >=5.24,<7 |
| pyarrow | 19.0.1 |
| python-dotenv | >=1,<2 |

O requirements inclui o índice adicional `https://download.pytorch.org/whl/cpu`. Preserve NumPy 1.26.4 e Packaging 23.0 por compatibilidade com a stack validada. Não instale a stack de aplicação em Python 3.14. As faixas de versões não são lock completo; após validar, registre `python -m pip freeze > requirements.lock.txt`.

## MFA isolado

```bash
conda create -n voice-mfa -c conda-forge --strict-channel-priority \
  python=3.14 montreal-forced-aligner=3.3.10 -y
conda run -n voice-mfa mfa version
conda run -n voice-mfa mfa model download acoustic portuguese_mfa
conda run -n voice-mfa mfa model download dictionary portuguese_brazil_mfa
conda run -n voice-mfa mfa model download g2p portuguese_brazil_mfa
```

A combinação Python 3.14/MFA foi relatada como funcional localmente; a resolução em uma instalação nova depende dos pacotes disponíveis. Se necessário, exporte o ambiente funcional em vez de alterar versões ao acaso:

```bash
conda env export -n voice-mfa --no-builds > environment-mfa.yml
conda list -n voice-mfa --explicit > mfa-linux-64.lock.txt
```

O lock explícito é específico da plataforma e não inclui os modelos baixados. Registre versões e checksums dos modelos separadamente. Remova caminhos pessoais do YAML antes de versionar.

Crie `run-mfa.sh` conforme [containerização](container.md), se ainda não existir. Localmente:

```bash
export CONDA_HOME="$(conda info --base)"
chmod +x run-mfa.sh
./run-mfa.sh version
./run-mfa.sh model list acoustic
./run-mfa.sh model list dictionary
./run-mfa.sh model list g2p
espeak-ng -q --ipa -v pt-br dificuldades
```

Baixar o modelo G2P não garante que o script de alinhamento o utilize: confirme a opção/variável de configuração na revisão atual do script e teste palavras fora do dicionário.

## Variáveis de ambiente

Exemplo `.env` local (substitua caminhos conforme necessário):

```dotenv
LEIA_DATA_DIR=.leia-data
LEIA_TIMEZONE=America/Maceio
LEIA_DEFAULT_LANGUAGE=pt-BR
LEIA_AUTH_MODE=local
LEIA_AI_PYTHON=.venv/bin/python
LEIA_MFA=./run-mfa.sh
LEIA_MFA_DICTIONARY=portuguese_brazil_mfa
LEIA_MFA_MODEL=portuguese_mfa
LEIA_MFA_G2P_MODEL=portuguese_brazil_mfa
```

| Variável | Finalidade |
|---|---|
| `LEIA_DATA_DIR` | Raiz de persistência; padrão local `.leia-data` |
| `LEIA_TIMEZONE` | Fuso de exibição; armazenamento em UTC |
| `LEIA_DEFAULT_LANGUAGE` | pt-BR, en-US ou es-ES |
| `LEIA_AUTH_MODE` | Somente `local` implementado |
| `LEIA_AI_PYTHON` | Interpretador dos subprocessos; padrão `sys.executable` |
| `LEIA_MFA` | Executável único ou wrapper; não uma string de comando com argumentos |
| `LEIA_MFA_DICTIONARY` | Dicionário MFA |
| `LEIA_MFA_MODEL` | Modelo acústico MFA |
| `LEIA_MFA_G2P_MODEL` | Modelo G2P na revisão com suporte a OOV; verificar consumo efetivo |
| `CONDA_HOME`, `MFA_ENV` | Localização do Conda e nome do ambiente no wrapper |
| `MFA_ROOT_DIR` | Diretório de trabalho/modelos MFA |
| `HF_HOME`, `TORCH_HOME`, `XDG_CACHE_HOME` | Cache dos modelos e bibliotecas |
| `MPLCONFIGDIR` | Cache gravável do Matplotlib |

As variáveis técnicas existentes mantêm seus nomes por compatibilidade. O `.env` não deve ser versionado; mantenha um `.env.example` sem segredos. Prefira caminhos absolutos em container. O pipeline de referência usa CPU int8 e quatro threads por ASR; esses valores estão no código e não são variáveis de ambiente documentadas.

## Inicialização

```bash
.venv/bin/python -m streamlit run app_product.py --server.address 127.0.0.1 --server.port 8501
```

A primeira avaliação pode baixar modelos e demorar. Verifique o cache, conexão e espaço em disco. Acesse http://localhost:8501. Para validação completa veja [testes](testing.md).
