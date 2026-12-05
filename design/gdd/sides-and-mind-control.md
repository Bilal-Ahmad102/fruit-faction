# Sides and mind control

## Overview

Each unit, wall, tower and castle fights for one of two sides: side 0 (yours) or side 1 (the enemy). A side is a side, not a faction. Mind control is the one thing that changes a unit's side, and it must feel complete: the turned unit fights its old allies at once.

## Detailed Rules

- Side 0 is the player, side 1 is the computer. Both field fruit units. Faction (fruit now, human later) is a property of a unit type, not of a side.
- There is one record of each unit's side, held on the unit. Every part of the game reads it at the moment it needs it. No part keeps its own copy.
- A switch is instant. When mind control lands, the turned unit's allies become its enemies and its enemies become its allies. Its health bar and team ring change colour in the same frame.
- A turned unit that is not a worker resets to march. A turned worker resets to walk to the mine, on its next step.
- A turned unit stays turned until it dies.
- Mind control picks up to `amount` (2) enemy non-structure units within the caster's attack range. The player picks the targets by tapping. Casting it on units already on the caster's side does nothing and costs nothing extra.
- Walls, towers and castles can never be turned.
- Telling sides apart does not rely on colour. Side 0 stands on a solid aqua ring. Side 1 stands on a notched cream ring. A turned unit shows a magenta spiral over its head for as long as it stays turned.
- The original side is kept on the unit (`original_side`), so later rules can use it.
- An arrow already in flight at a unit that has just been turned passes it by. An arrow fired before its archer was turned keeps the side it was fired for.
- Upgrades follow the unit's current side (see Upgrades and buffs).
- A turned worker's gold bag is paid to the side that the worker reaches home on (see Gold economy).

## Formulas

- `turned = (unit.side != unit.original_side)`
- Mind control picks `min(amount, number of valid targets in range)` units, nearest first.

## Edge Cases

- Casting mind control with no enemy in range: refused, "Pick an enemy unit in range".
- Casting on a unit that is already yours: nothing changes, nothing is spent.
- A turned unit dies: it is removed like any other unit.
- A turned unit's pending swing: the swing finishes first, then the unit turns on its next step.
- A turned worker carrying a bag: the bag goes to the side that receives it at home.
- Army limit exceeded by turning enemies: allowed. New spawns are refused until units die.

## Dependencies

- Lane (`lane.md`): range queries filter by side.
- Health, damage and death (`health-damage-death.md`): a turned unit's death follows the normal rules.
- Ability framework (`ability-framework.md`): mind control is an ability.

## Acceptance Criteria

- Casting mind control turns exactly `amount` valid enemies, and never a wall, tower or castle.
- On the same step, a turned unit is an enemy to its old allies and a friend to its new allies, in both targeting and healing.
- A turned unit shows the other side's ring and the magenta spiral.
- An arrow fired before the turn passes the turned unit.
- Turning an already-yours unit costs no gold and changes nothing.

## Decisions taken as built

- The player picks the two targets by tapping (open point 7 in the build plan, answered as built).
- Walls, towers and castles cannot be turned (open point 8, answered as built: "not at first").
- Upgrades of the unit type follow the unit's current side (open point 9, partly answered).
- A turned worker's bag goes to the side that receives it at home (open point 9, partly answered).

## Open points

- Who gets credit for poison or a Bomber's explosion caused by a turned unit (open point 9).
- Whether a turned unit's own per-unit upgrades stay with it (section 5.4 of the build plan says yes).

## Source

Build plan section 5.3 and open points 7, 8 and 9. Built in `src/game/battle.gd` (`change_side`, mind control in `use_ability`).
