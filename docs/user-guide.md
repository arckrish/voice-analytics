# User guide

[Back to README](../README.md)

## 1. Who is this tool for?

Teachers and educational specialists monitoring oral reading. The system helps organize assessments, locate excerpts for listening and track confirmed evidence. It does not replace teacher observation, measure comprehension or diagnose clinical difficulties.

## 2. First access

Open http://127.0.0.1:8501 locally or the HTTPS URL supplied by your institution. Allow microphone access if recording. The home screen (My dashboard) displays classes, active students, assessments and pending reviews, with shortcuts to assess, review and monitor progress. In OIDC mode, select Sign in and authenticate through Keycloak before accessing the dashboard. The sidebar displays your identity and provides Sign out. Local development mode has no individual login: use only fictional data. Records are scoped to the authenticated identity; records created in local mode are not automatically transferred.

## 3. Classes

Open **Classes**, expand the new registration section, enter a name (e.g., Class A) and register it. Use search to locate records. Open a class to edit its name or delete it after confirmation. Classes with linked students, including archived students, cannot be deleted.

## 4. Students

Open **Students**, enter name and class, and register. You can edit names and change classes for students without assessment history. Transfers of students with assessments are blocked to preserve historical context. Deleting a student with history archives the student; archived students are unavailable for new assessments and can be restored. Archiving does not erase recordings.

## 5. Activities

Open **Activities** and enter a title, reading text and comparable activity group. Fictional example:

| Field | Example |
|---|---|
| Title | Sentence reading — activity 1 |
| Text | O gato dorme no tapete. A menina abre a janela. |
| Group | Short sentences — protocol A |

The Portuguese sample means “The cat sleeps on the rug. The girl opens the window.” Keep the reading passage in Portuguese because speech analysis targets Brazilian Portuguese.

The group identifies activities with comparable level, conditions and administration protocol, defined by the teacher. Do not group very different texts merely to produce a chart. Existing activities cannot be edited in this version: create another activity to change the text. Deleting an activity with history archives it; restore if necessary.

## 6. New assessment

1. Open **New assessment**.
2. Select class, active student and active activity. Check the displayed text.
3. Choose WAV upload or recording. Use a quiet environment, comfortable microphone distance and one reader only.
4. To record, allow microphone access, start recording, ask the student to read and stop. To upload, select a WAV up to 3 minutes and 50 MiB.
5. Listen to the recording when playback is available; repeat if inaudible or another person is speaking.
6. Select the reading analysis action and wait. First analysis may take longer due to model loading. Do not submit repeatedly during processing.
7. After saving is confirmed, go to reading review.

The browser captures audio, not the container. If recording fails at `http://0.0.0.0:8501`, open `http://localhost:8501`. For remote access, use trusted HTTPS.

## 7. Review reading

Filter by class, student, activity and status (all, pending review or completed). Select the assessment and listen to the full recording. The screen shows reference words and possible additional words. Automatic flags indicate a need to check, not confirmed errors.

| Symbol | Meaning |
|---|---|
| ✓ | Confirmed without discrepancy |
| ! | Confirmed discrepancy |
| ? | Inconclusive |
| ⚑ | Pending, flagged by system |
| ○ | Pending, unflagged |

Select a word to listen to its excerpt when available. If localization is approximate or unavailable, listen to the complete audio. Choose a decision:

- **No discrepancy:** reading considered appropriate by the teacher.
- **Record discrepancy:** enter what was heard; if the word was omitted, select the omitted-word option. Confirm the discrepancy.
- **Unable to identify:** keep inconclusive when evidence is insufficient.
- **Return to pending:** reopen the decision for later review.

Review possible additional words as well. Confirm a discrepancy only if the insertion actually occurred; mark no discrepancy if the flag is unsupported. The progress bar includes reference words and additional occurrences.

After listening to the full recording, you can bulk-confirm remaining **unflagged and still pending** words by selecting the corresponding declaration. This does not automatically confirm flagged or inconclusive items. An assessment is completed only when all required items are resolved. If uncertain, do not force a decision merely to complete the progress bar.

The summary shows correct words, discrepancies, pending items, estimated pauses and confirmed metrics when completed. Use the educational summary download action to obtain a TXT file. Protect this file as personal data. Decisions can be reopened; this may remove the assessment from performance metrics until completed again.

## 8. My class

Select a class. The dashboard shows active students, assessment coverage, pending reviews, students without assessments and suggestions for reassessment based on a configurable interval (1–365 days, default 30). Coverage includes existing assessments, even pending ones; do not confuse it with confirmed performance.

Select a comparable activity group to view mean accuracy, words correct per minute, collective progress, difficulty map and student attention map. Current mean uses each student's latest completed assessment. Progress compares first and last assessments of the same students with at least two distinct recordings. Absence of evidence is neither zero nor a sign of difficulty.

Use the dashboard to plan support, not for rankings or automatic grading.

## 9. Student progress

Select class, student and comparable group. View latest accuracy, words correct per minute, completed assessment count, progress over time, first versus last assessment and relationship between speed and accuracy. Consult words to practice, reading profile, pauses and activity journey. Suggestions are based on rules and confirmed observations; they are not clinical prescriptions.

Example: if a word appeared in three opportunities and one discrepancy was confirmed, the table may show 1/3. Consider context and number of opportunities before interpreting recurrence. A single reading does not establish a pattern.

## 10. Activity analysis

Select class and activity. The dashboard uses each student's latest completed assessment compatible with the text. The heatmap displays discrepancies by word position in normalized text; repeated words at different positions are treated separately. Green means no discrepancy recorded in that dataset, not guaranteed mastery. The table indicates how many students showed a discrepancy at each position and the corresponding proportion.

Use this information to select passages for collective practice. A difficulty observed across several students may also reflect text complexity or administration conditions.

## 11. Language

The sidebar selector supports Portuguese, English and Spanish. Changing language affects labels, messages and charts; it does not translate names, registered texts or analyzed speech. Dates, numbers and time zone retain existing formatting. Save forms and decisions before changing language; the preference applies to the session.

## 12. Suggested routine

Prepare an appropriate activity, administer under comparable conditions, review every occurrence, consult dashboards, plan an intervention and repeat assessment when educationally appropriate. Assess reading comprehension through a separate activity. Respect regional varieties, accents and student context. See [metrics](metrics.md) and [privacy](security.md).
