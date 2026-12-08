# Story 011: Ability effects for the other fruits

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 20`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Spell Caster: meteor shower shows falling meteors, mind control a dark swirl on the turned enemy, poison a green burst
- [ ] Healer: a soft green sparkle on the healed fruit, at most once a second per fruit
- [ ] Cloner: a flash and puff where the copy appears
- [ ] Archer: a power-up glow on the archer when booster or multi arrows start
- [ ] Twin Blader: an impact burst where the banana shot lands
- [ ] Worker: a dust puff when a wall or tower is finished
- [ ] No new effect on ordinary hits; damage, timings and ranges are unchanged
- [ ] Effects clear themselves and show in the web build in Discord and on a phone
- [ ] Each effect's source and terms are listed in `Assets/vfx/SOURCE.md`

---

## Implementation Notes

- Build on story 010's plugin setup; do not start until its web check passes.
- Effects mapped today: `effect_scenes` in `src/Test Scenes/test_areana.tscn` (`clone`, `explode`, `meteor_shower`, `mind_control`, `poison`).
- Signals: `Battle.effect`, `healed`, `ability_used`, `projectile_removed`, `unit_added`.
- CC0 candidates in the Effekseer samples: `MagicMeteo`, `MagicDark`, `MagicHeal1`, `PowerUp`, `hit_eff`. Samples with sound files crashed the plugin when the sound was missing.
- Match the effect to its pop frame: story 010's sample started 0.3 s late.

---

## Out of Scope

- Sound
- Effects on ordinary attacks
- Gameplay changes

---

## Files

- `src/Test Scenes/test_areana.gd`
- `src/Test Scenes/test_areana.tscn`
- `src/game/units/lane_unit_view.gd`
- `src/game/units/effekseer_burst.gd`
- `src/game/units/effekseer_burst.gd.uid`
- `src/game/units/juice_drops.tscn`
- `src/game/units/power_up.tscn`
- `src/game/units/banana_hit.tscn`
- `src/game/units/heal_sparkle.tscn`
- `src/game/units/dust_puff.tscn`
- `src/game/units/clone_puff.tscn`
- `src/game/units/poison_cloud.tscn`
- `src/game/units/meteor_blast.tscn`
- `src/game/units/mind_control_flash.tscn`
- `Assets/vfx/`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: Retained screenshot in `production/qa/evidence/` and sign-off in `production/qa/evidence/story-011-fruit-ability-effects-evidence.md`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fruit-faction/story-010-effekseer-bomber-explosion.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 9/9 passing (Multi Arrows, tower dust, Discord and phone: owner's report, no screenshot)
**Deviations**: Advisory: built before story 010's web check (owner's choice); a banana burst can show when its target already died
**Test Evidence**: `production/qa/evidence/story-011-fruit-ability-effects/` and `story-011-fruit-ability-effects-evidence.md`; tests waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- Only mind control, archer glow and banana hit use Effekseer, the rest Godot particles; meteors are orange ovals landing 0.3 s after damage (`src/game/units/*.tscn`) · kept 2026-12-09
- Archer glow is red and plays once at cast (`power_up.tscn`) · kept 2026-12-09
- Heal sparkle once per `heal_number_interval`, none on walls or towers (`test_areana.gd`) · kept 2026-12-09
- Enemy keeps its cream tint, yours has none; one juice colour per ability (`lane_unit_view.gd`, effect scenes) · kept 2026-12-09
