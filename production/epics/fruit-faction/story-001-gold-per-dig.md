# Story 001: Restore 5 gold per dig

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Core
> **Type**: Config/Data
> **Estimate**: S
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-04

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 10`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] `gold_per_dig` is 5 in `data/config.csv`
- [ ] `gold_per_dig_per_upgrade` is 5 in `data/config.csv`
- [ ] A level-0 worker banks 25 gold per 5-dig trip
- [ ] A level-1 worker banks 50 gold per 5-dig trip
- [ ] The balance data loads with no errors and a match runs

---

## Implementation Notes

- This reverts the values the playtest balance pass (`ee06835`) lowered to 1. Leave its other changes alone.

---

## Out of Scope

- Any other balance value

---

## Files

- `data/config.csv`
- `tests/run_tests.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass (`production/qa/smoke-*.md`), advisory at `qa.level: minimal`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: None

---

## Completion Notes
**Completed**: 2026-12-04
**Criteria**: 5/5 passing (none deferred)
**Deviations**: None
**Test Evidence**: waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- none beyond the design
