# Security, privacy and usage limitations

[Back to README](../README.md)

## Current status

`local` mode uses a fixed logical identity shared across sessions. It is not authentication or genuine isolation between teachers. Institutional configuration is not yet implemented; unsupported authentication values fail closed in the reference implementation. Do not publish the application on an open network or use real student data without appropriate institutional controls.

## Data processed

Names, school relationships, texts, voice recordings, transcripts, educational observations and dates. Voices and observations may identify students. Audio hashes do not anonymize recordings. Encryption at rest, anonymization, comprehensive audit trails and automated retention policies have not been demonstrated in the current implementation.

## Controls required before an institutional pilot

- Define purpose, legal basis, transparency and responsibilities with the institution and data protection officer, considering Brazil's LGPD and the best interests of children and adolescents.
- Minimize data, restrict access by role and class, implement institutional authentication and effective authorization.
- Use trusted HTTPS, protect PVCs, backups and exported reports; define retention and disposal including copies.
- Do not include recordings, databases, credentials or identifiable logs in Git, images or registries.
- Validate dependency and model security, pin versions and checksums, generate an SBOM and scan vulnerabilities before publication.
- Test non-root execution, arbitrary UIDs, least privilege and resource limits; avoid privileged mode.
- Define procedures for data subject rights, incidents and effective deletion. Functional archiving is not personal data deletion.

This list is engineering guidance, not a legal opinion or compliance declaration. The institution must assess applicable requirements.

## Educational limitations and bias

ASR and alignment models may fail with accents, ages, noise and speech variation. Human review is essential, and absence of detected discrepancies does not prove competence. Do not use results for diagnosis, punishment, ranking or high-impact automated decisions. Validate the tool with professionals and representative samples before broad adoption.

## Network and dependencies

Reference processing takes place within the application environment; no external LLM API is used in the pipeline. Package and model downloads require network access and involve external providers. Do not claim fully offline operation until tested with all models cached. If agents or external services are integrated later, review purpose, authorization, minimization, data transfer and exposure risks before sending student information.
