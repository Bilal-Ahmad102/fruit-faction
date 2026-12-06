# Story 005: Play in Discord on PC

> **Epic**: Fruit Faction
> **Status**: In Progress
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-07

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 14`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The web build loads inside Discord desktop as a Discord Activity
- [ ] A full match can be played with the mouse
- [ ] The right double-click unit menu and mind control targeting work
- [ ] The game fits the Activity window with no cut-off controls
- [ ] The phone web build still works
- [ ] The setup steps (developer application, HTTPS hosting) are written down

---

## Implementation Notes

- Check Discord's current Activity documentation before building; none of it is in this repo.
- The owner creates the Discord application and chooses the hosting. Keep any client secret out of the repo.

---

## Out of Scope

- Multiplayer
- Saving progress

---

## Files

- `export_presets.cfg`
- `docs/discord-setup.md`
- `build/web/` (re-exported, includes `discord-sdk.mjs`; not tracked in git)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: Test: waived at qa.level minimal. A retained screenshot of the game running in Discord in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: None
