# Story 002: Best-of-three match

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-04

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 11`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The first side to win 2 rounds wins the match
- [ ] A 2-0 result ends the match with no third round
- [ ] A round ends when a castle falls
- [ ] Each new round resets units, structures, gold, upgrades, cooldowns and training queues
- [ ] A between-rounds screen shows who won the round and starts the next one
- [ ] The end screen appears only when the match is decided
- [ ] Play Again starts a new match at 0-0
- [ ] Main Menu clears the round tally

---

## Implementation Notes

- `Battle` stays one round; the round tally lives in the arena (`test_areana.gd`).
- `play_again()` reloads the scene and keeps state in a `static var`; the tally must survive that reload between rounds and be cleared for a new match.

---

## Out of Scope

- Story 003: the score display during play
- Story 004: levels

---

## Files

- `src/Test Scenes/test_areana.gd`
- `src/Test Scenes/test_areana.tscn`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: Test: waived at qa.level minimal. A retained screenshot of the between-rounds screen in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/fruit-faction/story-003-round-score.md`, `production/epics/fruit-faction/story-004-levels.md`

---

## Completion Notes
**Completed**: 2026-12-04
**Criteria**: 8/8 passing (none deferred; checked by script on the real scene, not by hand)
**Deviations**: ADVISORY: rounds to win is `ROUNDS_TO_WIN` in `test_areana.gd`, not in `data/config.csv`
**Test Evidence**: waived at qa.level minimal; screenshot `production/qa/evidence/story-002-best-of-three/01-between-rounds.png`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Between rounds the end screen is reused: "You win the round!" / "Enemy wins the round", which castle fell, no score or round number (`test_areana.gd`) · kept 2026-12-04
- Only a "Next Round" button between rounds, no Main Menu (`test_areana.gd`) · kept 2026-12-04
- Screen appears after 1.5 s, next round starts with no countdown, Play Again skips the start screen, match titles "You win!" / "Defeat" (`test_areana.gd`) · kept 2026-12-04
- Rounds to win is a script constant (2) (`test_areana.gd`) · kept 2026-12-04
