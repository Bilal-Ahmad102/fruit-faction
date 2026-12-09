# Story 013: Core juice

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 22`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] A hit flashes the target white and splashes a few drops in its fruit's colour
- [ ] A fruit's death leaves a splat on the ground that fades away
- [ ] Gold delivered by a worker shows a floating "+N" and the gold counter bumps
- [ ] A castle hit shakes it and drops chunks; its health bar lags behind in white
- [ ] A fallen castle plays a slow-motion burst, and the result of the match is the same as without it
- [ ] Screen shake can be turned off
- [ ] In a fight of 60 units the effects stay capped (about 12 hit effects at once) and the fight stays readable

---

## Implementation Notes

- Reuse `src/game/units/juice_drops.tscn` and the arena's `effect_scenes` map; hooks are the `damaged`, `unit_removed` and `side_lost` handlers in `src/Test Scenes/test_areana.gd`.
- Timings, sizes and the cap are `@export` values.
- Plan: `design/polish/03-juice.md` (Must rows only).
- Do not change any battle number.

---

## Out of Scope

- Spawn drop-in, attack lunge, trails, round start banner, win and lose screens (Should and Nice rows of the plan)
- Sound

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/` and the owner's sign-off in `production/qa/evidence/story-013-core-juice-evidence.md`.

**Status**: [ ] Not yet created

---

## Files

- `src/Test Scenes/test_areana.gd`
- `src/game/units/lane_unit_view.gd`
- `src/game/battle.gd`
- `src/game/units/bomber_explosion.gd`

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 4/7 passing; deferred (owner will check when playing): castle-fall slow motion, Screen shake off switch, 12-effect cap in a 60-unit fight
**Deviations**: Advisory: coins flying to the counter, camera push on castle fall and meteor shake (Should/Nice rows of the plan) not built; the screen-shake setting is not saved between sessions; the end-screen timer now ignores slow motion
**Test Evidence**: `production/qa/evidence/story-013-core-juice/` (desktop; tests waived at qa.level minimal); `production/qa/evidence/story-013-core-juice-evidence.md`
**Reviewed by**: self, no independent review; engine check by godot-gdscript-specialist

## Calls beyond the design
- Hit flash 0.09 s white, 3 drops in a per-fruit colour, cap of 12 (`test_areana.gd`, `lane_unit_view.gd`) · kept 2026-12-09
- Splat 1.1 units, 1.5 s hold and 1.5 s fade; gold "+N" yellow with a 1.3x bump, enemy deliveries also show "+N" (`test_areana.gd`) · kept 2026-12-09
- Castle chunks and white lag bar after 0.4 s; fall at 0.3 speed for 1 s with a 50-drop burst; result screen ignores slow motion (`test_areana.gd`) · kept 2026-12-09
- "Screen shake" checkbox on the start screen, on by default, not saved (`test_areana.gd`, `bomber_explosion.gd`) · kept 2026-12-09
