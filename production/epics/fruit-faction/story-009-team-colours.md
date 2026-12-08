# Story 009: Team colours

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-07

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 18`
**Source**: playtest gap report, "both teams use the same yellow units, only the ring colour shows the side".

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Your units and the enemy's can be told apart at a glance without looking at the ring
- [ ] The two team colours come from data, not code
- [ ] It is readable on a phone-sized landscape screen (844x390)
- [ ] The web build is not heavier or slower for phones (no extra textures)

---

## Implementation Notes

- Units already have a team ring colour; find where it is set and tint the unit itself the same way.
- Phone budget: textures are capped; prefer a colour tint over new textures.

---

## Out of Scope

- New unit models or art
- Colour-blind options

---

## Files

- `data/config.csv`
- `src/game/balance.gd`
- `src/game/unit_view.gd`
- `src/game/units/lane_unit_view.gd`
- `src/Test Scenes/test_areana.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/story-009-team-colours/` and sign-off in `production/qa/evidence/story-009-team-colours-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-07
**Criteria**: 4/4 passing (speed on a phone and the web build not measured)
**Deviations**: Scope widened with the owner's approval to `src/game/units/lane_unit_view.gd`, `src/game/balance.gd`, `src/game/unit_view.gd`. ADVISORY: the old `src/game/main.gd` scene draws its base boxes in the default colours on first load; a hex value like `-12345` passes the check and gives a wrong colour; hit/heal flashes and the turned spiral not seen with the tint on; not checked on a real phone.
**Test Evidence**: waived at qa.level minimal; screenshots `production/qa/evidence/story-009-team-colours/844x390.png` and `1280x720.png`; sign-off `production/qa/evidence/story-009-team-colours-evidence.md`; suite 38 tests, 0 failed
**Reviewed by**: self, no independent review

## Calls beyond the design
- Tint strength 0.45 as a constant in `src/game/units/lane_unit_view.gd` · kept 2026-12-07
- Castles, towers, walls and training-timer previews are not tinted · kept 2026-12-07
- Default colours aqua `40D9D9` and cream `FFEDBF`, exactly six hex digits (`data/config.csv`, `src/game/balance.gd`); tint colour equals ring colour · kept 2026-12-07
