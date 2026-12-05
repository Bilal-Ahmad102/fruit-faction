# Health, damage and death

## Overview

Every unit, wall, tower and castle has health. Damage lowers it, and a unit whose health reaches zero leaves the fight at once and plays its death. Every death goes through this one path, including an expiring clone and an exploding bomber, so nothing is special-cased.

## Detailed Rules

- Each unit's max health comes from its row in `units.csv` (100 for every unit today). Each structure's comes from `structures.csv` (wall 150, tower 150, castle 1,000).
- Damage is applied with `hurt(unit, amount)`. A call with amount 0 or less does nothing, and a dead unit cannot be hurt again.
- When health reaches zero the unit is marked dead at once, so no later query, heal or hit can see it.
- Death length: units use their row's `death_time` (1.5 s). Structures use 0.5 s. The unit stays on the lane during the death, then is removed.
- A dead unit's queued poison stops.
- A worker who dies while building refunds its build cost to its side. The refund is exact: every coin stays honest.
- When a castle reaches zero health, its side loses and the match ends (see Castle and win condition).
- Healing adds health up to the max, never above it. Poison damage is applied each step until healed.
- Every hurt is reported so the HUD can show a damage number.

## Formulas

- Health after a hit: `hp = max(0, hp - amount)`
- Death timer: `dying = death_time` for units, `0.5` for structures.
- Refund on a build death: `gold += build_paid`
- Heal per step: `min(max_hp - hp, heal_per_second × dt)`
- Poison per step: `poison_dps × dt`

## Edge Cases

- A hit that lands the same step as another kill: the second hit is ignored, because the unit is already dead.
- A clone or a bomber dying: follows the normal path, with its death length.
- A worker dying mid-build: refund, and the build does not finish.
- A unit killed by poison: follows the normal path.
- Damage of 0 (a worker's attack): no effect, not an error.
- A castle dying during a step: the match ends at once.

## Dependencies

- Lane (`lane.md`): range decides who can be hit.
- Units and spawning (`units-and-spawning.md`): gives max health and death length.
- Gold economy (`gold-economy.md`): the build refund.
- Castle and win condition (`castle-and-win.md`): what a castle death means.

## Acceptance Criteria

- A unit at 100 health takes 25 damage and shows 75.
- A unit cannot go below 0, and a dead unit cannot be hit or healed.
- A worker killed mid-build refunds exactly its build cost.
- The death length matches the row's `death_time`.
- A castle reaching 0 health ends the match in the same step.

## Decisions taken as built

- Structures use a 0.5 s death, units use their row's death length.
- A dead unit is excluded from queries at once, before its death plays.

## Open points

- None raised by the build plan for this system.

## Source

Build plan section 4 (Health, damage and death). Built in `src/game/battle.gd` (`hurt`).
