# Support abilities

## Overview

Three abilities help a side without a direct attack: the Healer's aura, the Cloner's clone, and the Suicide Bomber's explosion. The Healer's aura is automatic, because firing it would be busywork. The clone is a one-time choice. The bomber is the one unit the player can aim, by sending it to a spot.

## Detailed Rules

**Healing Aura** (Healer, automatic)
- Each step, every damaged ally within 5 feet of the Healer is healed by `amount` (5) health per second, up to its max.
- Healing cures poison on each ally it reaches.
- The aura heals every damaged living ally in range, including workers, other healers, and the healer itself.

**Clone** (Cloner, triggered)
- Once per original, ever. A clone cannot clone.
- Spawns `amount` (2) clones of the same type, free of charge (no gold, no training time), placed just behind the original.
- Clones count toward the army limits and have the same stats and abilities as the original, except they cannot clone.
- Clones have no lifetime limit in this version.

**Bomber Explosion** (Suicide Bomber, automatic on contact; triggered by the player's send order)
- When an enemy is in the bomber's attack range, it starts a fuse of 1.5 seconds (`duration`), then pops.
- The pop hurts every enemy within its range (5 feet) by the bomber's damage (15). Enemies include structures.
- The bomber dies at the pop. Its death follows the normal path, with its row's death length.
- The player can send a bomber to a tapped enemy's position. It marches there and pops there, unless an enemy comes into its range first, in which case it pops early.

## Formulas

- Heal per second on an ally: `min(max_hp - hp, 5 × dt)`.
- Clone count: `2`.
- Bomber damage to each enemy in radius: `unit_damage` (15), no ability bonus.
- Fuse: `1.5` seconds.

## Edge Cases

- A healer with no damaged ally: does nothing.
- A clone at the army limit: refused, with the same reason as a buy.
- The Cloner has already cloned: refused, "Already cloned".
- A clone asked to clone: refused, "Clones can't clone".
- A bomber popping near its own units: they are not hurt. The pop only hurts enemies.
- A sent bomber whose spot is reached while an enemy is in range: pops at the enemy's range, not the spot.
- A sent bomber killed before it reaches the spot: no pop, no damage.
- A bomber turned mid-fuse: its pop hurts its new enemies. Its order is cleared when it turns.

## Dependencies

- Ability framework (`ability-framework.md`): cooldowns and the use path.
- Health, damage and death (`health-damage-death.md`): heal and death.
- Status effects (`status-effects.md`): the heal cures poison.
- Units and spawning (`units-and-spawning.md`): the clone's free spawn and the limits.
- Input and ability menu (`input-and-ability-menu.md`): the send order.

## Acceptance Criteria

- A Healer restores 5 health per second to a damaged ally in its range, up to max.
- A Healer cures poison on an ally in its range.
- The Cloner spawns 2 clones once, and a second use is refused.
- A bomber pops 1.5 seconds after an enemy enters its range, and hurts enemies within 5 feet for 15 damage.
- A sent bomber marches to the spot and pops there.

## Decisions taken as built

- The bomber costs 1,500 gold, which is above starting gold. This is intended: it is a late-game buy, because the playtest review found it was spammed.
- The clone is once per original, with no lifetime limit.
- The bomber's send order is a player choice; it is the only unit the player aims directly.

## Open points

- Clone health, damage and lifetime (build plan open point 6). The build uses the original's stats with no lifetime limit. Confirm.
- Whether clones count toward the army limit. The build counts them. Confirmed by your answer that the Cloner counts as one unit.
- Healer cooldown and Bomber cooldown (build plan open point 3). Placeholders.

## Source

Build plan section 4 (healing aura, cloning, bomber explosion) and open point 6. Your playtest review and answers on the bomber and the Cloner. Built in `src/game/battle.gd` (`use_ability`, `_tick_bomber`, `send_bomber`) and `data/abilities.csv`.
