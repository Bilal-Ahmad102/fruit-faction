# Story 010: Effekseer explosion for the Suicide Bomber

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 19`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] When a Suicide Bomber's fuse ends, on either side, an Effekseer explosion plays where it stood, replacing the current flash and juice drops
- [ ] The blast looks about as wide as the area it damages
- [ ] Each effect clears itself, and several bombers popping together each show one
- [ ] Damage, blast radius and fuse time are unchanged
- [ ] The effect shows in the web build inside Discord desktop
- [ ] The phone web build still loads and shows the effect
- [ ] The effect's source and usage terms are written down

---

## Implementation Notes

- Plugin: `effekseer/EffekseerForGodot4` releases (1.80.7 was the newest on 2026-12-07; 1.80.5.1 fixed a Godot 4.7 script error).
- Editor: `/home/bilal/Downloads/Effekseer1.80.8Linux/Effekseer1.80.8Linux/Tool/Effekseer`; command-line export works (`-cui -in <file> -e <out>`). The editor is newer than the plugin: check an exported effect loads.
- The renderer is `gl_compatibility`.
- `export_presets.cfg` has `variant/extensions_support=false`; the plugin's web build needs it on. Prove the web and Discord load first, before tuning the effect.
- If the web build cannot load the plugin, stop and tell the owner; the current effect stays.
- The current effect is `src/game/units/explosion.gd` / `.tscn`, chosen by the effect-scene setting in `src/Test Scenes/test_areana.gd`.

---

## Out of Scope

- Effects for mind control, healing, poison, meteor or castles
- Explosion sound
- Gameplay changes

---

## Files

- `src/game/units/bomber_explosion.gd`
- `src/game/units/bomber_explosion.gd.uid`
- `src/game/units/bomber_explosion.tscn`
- `src/Test Scenes/test_areana.tscn`
- `Assets/vfx/`
- `addons/effekseer/`
- `export_presets.cfg`
- `project.godot`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: Retained screenshot in `production/qa/evidence/` and sign-off in `production/qa/evidence/story-010-effekseer-bomber-explosion-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 7/7 passing (Discord desktop and phone: owner's report, no screenshot)
**Deviations**: Advisory: the new explosion has its own flash and juice (the criterion said it replaces them; owner asked for more juice)
**Test Evidence**: `production/qa/evidence/story-010-effekseer-bomber-explosion/` and `story-010-effekseer-bomber-explosion-evidence.md`; tests waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- ToonHit sample, slow start fast-forwarded (`bomber_explosion.gd`) · kept 2026-12-09
- Blast drawn 1.35x the radius setting (`burst_size`) · kept 2026-12-09
- Added flash, shockwave ring, juice and peel (`bomber_explosion.tscn`) · kept 2026-12-09
- Camera shake 0.45 for 0.4 s (`bomber_explosion.gd`) · kept 2026-12-09
