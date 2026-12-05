# Computer opponent

## Overview

The computer plays side 1. It uses only the same actions as the player, through the same checks, so it cannot cheat. It keeps workers mining, trains a mix of fighters, uses abilities when enemies are in reach, builds one tower, and upgrades when rich.

## Detailed Rules

- The computer decides every `ai_think_interval` (1 second). Between decisions it does nothing.
- Each decision, in order:
  1. It uses its abilities where it can (see below).
  2. If its queue is full (`ai_max_queue`, 2), it stops for this decision.
  3. If it has fewer than `ai_workers` (4) Workers alive or in training, it buys a Worker.
  4. Otherwise it chooses a fighter at random (the type it is saving toward) and buys it. If it cannot yet afford that type, it keeps saving for it.
  5. When it has at least `ai_upgrade_gold` (4,000) gold, it upgrades the unit type it has the most of.
- Abilities it uses:
  - Triggered abilities fire when an enemy is in range. Buffs and clones are wasted with nobody to fight, so the computer skips them then.
  - A Worker in the dig state builds a tower, if it has fewer than `ai_towers` (1) and can afford the tower and the cheapest unit.
- The computer uses the same refusals as the player. A refused action is skipped, not retried.
- The computer's random choices use a fixed seed, so a given match plays the same way each time.

## Formulas

- Workers to keep: `ai_workers` (4).
- Queue limit: `ai_max_queue` (2).
- Tower check: `gold >= tower_cost + cheapest_unit_cost`.
- Upgrade check: `gold >= ai_upgrade_gold` (4,000).

## Edge Cases

- No Workers left and no gold: the computer cannot buy a Worker, so its income stays at zero until it has gold. It does not stop trying each decision.
- Its only fighter type is unaffordable: it keeps saving, and does not buy another type.
- The army limit reached: the buy is refused; the computer waits.
- A buff with an enemy in range: used, as the player would.
- A Worker in the dig state when the tower is affordable: builds a tower, once, until the count reaches `ai_towers`.
- Ties between upgrade candidates: the first type found is used.

## Dependencies

- Ability framework (`ability-framework.md`): the same use path.
- Units and spawning (`units-and-spawning.md`): buying and the limits.
- Gold economy (`gold-economy.md`): its income is the same mining as the player's.
- Upgrades and buffs (`upgrades-and-buffs.md`): upgrades.
- Walls and towers (`walls-and-towers.md`): its one tower.
- Castle and win condition (`castle-and-win.md`): the match end stops its decisions.

## Acceptance Criteria

- The computer keeps 4 Workers when it can afford them.
- It never has more than 2 units in training.
- It buys its chosen fighter once it has the gold, and does not change its choice while saving.
- It uses a triggered ability only when an enemy is in range.
- It builds exactly one tower when it can afford one with the cheapest unit.
- It upgrades only once it has at least 4,000 gold.
- Its decisions produce the same result for the same seed.

## Decisions taken as built

- The computer keeps 4 Workers and builds one tower.
- It upgrades only with 4,000 gold or more.
- It uses only the player's actions.

## Open points

- The computer's fighter mix. Random by seed; no weighting. Revisit after playtesting.
- Whether the computer should react to the player's army, rather than follow a fixed plan. Not in this version.

## Source

Build plan section 1 (computer opponent is a later project; now in scope). Built in `src/game/enemy_ai.gd` and `data/config.csv` (`ai_*`).
