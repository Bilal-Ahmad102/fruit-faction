# ADR-0004: Stat resolution order (flat first, percent once, round once)

## Status

Proposed

> Only the user can move this to Accepted. Until then, stories that depend on it stay Blocked.

## Date

2026-12-03

## Last Verified

2026-12-03

## Decision Makers

Bilal (project owner). Drafted from the build plan (section 5.4) and the Brandon project's working build.

## Summary

Every damage and range number is worked out in one fixed order: flat bonuses from upgrades and buffs first, then the percentage bonus once, then rounding once at the end. All parts read stats through this one function, so the number on screen is the number in play.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (per `docs/engine-reference/godot/VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md` |
| **Post-Cutoff APIs Used** | None. Arithmetic only. |
| **Verification Required** | Worked examples in the upgrades doc give the expected integers in a headless test. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (balance data supplies the bonuses) |
| **Enables** | Upgrades and buffs, targeting, projectiles, the HUD damage numbers |
| **Blocks** | Any system that reads damage or range |
| **Ordering Note** | Accepted before damage is applied in code. |

## Context

### Problem Statement

Upgrades add flat damage, buffs add flat damage and range, and the ability bonus adds a percentage. The order of these changes the result, and rounding in the middle changes it again.

### Current State

The Brandon build applies flat bonuses first, then the percentage, then rounds once (`damage_of`). Example: Archer 12 + 6 upgrade damage, times 1.05 bonus, rounds to 19.

### Constraints

- The same damage must be shown and applied everywhere.
- Whole numbers only for shown damage.

### Requirements

- One order, applied everywhere.
- Rounding once, at the end.
- Stats never leave their schema range.

## Decision

A stat is computed as: `flat = base + upgrade_levels × per_level + sum(buff flat)`, then `value = round(flat × (1 + pct / 100))` where `pct` is the ability bonus when it applies, else 0. Range is `base + sum(buff range)`. All reads go through `damage_of` and `range_of`.

### Architecture Diagram

```
base + upgrades + buffs (flat) ──► × (1 + ability_bonus) ──► round once ──► damage
range base + buffs (flat) ─────────────────────────────────────────────────► range
```

### Key Interfaces

- `Battle.damage_of(u: Unit, ability_bonus := false) -> int`
- `Battle.range_of(u: Unit) -> float`

### Implementation Guidelines

- Must: compute damage only through `damage_of`.
- Must never: round in the middle of the calculation.
- Must: apply the percentage bonus once, and only to abilities that use unit damage.
- Must never: let a stat go outside its schema range.

## Alternatives Considered

### Alternative 1: Percentage first, then flat
- **Description**: Multiply, then add flat bonuses.
- **Pros**: Simpler to explain.
- **Cons**: Gives different unrounded values from the build plan order, and can round differently on other inputs.
- **Estimated Effort**: Low.
- **Rejection Reason**: Breaks the build plan's stated order.

### Alternative 2: Round at each step
- **Description**: Round after each bonus.
- **Pros**: Whole numbers at every stage.
- **Cons**: Compounding rounding errors.
- **Estimated Effort**: Low.
- **Rejection Reason**: Rounds once at the end, as the build plan says.

## Consequences

### Positive
- Shown and applied damage always match.
- One place to change the rule.

### Negative
- A new kind of bonus must be placed in the order on purpose.

### Neutral
- None.

## Risks

- **Risk:** a system computes damage inline. **Mitigation:** review rule; test the worked example.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `design/gdd/upgrades-and-buffs.md` | Flat first, percent once, round once | `damage_of` applies that order |
| `design/gdd/upgrades-and-buffs.md` | Worked example gives 19 | Test on the example |
| `design/gdd/upgrades-and-buffs.md` | No stat leaves its range | Clamp in the stat read |

## Performance Implications
- **CPU**: A few multiplications per attack. Negligible.
- **Memory**: None.
- **Load Time**: None.
- **Network**: None.

## Migration Plan

None. First system of the new project.

**Rollback plan**: Supersede with a new ADR if a different rounding rule is chosen.

## Validation Criteria

- Archer with 12 base, 3 upgrades and a 5% buff gives 19.
- Banana with 12 base and 5% gives 13.
- No stat outside its schema range under stacked buffs.

## Related
- `design/gdd/upgrades-and-buffs.md`
- ADR-0001 (balance data format)
