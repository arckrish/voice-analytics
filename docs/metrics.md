# Metrics and interpretation

[Back to README](../README.md)

## Confirmed metrics

Let N be the number of words in normalized reference text, C the words confirmed without discrepancies, D confirmed discrepancies and T total recording duration in seconds. Pending = N − C − D. An assessment enters performance dashboards only when no reference words or additional occurrences remain unresolved.

| Metric | Calculation / meaning |
|---|---|
| Accuracy | 100 × C/N (%) |
| Words correct per minute (WCPM) | 60 × C/T; includes initial and final silence |
| Discrepancies per 100 words | 100 × D/N |
| Class coverage | 100 × active students with an assessment / active students |
| Review progress | resolved items / (N + additional occurrences) |
| Mean class accuracy | mean accuracy of each student's latest completed assessment in the group |
| Category prevalence | students with at least one confirmed occurrence / students with completed review in the dataset |
| Proportion by position | students with a discrepancy at that position / students with latest compatible assessment |

Fictional example: 20-word text, 18 correct, 2 discrepancies, 30-second recording and no additional pending items. Accuracy = 90%; WCPM = 36; discrepancies per 100 words = 10. If a word is still pending, do not present final accuracy. Confirmed insertions are not subtracted from C in the current accuracy formula; do not confuse accuracy with WER.

## Technical versus educational metrics

ASR produces hypotheses and probabilities not calibrated for phonetic confidence. Model agreement does not confirm reading. WER, when used in technical analysis, is (substitutions + omissions + insertions)/N and may exceed 100%. It is not teacher-confirmed accuracy. Acoustic metrics such as pitch, jitter, shimmer, HNR, formants and MFCC are exploratory and must not generate clinical labels or grades.

## Comparisons

- Only completed assessments, grouped by teacher-defined protocol.
- Duplicate recordings from the same student are deduplicated by SHA-256 in confirmed aggregates, retaining the most recent within the selection.
- Collective progress uses the same students with at least two distinct assessments; it does not compare classes with different compositions.
- Accuracy differences are expressed in percentage points: 80% to 90% = +10 pp.
- The vocabulary table uses confirmed occurrences of observed reading and opportunities for the word in the text.
- The individual profile contains overlapping dimensions (correct, without omissions, without other discrepancies), not a composite grade.

## Pauses and behavior

The engine records pauses between consecutive words with valid MFA localization when the gap is at least 150 ms. Punctuation compatibility is an exploratory rule based on original text. Partial coverage must be indicated. Pauses may reflect punctuation, breathing, planning or recording conditions; they are not errors in themselves. Adjacent repetitions in ASR are technical candidates. Hesitations and self-corrections are not reliably assessed, and comprehension is not measured.

## Categories and suggestions

Confirmed reference-word observations are grouped into omissions, possible consonant cluster reduction (e.g., Portuguese *prato/pato*) and other discrepancies. Reduction is a hypothesis based on a textual rule, not a phonological diagnosis. Recurrence requires at least two distinct recordings for the category. Suggestions include supported reading, guided word comparison and revisiting passages. No LLM generates these suggestions.

Do not use universal fluency bands, rankings or automated diagnosis. Zero occurrences means zero recorded in the dataset, not guaranteed absence of difficulty. Missing data must be represented as unavailable. Consider representativeness, context and linguistic variation.
