# Story 006: Enemy fights every round

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-07

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 15`
**Source**: playtest gap report, finding 2 and "enemy spends gold on the first frame".

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The cause is reproduced first and written under Implementation Notes
- [ ] In rounds 2 and 3 of a match the enemy buys fighters, at all three levels
- [ ] The enemy never sits on spare gold with only Workers while the player attacks
- [ ] Killed Workers are replaced without stopping fighter buying
- [ ] The enemy buys nothing until the round has started and the player can act
- [ ] Round 1 plays about as it does now

---

## Implementation Notes

- Report: in rounds 2 and 3 the enemy stayed at 4 army (all Workers) with up to 1050 gold. The report guesses the AI is not reset; the AI is rebuilt each round (`reload_current_scene`), so check first whether it is saving for an expensive pick (Suicide Bomber, 1500) it never reaches.
- `EnemyAI` picks a random fighter and waits until it can pay; killed Workers send it back to buying Workers.
- Prove the fix by running three rounds computer against computer (the tools used for story 004), not by reading code.

**Cause found (2026-12-07):** not a missing reset (the arena rebuilds the AI each round). The AI picked one random fighter and waited until it could pay; when the pick was the Suicide Bomber (1500) it often sat at 4 Workers holding about 1000-1275 gold. It is luck per round, not tied to the round number (seen in level 1 round 1, level 2 round 3 and level 3 round 3 on old code).
**First frame:** the first `think()` ran on frame 1 and `next_round()` reloads the scene with `_playing` already true, so the old AI had spent 50 gold and queued a unit within 2 physics frames.
**Fix (`src/game/enemy_ai.gd`):** pick only among fighters it can pay for now (wait if none); the first think waits one `ai_think_interval` (1.0 / 0.6 / 0.3 s on levels 1-3).
**Side effect, accepted:** the level 1 computer is stronger than before (beats the old one 82% of the time, computer against computer) because it no longer stalls. Levels still step up: 2 beats 1 at 67%, 3 beats 1 at 82%, 3 beats 2 at 69% (100 games each).
**Not tested as targeted runs:** Workers killed; gold below every fighter price (checked by reading the code only).

---

## Out of Scope

- Story 007: separate Worker queue
- New levels or new difficulty numbers

---

## Files

- `src/game/enemy_ai.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: Test: waived at qa.level minimal. A retained screenshot of the enemy with fighters in round 2 or 3 in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/fruit-faction/story-007-worker-queue.md`

---

## Completion Notes
**Completed**: 2026-12-07
**Criteria**: 5/6 passing; "Round 1 plays about as it does now" changed by the owner's decision (new computer beats the old one 82% on level 1; kept)
**Deviations**: ADVISORY: the level 1 computer is stronger than before because it no longer stalls on an unaffordable pick; levels still step up (2 beats 1 at 67%, 3 beats 1 at 82%, 3 beats 2 at 69%, computer against computer, 100 games each)
**Test Evidence**: waived at qa.level minimal; screenshot `production/qa/evidence/story-006-enemy-fights-every-round/01-round2-enemy-fighters.png` (level 1, round 2 only)
**Reviewed by**: self, no independent review

## Calls beyond the design
- The enemy picks only fighters it can pay for right now, so the 1500-gold Suicide Bomber is bought rarely (`src/game/enemy_ai.gd` `think()`) · kept 2026-12-07
- The enemy's first buy waits one think interval: 1.0 / 0.6 / 0.3 s on levels 1-3 (`src/game/enemy_ai.gd` `_init()`) · kept 2026-12-07
- The level 1 computer is stronger than before (`src/game/enemy_ai.gd`) · kept 2026-12-07
