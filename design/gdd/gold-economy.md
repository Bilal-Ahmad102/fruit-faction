# Gold economy

## Overview

Gold is the pressure of the game. Each side mines gold with its Workers, and gold pays for units, upgrades, walls and towers. Abilities cost cooldowns, never gold. The mining loop must be slow enough that spending choices matter, and must never stop on its own.

## Detailed Rules

- Each side starts with `starting_gold` (1,000).
- A Worker walks to its side's mine, digs `digs_per_trip` (5) times, then walks home and empties its bag.
- Each dig takes `dig_time` (1 s) and adds `gold_per_dig` (1) plus `level × gold_per_dig_per_upgrade` (1 per upgrade level) to the bag.
- When the bag is emptied at home, its gold is paid to the Worker's side.
- A Worker that changes side while carrying a bag pays that bag to the side that receives it at home.
- Buying a unit or structure takes its price up front. Upgrades take their price up front.
- A worker that dies while building refunds its build cost (see Health, damage and death).
- Gold never goes below zero: a purchase that would take gold below zero is refused.
- Income is only from mining. There is no other income in this version.

## Formulas

- Gold per trip for a Worker of upgrade level `L`: `digs_per_trip × (gold_per_dig + L × gold_per_dig_per_upgrade)`. At level 0 that is `5 × 1 = 5`. At level 3 it is `5 × (1 + 3) = 20`.
- Upgrade cost for the next level: see Upgrades and buffs.
- Refund on build death: `gold += build_paid`.

## Edge Cases

- A Worker dies carrying a bag: the bag is lost, not refunded. The bag is gold that was never deposited.
- Gold reaches exactly the price: allowed, and gold becomes zero.
- A mine with several Workers: each Worker has its own bag and digs independently.
- A Worker that is building when its side wants to mine: it finishes the build, then mines.

## Dependencies

- Balance data (`balance-data.md`): all gold numbers.
- Units and spawning (`units-and-spawning.md`): gold pays for units.
- Upgrades and buffs (`upgrades-and-buffs.md`): upgrade levels add to mining.
- Unit behaviour and movement (`unit-behaviour-movement.md`): the mining loop states.
- Walls and towers (`walls-and-towers.md`): structures cost gold.

## Acceptance Criteria

- A Worker with no upgrades brings back 5 gold per trip.
- Each upgrade level adds 1 gold per dig, so 5 gold per trip per level.
- A purchase takes exactly its price, once, and never leaves gold below zero.
- A Worker that dies carrying a bag does not add that bag to gold.
- Income is never created outside mining.

## Decisions taken as built

- 5 gold per trip with 1 gold per dig, and +1 per dig per upgrade level. This follows your playtest review. The build plan's decisions section said 5 gold per dig (25 per trip). That's superseded.
- The mining loop never stops by itself. A Worker stops only when it dies.

## Open points

- Confirmed: 5 gold per trip (1 gold per dig, 5 digs per trip, +1 per dig per upgrade level). The build plan's 25-per-trip decision is superseded.
- Confirmed: enemy fighters target Workers. An enemy army that reaches a mine can cut that side's income (see Unit behaviour and movement).

## Source

Build plan section 5.4 and the economy parts in section 4. Your playtest review. Built in `src/game/battle.gd` (`_tick_worker`, `buy`) and `data/config.csv`.
