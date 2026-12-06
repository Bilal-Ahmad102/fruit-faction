# Story 008: Army count and queue progress

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-07

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 17`
**Source**: playtest gap report, findings 4 and 5.

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The Army number shows units that have spawned, for both sides
- [ ] The player can see how many units are still queued
- [ ] Each queued unit shows its time left (bar or countdown)
- [ ] Each buy button shows how many of that type are queued
- [ ] On a phone-sized landscape screen (844x390) and at 1280x720 it is readable and covers no buy button, score or gold

---

## Implementation Notes

- Today Army counts a unit the moment gold is paid, and a button reads "(+1)" plus its base train time, so "Train 10s" can really mean 49 s.
- The 140 and 20-per-type limits keep counting queued units (story 007); only the number on screen changes.
- Build on story 007's queues so the display matches how training works.

---

## Out of Scope

- Story 007: how the queues work
- Cancelling queued units

---

## Files

- `src/Test Scenes/test_areana.gd`
- `src/ui/buy_button.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fruit-faction/story-007-worker-queue.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-07
**Criteria**: 5/5 passing
**Deviations**: ADVISORY: head timers are small and tight at 844x390, outer timers cropped at 1280x720 (camera, already so); not checked: countdown after a Worker finishes and a fighter takes over, and queues longer than four per row. `src/ui/buy_button.gd` was edited beyond the story's file list with the owner's approval.
**Test Evidence**: waived at qa.level minimal; screenshots `production/qa/evidence/story-008-queue-progress/queue-844x390.png` and `queue-1280x720.png`; suite 38 tests, 0 failed
**Reviewed by**: self, no independent review

## Calls beyond the design
- The Army label shows spawned units first, then " (+N)" for queued ones, Workers included, on both sides (`src/Test Scenes/test_areana.gd` `_process`) · kept 2026-12-07
- Head timers: live countdown for Workers and the training fighter; waiting fighters show their full time in whole seconds, dimmed to half (`src/Test Scenes/test_areana.gd` `_show_training`) · kept 2026-12-07
- Buttons: Workers always "Train Ns"; fighters "Ready Ns" when fighters are queued ahead (`src/ui/buy_button.gd`) · kept 2026-12-07
