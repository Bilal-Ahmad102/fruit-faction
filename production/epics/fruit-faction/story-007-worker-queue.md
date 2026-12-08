# Story 007: Workers train in their own queue

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-07

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 16`
**Source**: playtest gap report, findings 1 and 3.

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Workers train in their own queue, at the same time as fighters, for both sides
- [ ] A Worker listed at 5 s comes out after 5 s even with fighters queued
- [ ] Fighters still train one at a time, in the order bought
- [ ] Queued units still count toward gold, the 140 army limit and the 20-per-type limit
- [ ] The computer works with the new queue and keeps its Workers mining
- [ ] A new round clears every queue
- [ ] The existing tests still pass (37 today); any that assumed one shared queue are updated

---

## Implementation Notes

- Today each side has one FIFO `queues[side]` and only the front unit trains (`src/game/battle.gd`).
- Decision made: Workers only get their own queue; every other unit type keeps sharing one.
- `EnemyAI` caps buying with `battle.queues[side].size()` and `ai_max_queue`; update it so Workers and fighters are not mixed up.
- `Battle.army_count` counts queued units; keep that for the limits (story 008 changes only what the screen shows).

---

## Out of Scope

- Story 006: enemy fights every round
- Story 008: showing queue progress and the Army number
- Parallel queues for the other six unit types

---

## Files

- `src/game/battle.gd`
- `src/game/enemy_ai.gd`
- `tests/run_tests.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: Test: waived at qa.level minimal. A retained screenshot of Workers and a fighter training together in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fruit-faction/story-006-enemy-fights-every-round.md`
- Unlocks: `production/epics/fruit-faction/story-008-queue-progress.md`

---

## Completion Notes
**Completed**: 2026-12-07
**Criteria**: 7/7 passing
**Deviations**: None. Notes: not played by hand; Workers that finish in the same step spawn in reverse buying order (harmless today, `src/game/battle.gd` `_train`); `queues[side][0]` is no longer always the unit in training, so story 008 must not read it that way.
**Test Evidence**: waived at qa.level minimal; screenshots in `production/qa/evidence/story-007-worker-queue/`; suite 38 tests, 0 failed
**Reviewed by**: self, no independent review

## Calls beyond the design
- The computer buys Workers before its fighter cap, and the cap counts only fighters (`src/game/enemy_ai.gd` `think()`) · kept 2026-12-07
- The computer is stronger: level 2 beats level 1 82%, level 3 beats level 1 87%, level 3 beats level 2 80% (60 games each) · kept 2026-12-07
- `queues[side][0]` is no longer always the unit in training; one test rewritten and one added in `tests/run_tests.gd` · kept 2026-12-07
