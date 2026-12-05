# Unit behaviour and movement

## Overview

Each unit is always in exactly one state, and the state decides what it does this step: march toward the enemy, attack, hold, wait, mine, build, cast, explode or die. Movement is one number moving along the lane, at the unit's speed, and walls are the only thing that stop a walker.

## Detailed Rules

**States**

- Fighters (archer, twin blader, cloner, spell caster): `march`, `attack`, `wait`, `dead`.
- Healer: `march`, `hold` (an enemy is near), `wait` (no fighters to follow, at home).
- Bomber: `march`, `explode`, `dead`.
- Worker: `to_mine`, `dig`, `to_base`, `build`, `dead`.
- Structures: `stand` (castle), `build` (worker in progress), `dead`.

**Fighters**

- With an enemy in attack range, a fighter attacks. Otherwise it marches toward the enemy base.
- A fighter that has begun a swing finishes it before moving or picking a new target.

**Healers**

- A healer never leads. It holds when an enemy is in range.
- Otherwise it stays `healer_gap` (2 feet) behind the frontmost fighter on its side, stepping back if the front falls back.
- With no fighters on its side, it waits at its base.

**Bombers**

- March until an enemy is in attack range, then explode. A bomber sent by the player marches to the sent spot instead, and explodes there if no enemy is met first (see Support abilities).

**Workers**

- A Worker walks to its mine, then digs, then walks home, then repeats (see Gold economy).
- A Worker walks through enemies. Walking does not check for enemies.
- A Worker ordered to build walks to its build spot. When the build is done it returns to mining.
- A Worker whose state is unknown returns to mining.

**Movement**

- Each step, a unit moves `move_speed × dt` feet toward its goal, stopping on the goal.
- A wall of the enemy side stops a walker `wall_gap` (0.5 feet) in front of it. Own units walk through their own walls' doors.
- Positions are clamped to the lane.

## Formulas

- Step length: `min(|goal - pos|, move_speed × dt)`
- Arrival: `|pos - goal| < 0.01`
- Wall stop position: `wall.pos - direction × wall_gap`

## Edge Cases

- A fighter reaches an enemy in range during a swing: the swing finishes, then the fighter attacks.
- A healer with no fighters and an enemy in range: holds.
- An enemy wall between a unit and its goal: the unit stops in front of the wall and attacks what is in range.
- A unit turned mid-march: it resets to march (or to_mine for a worker) on its next step.
- A clone spawned behind its original: clamped to the lane.

## Dependencies

- Lane (`lane.md`): positions and range.
- Health, damage and death (`health-damage-death.md`): a dead unit leaves the state machine.
- Targeting and attack (`targeting-and-attack.md`): attacks and swings.
- Gold economy (`gold-economy.md`): the mining loop.
- Sides and mind control (`sides-and-mind-control.md`): turning resets the state.

## Acceptance Criteria

- A fighter with an enemy in range attacks; with none, it marches.
- A healer never moves ahead of the frontmost fighter on its side.
- A Worker goes mine, dig, home, mine, without a state being skipped.
- A walker stops 0.5 feet in front of an enemy wall.
- Every unit is in exactly one state at each step.

## Decisions taken as built

- Workers walk through enemies and do not check for them (current build).
- Healers hold when an enemy is near and stay 2 feet behind the frontmost fighter.

## Open points

- Resolved: yes, enemy fighters target Workers, as built. Any enemy unit in range is a target.
- Should Workers check for enemies and retreat, or ignore them? Currently they ignore them.

## Source

Build plan section 4 (unit behaviour and movement). Built in `src/game/battle.gd` (`_tick`, `_tick_fighter`, `_tick_healer`, `_tick_worker`, `_move`).
