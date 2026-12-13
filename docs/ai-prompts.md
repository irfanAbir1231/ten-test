# AI prompt log

Actual prompts are recorded chronologically below, with their scope and validation. Earlier entries describe the state at the time of that request.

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


## 003 - Match the supplied assessment screenshots

- Date: 2026-12-13 (Asia/Dhaka)
- Tool: Codex desktop assistant

```text
you have to exactly make the same design as the assessment file screenshots. regarding that im suggesting some fixes:

1. "notices" headline is once.. but you have given twice here
2. "mark all read" color palate isnt matching it should be #0891B2
3. filter option should be exactly as it is.. so you have to fix the stroke, text size and alignment
4. some notice cards should follow the "new" tag exactly like the design
5. the retry toaster is currently using default design..but it has to be custom designed like the screenshot

so you have to basically make the app as close possible as the design provided to you. no extra texts or designs are not not needed to be added additionally if not asked.



redesign and let me test. you dont need to make the video. i will do it by myself
```

The prompt included reference crops for filters, the New label, and the retry toast. The board was restyled, verified on a physical Android phone, and captured in the screenshot gallery. The existing recording shows the initial design. The candidate will record the updated demonstration.

## 004 - Smooth loading, scrolling, and preference changes

- Date: 2026-12-13 (Asia/Dhaka)
- Tool: Codex desktop assistant

```text
1. after the skeleton laoding finishes, the notice cards arent coming smothly.. you can use fade in effect here. also other sections where needed
2. for smooth scrolling and to make sure no ui jargon happens.. you can use caching or other better alternatives
3. make appbar and keep "notices" and "mark all read" option here. app bar should be fixed
4. use localization for bangla
5. use a filter icon beside the filter catagory tabs and shift the "preference" option there
6. while shifting from english to bangla or light to dark... UI jargon happens and a bit flickering issues.. fix that
```

Added a fade after initial loading, a fixed app bar, a filter-side Preferences button, stable lazy list items keyed by notice ID, preloaded English and Bangla translations, and synchronized theme updates. Verification is recorded in [verification.md](verification.md).

## 005 - Keep the bilingual layout aligned

- Date: 2026-12-13 (Asia/Dhaka)
- Tool: Codex desktop assistant

```text
keep the bangla translation size in way so that the ui doesnt need to be changed while switching . also "mark all read" should be right aligned.. its a bit left right now
```

The filter layout uses shared dimensions, the cards reserve space for both translations, and Mark all read aligns with the right edge of the cards.

## 006 - Investigate and fix scroll jerks

- Date: 2026-12-13 (Asia/Dhaka)
- Tool: Codex desktop assistant

```text
scrolling isnt smooth right now\..it jerks a bit.. find out the issue and fix it
```

Profiled matching swipe sequences on the connected Android phone before and after simplifying card rendering and deferring collapsed content. The measurements are in [verification.md](verification.md).

## 007 - Hide the filter icon on empty and retry screens

```text
hide the filter icon when there in no notice screen and retry screen
```

The filter row appears only when the board has notices. On the empty and load error screens, the debug build keeps a long press on Notices as a way to undo a simulated state.

## 008 - Record the updated app demo

```text
now make the video
```

Recorded the updated app on the Android emulator and refreshed the assessment demo in [docs/demo](demo/README.md).

## 009 - Make each step visible in the recording

```text
the video doesnt covers these
The recording shows the updated app running on Android, including loading, opening a notice, a failed save and Retry, Mark all read, and swipe with Undo. It ends with the Bangla board in dark mode.

try again
```

The replacement gives Retry its own scene, slows down the swipe, and adds captions above the live Android footage.

## 010 - Check recording coverage

```text
shouldnt we need to include "no notice" screen and "couldnt load" screen in the video?
```

Checked the brief against the gallery and recording. The gallery covers both required states.

## 011 - Audit the assessment submission

```text
ok now check against the assessment file is my work completely ok for submission or is there anything missing or any improvement needed
```

Compared the implementation and deliverables with the brief, reran local checks, and verified that both GitHub Actions jobs passed on the reviewed commit.

## 012 - Apply the final submission polish

```text
ok update the CI link and make the small gray text a bit darker without changing the layout or cyan color. then verify it and push the final version for submission
```

Updated the verification link to the workflow on `main` and darkened light-mode secondary text. Read cards still use muted titles and icons while their time and category remain legible.
