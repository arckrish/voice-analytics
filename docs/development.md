# Development and technical interfaces

[Back to README](../README.md)

## Running CLI tools

Activate the Python 3.11 virtual environment and configure the MFA wrapper. Use synthetic or authorized recordings. The CLI reproduces the stages without Streamlit. G2P/MFA output directories must be separate and new. Bash example from the repository root, with developer-prepared `sample.wav` and `reference.txt`:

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

Check `--help` for each script on the current branch; the revision supporting OOV dictionary generation may expose additional options. To explore noise reduction, run `python main.py sample.wav --denoise --output results/denoise-experiment` in a separate directory. Do not replace original audio with enhanced audio for educational assessment without renewed validation.

## Technical artifacts

| Stage | Main output |
|---|---|
| ASR/acoustics | `report.json`, `original/transcription.json`, `original/text_alignment.json`, charts and features |
| G2P | `g2p_report.json` (IPA candidates and textual differences) |
| MFA | `report.json`, `original/hypothesis/alignment.json`, `original/reference/alignment.json`, MFA logs |
| Education | `educational_report.json` (schema 4.0) |

Results may contain recognized text, paths, intervals and personal data. Do not commit real artifacts. The product pipeline uses temporary directories and removes them on exit; technical failure logs may not remain available. For investigation, reproduce via CLI with fictional audio and a persistent directory.

## Data contracts

The educational report contains `schema_version`, `reference`, `reference_tokens`, `audio_sha256`, `duration_seconds`, `models`, `occurrences`, `pauses`, `behavior_candidates` and quality metadata. Each word is identified by position (`word-0`, `word-1`, etc.), not merely by text. Insertions have their own IDs. The report represents machine evidence; human review is stored separately.

Illustrative review:

```json
{
  "word-0": {"status": "correct", "observed": ""},
  "word-1": {"status": "divergence", "observed": "[omissão]"},
  "word-2": {"status": "uncertain", "observed": ""}
}
```

States: `pending`, `correct`, `divergence`, `uncertain`. A discrepancy requires observed text or the omission marker. Review is stored as a set of decisions; this version has no immutable audit trail of every change.

## Persistence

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

The existing SQLite file is named `leia.sqlite3` for technical compatibility. Each assessment has `<id>/audio.wav` under `LEIA_DATA_DIR`. Do not rename the database or change its schema without migration. Dates are stored in UTC and converted to the display time zone. SHA-256 detects audio/report mismatches; it does not anonymize voices. WAV and database writes are not a single atomic transaction; monitor orphaned files after failures.

## Internationalization

`i18n/locales/{pt-BR,en-US,es-ES}.json` contains catalogs. `tr(key,*args)` uses the session language; `translate(key,language,*args)` works without Streamlit (the argument names here are illustrative). `source_keys.json` maps legacy messages and stable categories. Preserve keys and positional parameters across languages. Restart the server after editing catalogs (in-memory cache). Do not translate stored data, internal states, table names or the persisted omission marker. There is no Babel or audio translation.

## Changes and code review

Separate engine, UI and infrastructure changes. Preserve metric semantics and run regression tests before changing models, normalization or parameters. Document actual model versions, dependencies, hardware and runtime parameters. Do not introduce indicators without defining denominators, population, limitations and missing-data behavior. Do not rename existing technical variables without coordinated migration.
