# AI prompt log

Record actual prompts in chronological order. Append new entries during implementation; do not reconstruct a fictional history. This file starts with the planning request only. No application code has been implemented at this stage.

## 001 - Assessment review and implementation planning

- Date: 2026-12-13 (Asia/Dhaka)
- Tool: Codex desktop assistant
- Scope: Read the supplied assessment and create a requirement-complete implementation plan.
- Exact user prompt:

```text
iv provided you the assessment file of me. imagine you are the best candidate for this role, so make a implementation plan to implement this.also the ux have to be smooth. best github practice also. fullfill all the requirements and extra features that the assesment file requires so that i will be get selected at any cost
```

- Output: `IMPLEMENTATION_PLAN.md`, plus this initial prompt log.
- Validation: Extracted text from all four PDF pages and visually inspected a rendered contact sheet including the wireframes. Mapped mandatory and optional requirements to planned implementation and acceptance evidence. Consulted official Flutter, Riverpod, and GitHub documentation for SDK selection, automatic retries, and CI security.
- Status: Planning artifacts only; no app, Git commits, CI runs, screenshots of a working app, or runtime behavior has been delivered or verified.

## Future entry format

For each subsequent actual prompt record: sequential number, date, tool/model if known, exact prompt text, files or behavior affected, validation performed, and limitations. Include actual sub-agent prompts if any are used. No sub-agents were used for entry 001.

## 002 - Implement and connect the repository

- Date: 2026-12-13 (Asia/Dhaka)
- Tool: Codex desktop assistant
- Exact user prompt:

```text
now start the implementation
[https://github.com/irfanAbir1231/ten-test](https://github.com/irfanAbir1231/ten-test)
```

- Scope: Build the planned Flutter application, add meaningful Git milestones, connect the supplied repository, implement tests/CI, and prepare submission evidence.
- Work: Project bootstrap; current stable SDK isolation; Dio mock/repository/persistence; generated immutable models and controllers; bilingual themed notice UI; failure controls; requested bonuses; tests, CI, and documentation.
- Validation: See `verification.md` for executed commands and evidence. Early tests found large-text Bangla overflow and localization delegate compatibility issues, which were fixed. Android configuration was updated from the initial installed-SDK template to versions supported by Flutter 3.50.3.
- Disclosure: No sub-agents were used. Tool-call code edits were produced within this assistant session; no additional external AI prompts were sent.
