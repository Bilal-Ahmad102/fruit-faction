# Status effects

## Overview

A status effect changes a unit over time. The only status in this version is poison: a unit that is poisoned loses health every step until it is healed. Poison is the one status the Healer's aura cures.

## Detailed Rules

- A poisoned unit takes `amount` (3) damage per second, applied each step as `amount × dt`.
- Poison lasts until it is cured. There is no timer on it.
- A healer's aura cures poison: when the aura reaches a poisoned ally, its poison is cleared at once.
- Poison from a second source does not stack. Its damage per second is set, not added.
- Poison is applied to enemy non-structure units in an area (see Ability effects: poison cloud).
- A poisoned unit that dies follows the normal death path. Poison stops when the unit dies.
- Poison damage is reported like any other damage.

## Formulas

- Poison damage per step: `poison_dps × dt`, where `poison_dps` is set to the ability's `amount` (3).
- Cure: `poison_dps = 0`.

## Edge Cases

- A unit poisoned twice in one step: poison is set, not doubled.
- A unit poisoned and healed in the same step: the heal clears it. Order within the step is fixed, so the result is the same each run.
- A structure in the poison area: not poisoned (only non-structure units).
- A poisoned unit turned by mind control: keeps its poison. Credit for the damage follows the open point below.
- A poisoned unit dying the same step its poison ticks: dies once, through the normal path.

## Dependencies

- Health, damage and death (`health-damage-death.md`): poison is damage over time.
- Support abilities (`support-abilities.md`): the healer's aura cures poison.
- Ability effects (`ability-effects.md`): the poison cloud applies it.
- Sides and mind control (`sides-and-mind-control.md`): the open credit question.

## Acceptance Criteria

- A poisoned unit at 100 health loses 3 health per second until cured.
- A healer's aura removes poison from a poisoned ally in its range.
- Two poison applications do not double the damage per second.
- A structure in a poison cloud takes no poison damage.

## Decisions taken as built

- Poison is 3 damage per second, set not added, cured by the healer's aura.
- Poison has no timer; it lasts until cured.

## Open points

- Who gets credit for poison damage when a unit is turned after being poisoned (build plan open point 9).

## Source

Build plan section 4 (status effects) and open point 9. Built in `src/game/battle.gd` (`_tick`, `use_ability` for `area_poison`).
