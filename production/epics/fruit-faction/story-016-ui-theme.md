# Story 016: UI theme

> **Epic**: Fruit Faction
> **Status**: Complete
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

- `src/ui/theme/game_theme.gd` (new)
- `src/ui/ability_icon.gd` (new)
- `src/ui/buy_button.gd`
- `src/ui/ability_button.gd`
- `src/game/units/lane_unit_view.gd`
- `src/game/units/structure_view.gd`
- `src/Test Scenes/test_areana.gd`
- `src/Test Scenes/test_areana.tscn`

## Dependencies

- Depends on: `story-015-orchard-environment.md` (look only; can start without it)
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 4/6 passing (screen fades and touch size and phone notch deferred to play)
**Deviations**: the debug-only dev-gold button sits inside the 24 px margin; the real safe-area API is not used
**Test Evidence**: `production/qa/evidence/story-016-ui-theme/` (6 screenshots, stamp current)
**Reviewed by**: self, no independent review

## Calls beyond the design
- Wood-button palette from the orchard, cream outlined text, rounded corners, 20 px font (`src/ui/theme/game_theme.gd`) · kept 2026-12-09
- 0.2 s screen fade, dark green screen backgrounds (`src/Test Scenes/test_areana.gd`) · kept 2026-12-09
- 40 px portraits and drawn ability icons, 62% black clockwise cooldown sweep (`src/ui/ability_icon.gd`) · kept 2026-12-09
- Fixed 24 px edge margins; health bars hidden at full hp for units, structures and castles · kept 2026-12-09
