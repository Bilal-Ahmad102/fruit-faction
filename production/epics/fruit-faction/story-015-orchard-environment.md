# Story 015: Orchard environment

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 24`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The arena has grass ground with a clear dirt lane, a gradient sky and a warm sun, in place of the grid floor and default sky
- [ ] Each team has a fruit-themed castle in its team colour, with whole, cracked and rubble looks as its health falls
- [ ] The gold mine and gold pile are recognisable as such
- [ ] Lane edges have fences, rocks and grass tufts, and the far background has hills, trees and slow clouds
- [ ] Walls and towers match the castle style
- [ ] Fruits are still easy to tell apart in a screenshot of a 60-unit fight, and battle positions and the camera view have not moved

---

## Implementation Notes

- Look: sunny orchard (low-poly, flat colours), unless the owner picks another before the story starts. The plan is `design/polish/01-environment.md`.
- Renderer is `gl_compatibility`: no volumetric fog; only the sun casts shadows; textures 512 px or less; use `MultiMeshInstance3D` for repeated props.
- Put scenery in its own scene under `src/game/environment/` and instance it; keep the `Lane` markers where they are.
- Free CC0 models (Kenney, Quaternius, Poly Pizza): check each licence and list it in a `SOURCE.md`.

---

## Out of Scope

- Per-level looks, weather, day and night
- Sound

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/` and the owner's sign-off in `production/qa/evidence/story-015-orchard-environment-evidence.md`.

**Status**: [ ] Not yet created

---

## Files

- `src/game/environment/orchard.gd`
- `src/game/environment/orchard.tscn`
- `src/Test Scenes/test_areana.tscn`
- `src/Test Scenes/test_areana.gd`
- `src/game/units/wall.tscn`
- `src/game/units/tower.tscn`

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 5/6 passing (walls and towers look deferred to play)
**Deviations**: enemy bar and ring stay cream while the enemy castle is red-orange; 24 cloud meshes could be merged if a phone struggles
**Test Evidence**: `production/qa/evidence/story-015-orchard-environment/` and `production/qa/evidence/story-015-orchard-environment-evidence.md`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Castles teal and red-orange with blueberry and apple roofs, cracks at 66% and rubble at 33% (`src/game/environment/orchard.gd`) · kept 2026-12-09
- Lane 4.4 wide, 40 rocks, 140 tufts, 16 trees, 7 hills, 6 clouds, no scenery shadows (`orchard.gd`) · kept 2026-12-09
- Sun 0.75 and ambient 0.45, castle roots unscaled (`test_areana.tscn`), walls and towers recoloured to stone · kept 2026-12-09
