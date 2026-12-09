# Story 016: UI theme

> **Epic**: Fruit Faction
> **Status**: Ready
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 25`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] One theme (font, button shapes, colours) is used on the home, profile, leaderboard, end and battle screens
- [ ] Buy buttons show a fruit portrait, the price and the training time
- [ ] The ability menu shows icons and a cooldown sweep
- [ ] Screens fade between each other
- [ ] Health bars are hidden at full health
- [ ] Buttons are large enough to touch, and nothing sits where a phone notch would be

---

## Implementation Notes

- Reuse the portraits in `src/ui/avatars/`. Build one `Theme` resource and apply it from the root control.
- Plan: `design/polish/04-polish.md` (Interface section). Best built after story 015, so it matches the art.

---

## Out of Scope

- Tutorial, loading screen, settings and pause menu, languages

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Files

- `src/ui/theme/` (new)
- `src/Test Scenes/test_areana.tscn`
- `src/Test Scenes/test_areana.gd`
- `src/ui/profile_page.gd`
- `src/ui/leaderboard_page.gd`

---

## Dependencies

- Depends on: `story-015-orchard-environment.md` (look only; can start without it)
- Unlocks: None
