# Ability effects

## Overview

These are the abilities that do something visible and chosen: a buff that makes archers shoot more, a banana thrown at range, and two area spells. Each one rewards the player for timing and targeting, so none of them should be the best play the moment it is ready.

## Detailed Rules

**Booster Arrows** (Archer)
- A buff lasting 10 seconds, cooldown 40 seconds.
- Adds 5 feet of range and 5 flat damage while active.

**Multi Arrows** (Archer)
- A buff lasting 10 seconds, cooldown 40 seconds.
- Each shot fires 2 arrows while active. Each arrow deals the shot's damage, so the total is doubled.

**Banana Shot** (Twin Blader)
- A projectile, cooldown 15 seconds, range 13 feet.
- Damage is the unit's damage with the 5% ability bonus applied once.
- Fires at the nearest enemy in range. Refused if none.

**Poison Cloud** (Spell Caster)
- An area effect, cooldown 20 seconds, radius 5 feet, centred on the caster's nearest enemy in range.
- Poisons every enemy non-structure unit in the radius (see Status effects).

**Meteor Shower** (Spell Caster)
- An area effect, cooldown 20 seconds, radius 5 feet, centred on the caster's nearest enemy in range.
- Deals 25 damage to every enemy in the radius, structures included.

Ability cooldowns and ranges are all in `abilities.csv`, so each can be rebalanced without code.

## Formulas

- Booster: `range += 5`, `damage += 5` for 10 s.
- Multi: `arrows_per_shot = 2` for 10 s.
- Banana damage: `round(unit_damage × 1.05)`.
- Area hit: every enemy with `|enemy.pos - centre| <= radius`.

## Edge Cases

- A buff used with no enemy in range: allowed, and the buff is wasted. The computer opponent avoids this by only using buffs when an enemy is in reach.
- A buff re-cast while active resets its duration; it does not stack.
- An area spell with its centre on a unit that dies in the same step: the spell still lands, because it was cast this step.
- The caster dies before its projectile lands: the projectile still arrives.
- A banana with its target gone: the projectile passes.

## Dependencies

- Ability framework (`ability-framework.md`): cooldowns and the use path.
- Projectiles (`projectiles.md`): the banana and arrow hits.
- Status effects (`status-effects.md`): poison.
- Upgrades and buffs (`upgrades-and-buffs.md`): buffs and the damage rule.
- Targeting and attack (`targeting-and-attack.md`): the nearest-enemy pick.

## Acceptance Criteria

- Booster Arrows adds 5 range and 5 damage for 10 seconds, then the bonus ends.
- Multi Arrows fires 2 arrows per shot for 10 seconds.
- Banana Shot's damage is the unit damage with 5% added once, rounded.
- Poison Cloud and Meteor Shower hit every enemy within 5 feet of the chosen centre, and no friendly unit.
- Each ability starts its cooldown when used.

## Decisions taken as built

- Poison and meteor shower centre on the caster's nearest enemy in range (no ground targeting yet). The build plan lists this as a difference from the PDF.
- Booster Arrows and Multi Arrows last 10 seconds each.

## Open points

- Ranges for poison, meteor shower and booster arrows (build plan open point 5). Placeholders.
- Banana shot damage, range and cooldown (build plan open point 2). Placeholders for range and cooldown.
- Whether the 5% ability bonus is flat or per upgrade (see Upgrades and buffs).

## Source

Build plan section 4 (abilities), section 7 open points 2, 5 and 10. Built in `src/game/battle.gd` (`use_ability`) and `data/abilities.csv`.
