# ADR-0003: One record of each unit's side

## Status

Proposed

> Only the user can move this to Accepted. Until then, stories that depend on it stay Blocked.

## Date

2026-12-03

## Last Verified

2026-12-03

## Decision Makers

Bilal (project owner). Drafted from the build plan (section 5.3) and the Brandon project's working build.

## Summary

Each unit keeps one side field, and every system reads that field when it needs it. Only the function that handles mind control writes it, so a turned unit is never an enemy to one system and a friend to another.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (per `docs/engine-reference/godot/VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md` |
| **Post-Cutoff APIs Used** | None. Plain data on a unit object. |
| **Verification Required** | A turned unit is treated as the new side by targeting, healing, projectiles and the view on the same step. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (lane model; range filters by side) |
| **Enables** | Sides and mind control, targeting, projectiles, healing, the computer opponent, online play later |
| **Blocks** | Targeting, support abilities, mind control, views |
| **Ordering Note** | Accepted before targeting code is written. |

## Context

### Problem Statement

Mind control turns an enemy into a friend mid-fight. If each system kept its own copy of a unit's side, a turned unit would fight its old allies in one system and heal them in another.

### Current State

The Brandon build keeps `side` on each unit and has one function, `change_side`, that writes it. It also records `original_side` and `turned`.

### Constraints

- A switch must be instant and total within one step.
- Online play later needs side changes to be explicit events.

### Requirements

- Every system sees the same side on the same step.
- The original side is kept for later rules.

## Decision

Each unit has one `side` field. Only `Battle.change_side` writes it. Every other system reads `u.side` at the moment it needs it. The original side is kept as `original_side`, and `turned` is derived from the two.

### Architecture Diagram

```
mind control ──► Battle.change_side(u, side) ──► u.side (single record)
                                                   ▲
targeting, healing, projectiles, view, AI  ────────┘  (read only)
```

### Key Interfaces

- `Battle.change_side(u: Unit, side: int) -> void`: the only writer.
- `Unit.side: int`, `Unit.original_side: int`, `Unit.turned: bool`.

### Implementation Guidelines

- Must: change a unit's side only through `change_side`.
- Must never: keep a copy of a unit's side in another system.
- Must: reset a turned unit's state on its next step, not in the middle of a swing.
- Must never: let a structure be turned.

## Alternatives Considered

### Alternative 1: Per-system copies of side
- **Description**: Each system keeps its own team table.
- **Pros**: Each system is self-contained.
- **Cons**: Copies drift; a turned unit is an enemy to one system and a friend to another.
- **Estimated Effort**: Moderate.
- **Rejection Reason**: The exact bug mind control must avoid.

### Alternative 2: Side as an event stream
- **Description**: Systems subscribe to side-change events and keep their own state.
- **Pros**: Decoupled.
- **Cons**: Event order can differ between systems within one step.
- **Estimated Effort**: Moderate.
- **Rejection Reason**: Cannot guarantee the same side on the same step.

## Consequences

### Positive
- One source of truth. A turned unit changes everywhere at once.
- Explicit writer makes online play easier later.

### Negative
- Every system must read through the unit, not cache it.

### Neutral
- The writer is a single function, easy to test.

## Risks

- **Risk:** a system caches side. **Mitigation:** review rule; test that a turned unit is an enemy to its old allies on the same step.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `design/gdd/sides-and-mind-control.md` | A switch is instant and total | One writer, every reader reads the field |
| `design/gdd/sides-and-mind-control.md` | One record of sides | `Unit.side` is the only copy |
| `design/gdd/sides-and-mind-control.md` | The original side is remembered | `original_side` kept on the unit |

## Performance Implications
- **CPU**: One field read per check. Negligible.
- **Memory**: Two integers and a flag per unit.
- **Load Time**: None.
- **Network**: None.

## Migration Plan

None. First system of the new project.

**Rollback plan**: If per-system copies are ever needed, write a new ADR and supersede this one.

## Validation Criteria

- On the step a unit is turned, targeting, healing and projectiles all treat it as the new side.
- An arrow fired before the turn passes the turned unit.
- Turning an already-yours unit changes nothing.

## Related
- `design/gdd/sides-and-mind-control.md`
- ADR-0002 (lane position model)
