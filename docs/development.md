# Desenvolvimento e interfaces técnicas

[Voltar ao README](../README.md)

## Execução das ferramentas CLI

Ative o virtualenv Python 3.11 e configure o wrapper MFA. Utilize gravações sintéticas ou autorizadas. A CLI permite reproduzir as etapas sem Streamlit. Os diretórios de saída G2P/MFA devem ser separados e novos. Exemplo Bash a partir da raiz, com `sample.wav` e `reference.txt` preparados pelo desenvolvedor:

```bash
export MPLBACKEND=Agg
export LEIA_MFA="$(pwd)/run-mfa.sh"
OUT="results/experiment-$(date +%Y%m%d-%H%M%S)"
for model in small large-v2; do
  python main.py sample.wav --asr --asr-model "$model" \
    --asr-device cpu --asr-compute-type int8 --asr-cpu-threads 4 \
    --reference-file reference.txt --output "$OUT/asr/$model" || exit 1
  python analyze_g2p.py "$OUT/asr/$model" --output "$OUT/g2p/$model" || exit 1
  python analyze_alignment.py "$OUT/asr/$model" --audio sample.wav \
    --output "$OUT/mfa/$model" --mfa "$LEIA_MFA" \
    --dictionary portuguese_brazil_mfa --model portuguese_mfa || exit 1
done
python analyze_education.py --asr "$OUT/asr" --g2p "$OUT/g2p" \
  --mfa "$OUT/mfa" --audio sample.wav --output "$OUT/education"
```

Confira `--help` de cada script na branch atual; a revisão com geração de dicionário OOV pode expor opções adicionais. Para explorar redução de ruído, execute `python main.py sample.wav --denoise --output results/denoise-experiment` em diretório separado. Não substitua o áudio original pelo aprimorado para a avaliação pedagógica sem nova validação.

## Artefatos técnicos

| Etapa | Saída principal |
|---|---|
| ASR/acústica | `report.json`, `original/transcription.json`, `original/text_alignment.json`, gráficos e features |
| G2P | `g2p_report.json` (candidatos IPA e diferenças textuais) |
| MFA | `report.json`, `original/hypothesis/alignment.json`, `original/reference/alignment.json`, logs MFA |
| Educação | `educational_report.json` (schema 4.0) |

Os resultados podem incluir texto reconhecido, caminhos, intervalos e dados pessoais. Não versionar artefatos reais. O pipeline de produto usa diretórios temporários e remove-os ao sair; logs técnicos de falha podem não permanecer disponíveis. Para investigação, reproduza via CLI com áudio fictício e diretório persistente.

## Contratos de dados

Relatório educacional contém `schema_version`, `reference`, `reference_tokens`, `audio_sha256`, `duration_seconds`, `models`, `occurrences`, `pauses`, `behavior_candidates` e metadados de qualidade. Cada palavra é identificada por posição (`word-0`, `word-1` etc.), não apenas por texto. Inserções possuem IDs próprios. O relatório é evidência de máquina, e a revisão humana é armazenada separadamente.

Exemplo ilustrativo de revisão:

```json
{
  "word-0": {"status": "correct", "observed": ""},
  "word-1": {"status": "divergence", "observed": "[omissão]"},
  "word-2": {"status": "uncertain", "observed": ""}
}
```

Estados: `pending`, `correct`, `divergence`, `uncertain`. Divergência requer texto observado ou marcador de omissão. A revisão é gravada como conjunto de decisões; não há trilha de auditoria imutável de cada alteração nesta versão.

## Persistência

```mermaid
erDiagram
    CLASSES ||--o{ STUDENTS : contains
    STUDENTS ||--o{ EVALUATIONS : performs
    ACTIVITIES ||--o{ EVALUATIONS : defines
    CLASSES { string id PK
      string owner
      string name }
    STUDENTS { string id PK
      string class_id FK
      string owner
      string name
      int archived }
    ACTIVITIES { string id PK
      string owner
      string title
      string text
      string protocol
      int archived }
    EVALUATIONS { string id PK
      string student_id FK
      string activity_id FK
      string owner
      string created
      string report
      string review }
```

O arquivo SQLite existente chama-se `leia.sqlite3` por compatibilidade técnica. Cada avaliação possui `<id>/audio.wav` sob `LEIA_DATA_DIR`. Não renomeie o banco ou altere o esquema sem migração. Datas são UTC no armazenamento e convertidas para o fuso de exibição. O SHA-256 permite detectar incompatibilidade entre áudio e relatório, não anonimizar a voz. A escrita do WAV e do banco não é uma transação atômica conjunta; monitore arquivos órfãos após falhas.

## Internacionalização

`i18n/locales/{pt-BR,en-US,es-ES}.json` mantém catálogos. `tr(chave,*args)` usa idioma da sessão; `translate(chave,idioma,*args)` funciona sem Streamlit. `source_keys.json` mapeia mensagens legadas e categorias estáveis. Preserve chaves e parâmetros posicionais em todos os idiomas. Reinicie o servidor após editar catálogos (cache em memória). Não traduza dados cadastrados, estados internos, nomes de tabelas ou o marcador de omissão persistido. Não há Babel nem tradução do áudio.

## Alterações e revisão de código

Separe mudanças no motor, UI e infraestrutura. Preserve a semântica das métricas e execute regressão antes de alterar modelos, normalização ou parâmetros. Documente versões efetivas de modelos, dependências, hardware e parâmetros de execução. Não introduza novos indicadores sem definir denominadores, população, limites e comportamento quando faltam dados. Não altere o nome de variáveis técnicas existentes sem migração coordenada.
