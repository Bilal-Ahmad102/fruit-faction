# Story 004: Levels with a harder computer

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-04

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 12`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] There are 3 levels
- [ ] Each level's computer settings come from a data file, not code
- [ ] Level 1 plays like today's computer
- [ ] Each later level is harder than the one before, using the `ai_*` settings
- [ ] Winning a match moves to the next level; losing replays the same one
- [ ] Winning level 3 keeps you on level 3
- [ ] The current level is shown on screen
- [ ] The level returns to 1 when the game is closed (saving is out of scope)

---

## Implementation Notes

- `EnemyAI` reads `ai_*` from `battle.bal.cfg`; give levels their own values without changing the player's rules.
- Validate any new data in `balance.gd`, as the other tables are.

---

## Out of Scope

- New maps or scenery
- Saving progress

---

## Files

- `data/levels.csv`
- `data/levels.csv.import`
- `src/game/balance.gd`
- `src/game/battle.gd`
- `src/game/enemy_ai.gd`
- `src/Test Scenes/test_areana.gd`
- `src/Test Scenes/test_areana.tscn`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: Test: waived at qa.level minimal. A retained screenshot showing the level on screen in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fruit-faction/story-002-best-of-three.md`
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-04
**Criteria**: 8/8 passing (none deferred; difficulty measured computer-vs-computer only, not played by a person)
**Deviations**: ADVISORY: levels 2-3 are harder through `ai_gold_per_dig_bonus`, so the computer does not play by the player's rules; "Level N" text is hardcoded English
**Test Evidence**: waived at qa.level minimal; screenshots in `production/qa/evidence/story-004-levels/`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Computer gold per dig +0 / +7 / +20 by level; think time 1.0 / 0.6 / 0.3 s and towers 1 / 2 / 3 kept although they made no measurable difference (`data/levels.csv`) · kept 2026-12-04
- "Level N" in small text under the score, top centre (`test_areana.tscn`) · kept 2026-12-04
- End screen shows the level just played, no "next level" wording, button stays "Play Again" (`test_areana.gd`) · kept 2026-12-04
- Main Menu keeps the level; a web page reload returns to level 1; a win advances even with the computer off; level count is the number of rows; `config.csv` `ai_*` no longer affect the live game (`test_areana.gd`, `data/levels.csv`) · kept 2026-12-04
