# Walls and towers

## Overview

Workers build two kinds of structure. A wall stops enemy walkers at the door line, while its own side walks through the door. An archer tower shoots the nearest enemy in range. Both cost gold up front, and both are capped per side.

## Detailed Rules

**Wall**
- Cost 2,500 gold, health 150, build time 5 seconds, maximum 20 per side.
- Blocks enemy walking: an enemy walker stops `wall_gap` (0.5 feet) in front of the wall.
- The wall's own side walks through it.
- Shots and spells fly over walls (see Projectiles), so archers shoot over them.

**Archer tower**
- Cost 2,000 gold, health 150, damage 10, range 15 feet, build time 5 seconds, maximum 20 per side.
- Fires at the nearest enemy in range. Each shot is a projectile.
- The next arrow leaves `tower_lead` (0.9) of the last arrow's flight time after the last one, so arrows overlap a little.

**Building**
- A Worker orders a build with its build ability. The gold is paid up front. The build starts at the Worker's current position.
- The Worker stays in place for the build time, then the structure appears and the Worker returns to mining.
- A build counts against the maximum while it is in progress, not only when it is finished.
- If the Worker dies during the build, the gold is refunded and the structure is not built.
- A Worker can only build one structure at a time.

## Formulas

- Wall stop position for an enemy walker: `wall.pos - direction × 0.5`
- Tower next-shot delay: `distance / projectile_speed × 0.9`

## Edge Cases

- Building at the maximum: refused, "Max 20 Wall" or "Max 20 Archer Tower".
- Building with too little gold: refused, "Not enough gold". Nothing is taken.
- A Worker already building: refused, "Already building".
- A tower with no enemy in range: idle, and its timer keeps running.
- A tower turned by mind control: not possible; towers cannot be turned.
- The Worker dies during the build: refunded, no structure.

## Dependencies

- Balance data (`balance-data.md`): costs, health, range, build time, maximums.
- Targeting and attack (`targeting-and-attack.md`): the tower's target pick.
- Projectiles (`projectiles.md`): the tower's arrows.
- Unit behaviour and movement (`unit-behaviour-movement.md`): the wall stops walkers.
- Gold economy (`gold-economy.md`): the price.

## Acceptance Criteria

- A wall stops an enemy walker 0.5 feet in front of it.
- An own unit walks through the wall.
- An archer shoots over the wall.
- A tower fires at the nearest enemy and its next arrow leaves before the last one lands.
- Building at the 21st wall is refused and nothing is taken.
- A Worker killed mid-build refunds the cost and leaves no structure.

## Decisions taken as built

- Walls block only enemy walkers; own units pass through.
- Building counts toward the maximum while in progress.
- The archer tower's stats are from the build plan (cost 2,000, health 150, damage 10).

## Open points

- Archer tower range and fire rate (build plan open point 12). The build uses range 15 and tower_lead 0.9 as placeholders.
- Whether a separate Worker limit applies to building (build plan open point 16).

## Source

Build plan section 4 (walls and towers) and section 5 open point 12. Built in `src/game/battle.gd` (`_add_structure`, `_tick_tower`, `use_ability` for `build`, `_move`) and `data/structures.csv`.
