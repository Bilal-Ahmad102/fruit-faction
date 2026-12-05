# Targeting and attack

## Overview

Each fighter picks a target from the enemies in its range and attacks on a timer. The pick is always the nearest enemy, with a fixed tie-break, so the same situation always plays out the same. An attack is a swing: its blows land at fixed points in the swing, and each blow lands on whoever is in reach at that moment.

## Detailed Rules

- A unit's target is the nearest enemy within its range (`range_of`, which includes buffs). Ties go to the lower id.
- A fighter with a target and an empty attack timer starts a swing. Its attack timer is reset to the unit's `attack_interval`.
- A swing has `hit_times` (fractions of the attack interval, for example 0.32 and 0.68 for the Twin Blader). Each blow lands at its fraction.
- The attack's damage is split evenly across its blows. The damage per second does not change with the number of blows.
- At each blow, the target is the original target if it is still alive, on an enemy side, and in range. Otherwise the blow goes to the nearest enemy in range now, or misses if none.
- Ranged and caster units fire a projectile per blow. The number of arrows per shot comes from the Multi Arrows buff (see Ability effects). Melee units apply damage directly.
- A healer does not attack. It heals (see Support abilities).
- A tower fires at the nearest enemy in its range (see Walls and towers).
- Damage for an attack is `damage_of(unit)` (see Upgrades and buffs).

## Formulas

- Blow time: `hit_times[i] × attack_interval`
- Damage per blow: `damage_of(unit) / number_of_blows`
- Attack timer after a shot: `attack_interval`
- Tower timer after a shot: `distance_to_target / projectile_speed × tower_lead`

## Edge Cases

- The original target dies during the swing: the next blow goes to the nearest enemy in range, or misses.
- The original target is turned during the swing: the blow goes to the nearest enemy in range.
- A melee unit with no enemy in range at a blow: the blow misses.
- Two targets at the same distance: the lower id is hit.
- A unit with damage 0 (the Worker): attacks do nothing.

## Dependencies

- Lane (`lane.md`): range and distance.
- Sides and mind control (`sides-and-mind-control.md`): who is an enemy.
- Health, damage and death (`health-damage-death.md`): applying damage.
- Projectiles (`projectiles.md`): ranged and caster shots.
- Upgrades and buffs (`upgrades-and-buffs.md`): damage and range.
- Unit behaviour and movement (`unit-behaviour-movement.md`): when attacks start.

## Acceptance Criteria

- The nearest enemy is chosen every time; ties go to the lower id.
- A Twin Blader's two blows land at 0.32 and 0.68 of the attack interval.
- Total damage per swing equals the unit's damage, split across its blows.
- A blow whose target has died goes to the nearest enemy in range, or misses.
- A tower's next arrow leaves before the last one lands (tower_lead 0.9).

## Decisions taken as built

- Each blow lands on whoever is in reach at that moment (not only the original target).
- The Twin Blader uses two blows; the Archer and the Spell Caster fire projectiles.

## Open points

- None raised by the build plan for this system beyond the stat placeholders (see Balance data).

## Source

Build plan section 4 (targeting and attack). Built in `src/game/battle.gd` (`_tick_fighter`, `_swing`, `_tick_tower`).
