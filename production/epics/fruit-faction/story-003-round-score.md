# Story 003: Round score

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-04

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 13`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The score is rounds won, shown as "You – Enemy" during play
- [ ] It updates when a round ends
- [ ] The between-rounds screen shows it
- [ ] The end screen shows the final score
- [ ] On a phone-sized landscape screen it is readable and covers no buy button

---

## Implementation Notes

- Read the round tally from story 002; keep no second copy.

---

## Out of Scope

- Story 002: round flow

---

## Files

- `src/Test Scenes/test_areana.gd`
- `src/Test Scenes/test_areana.tscn`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fruit-faction/story-002-best-of-three.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-04
**Criteria**: 5/5 passing (none deferred; not viewed on a real phone)
**Deviations**: ADVISORY: score text is hardcoded English (no localization setup)
**Test Evidence**: `production/qa/evidence/story-003-round-score/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- "You 1 – 0 Enemy" on every screen, no "Final" prefix (`test_areana.gd`) · kept 2026-12-04
- Top centre in play; larger, between detail line and buttons on result screens; white with black outline (`test_areana.tscn`) · kept 2026-12-04
- Shows 0 – 0 before any round, updates when a castle falls, no animation or sound (`test_areana.gd`) · kept 2026-12-04
- The unit ability menu can cover the HUD score while open (`test_areana.tscn`) · kept 2026-12-04
