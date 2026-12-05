# Upgrades and buffs

## Overview

Upgrades make a unit type stronger for one side, one level at a time, at a rising price. Buffs are temporary changes from abilities. Both feed the same stat rule, applied in one fixed order so the number on screen is the number in play.

## Detailed Rules

- Upgrades are per side and per unit type. Each side's levels are kept separately.
- A level costs `upgrade_start_cost` (2,000) plus `upgrade_cost_step` (500) times the current level. The first level costs 2,000, the second 2,500, and so on.
- Each level adds `upgrade_damage_per_level` (2) flat damage to every unit of that type on that side.
- Each level also adds `gold_per_dig_per_upgrade` (1) gold per dig for Workers (see Gold economy).
- The maximum level per type is `upgrade_max_level` (20).
- Upgrades follow the unit's current side. A turned unit gets its new side's levels and loses the old side's.
- Buffs (from abilities) add flat damage and flat range for their duration. A buff has a duration and a damage or range value, all from `abilities.csv`.
- The ability bonus (`ability_bonus_pct`, 5%) is applied once to a unit's damage when it is used by a damaging ability marked `uses_unit_damage`.
- Stats are read through one place, so an upgrade or buff can never be missing from one part of the game.
- No stat can leave its schema range. Stacked buffs cannot make a stat negative or unbounded.

## Formulas

- Upgrade cost: `cost(L) = upgrade_start_cost + upgrade_cost_step × L`, where `L` is the current level.
- Flat damage: `base_damage + level × upgrade_damage_per_level + sum(buff.damage)`
- Damage: `round((flat damage) × (1 + ability_bonus_pct / 100))` if the ability bonus applies, otherwise `round(flat damage)`. Rounding happens once, at the end.
- Range: `base_range + sum(buff.range)`.
- Arrows per shot: `max(1, max(buff.amount))` over active buffs.

Worked example: an Archer with base damage 12, three upgrades (+6) and a 5% buff: `(12 + 6) × 1.05 = 18.9`, rounded to 19.

## Edge Cases

- Buying an upgrade at max level: refused, "Max level".
- Buying an upgrade with too little gold: refused, "Not enough gold". Nothing is taken.
- A unit turned after upgrades: it loses its old side's levels for its type and gains the new side's levels.
- A buff re-cast while active resets its duration; it does not stack.
- A banana shot with a 5% bonus on 12 damage: `12 × 1.05 = 12.6`, rounded to 13.

## Dependencies

- Balance data (`balance-data.md`): every price, step and level cap.
- Units and spawning (`units-and-spawning.md`): the unit types being upgraded.
- Gold economy (`gold-economy.md`): upgrades cost gold, and Worker levels add to mining.
- Ability framework (`ability-framework.md`): buffs come from abilities.
- Targeting and attack (`targeting-and-attack.md`): reads damage and range.

## Acceptance Criteria

- The first upgrade costs 2,000 and the second costs 2,500.
- Level 20 is the cap, and the 21st upgrade is refused with "Max level".
- The worked example gives 19 damage.
- A turned unit shows its new side's upgrade level.
- No upgrade or buff can push a stat outside its schema range.

## Decisions taken as built

- The ability bonus is a flat 5%, applied once (open point 10, answered as built).
- Upgrades are per unit type per side, with a maximum of 20 levels (open point 11, answered as built).
- Upgrades of a type follow the unit's current side.

## Open points

- Whether the ability bonus should be 5% flat or 5% per upgrade (build plan open point 10). Confirm the built answer.
- Whether upgrades should be per unit as well as per type (open point 11). The build supports both; only per-type is used.

## Source

Build plan section 5.4 and section 5.4 upgrade rules, open points 10 and 11. Built in `src/game/battle.gd` (`upgrade`, `damage_of`, `range_of`) and `data/config.csv`.
