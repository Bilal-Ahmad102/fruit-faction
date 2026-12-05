# ADR-0002: Lane position model (one number per unit, no physics)

## Status

Proposed

> Only the user can move this to Accepted. Until then, stories that depend on it stay Blocked.

## Date

2026-12-03

## Last Verified

2026-12-03

## Decision Makers

Bilal (project owner). Drafted from the build plan (section 5.2) and the Brandon project's working build.

## Summary

Each unit's position is one number along a 100-foot lane, and every range check goes through one query function. There is no physics engine, which keeps the game fast enough for a phone browser.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (per `docs/engine-reference/godot/VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md` |
| **Post-Cutoff APIs Used** | None. The model is plain arithmetic on floats. |
| **Verification Required** | Range boundary and tie-break tests run headless. Phone frame rate checked on the web build. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (balance data supplies the lane length and spacing) |
| **Enables** | Lane, sides, targeting, projectiles, walls and towers, support abilities |
| **Blocks** | Every system that tests range or position |
| **Ordering Note** | Accepted before any unit movement code is written. |

## Context

### Problem Statement

Units must fight, heal, block and be targeted by range. The model must give the same answer everywhere, and run on a phone in a browser.

### Current State

The Brandon build stores one position per unit and implements `in_range` as the only range query. Targeting, healing, spells, explosions and tapping all call it.

### Constraints

- A web build on mid-range phones at about 30 frames per second, with about 60 units and 40 towers.
- Ranges and positions must be consistent: one answer to "who is in range".

### Requirements

- Range is centre to centre along the lane.
- Ties in distance are broken the same way every run.
- Visual spread never changes range.

## Decision

Each unit has one float, `pos`, in feet from side 0's base. The lane is `[0, lane_length]`. A single function `in_range(pos, dist, enemies_of, allies_of)` returns living units within `dist`, nearest first, ties by lower id. Every range question calls it.

### Architecture Diagram

```
Unit.pos (float, feet) ──► Battle.in_range(pos, dist, side filters)
                              ▲               │
   targeting, healing, spells, explosions, tapping, mind control
```

### Key Interfaces

- `Battle.in_range(pos: float, dist: float, enemies_of: int = -1, allies_of: int = -1) -> Array[Unit]`
- `Battle.nearest_enemy(u: Unit, dist: float) -> Unit`

### Implementation Guidelines

- Must: use `in_range` for every range test.
- Must never: compute distance inline in a system that is not the lane.
- Must: keep visual spread out of `pos`.
- Must never: add a physics body to a unit for movement or collision.

## Alternatives Considered

### Alternative 1: Physics engine bodies
- **Description**: Each unit is a physics body with collision and steering.
- **Pros**: Natural crowding and collisions.
- **Cons**: Too costly for the phone web budget. Harder to test. Non-deterministic under frame changes.
- **Estimated Effort**: High.
- **Rejection Reason**: Breaks the phone performance target.

### Alternative 2: 2D or 3D grid positions
- **Description**: Units on a grid of cells.
- **Pros**: Simple neighbour queries.
- **Cons**: The lane is one dimensional, so the extra axis adds work for no gameplay gain.
- **Estimated Effort**: Moderate.
- **Rejection Reason**: No gain for a one-lane game.

## Consequences

### Positive
- One range function means every system agrees on who is in range.
- Cheap enough for phones.

### Negative
- No natural crowding; visual spread is needed for the look.

### Neutral
- Future multi-lane maps would need a new ADR.

## Risks

- **Risk:** a system bypasses `in_range`. **Mitigation:** review rule in Implementation Guidelines; tests on each system's range.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `design/gdd/lane.md` | One range question answers all range checks | `in_range` is the only range query |
| `design/gdd/lane.md` | Centre-to-centre range; spread never changes range | `pos` is the only input to range |
| `design/gdd/lane.md` | Fixed tie-break | Sort by distance, then lower id |

## Performance Implications
- **CPU**: One sort per range query over living units. Acceptable at about 60 units; measure on the web build.
- **Memory**: One float per unit.
- **Load Time**: None.
- **Network**: None.

## Migration Plan

None. First system of the new project.

**Rollback plan**: Supersede with a new ADR if a second lane or crowding physics is needed.

## Validation Criteria

- Range boundary test: distance equal to range is in range.
- Tie-break test: equal distances return the lower id.
- Frame time on the web build with 60 units stays near 30 frames per second on a mid-range phone.

## Related
- `design/gdd/lane.md`
- `design/gdd/balance-data.md`
- ADR-0001 (balance data format)
