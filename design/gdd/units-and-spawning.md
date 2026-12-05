# Units and spawning

## Overview

This system defines each unit type, sells and trains units, and spawns them in front of their base. Its guiding idea: every coin becomes a soldier, and a purchase is honest. You pay once, and the unit appears after its training time.

## Detailed Rules

- Unit types come from `units.csv`: health, damage, move speed, attack range, attack interval, hit timing, cost, training time, death time, role, and ability list.
- Buying is one step. The game checks the army limit and the per-type limit, then gold, then takes the cost exactly once and queues the unit. If any check fails, nothing is taken and the reason is shown.
- One training queue per side, first in first out. Buying five at once takes five times as long.
- Training time is exact. A unit appears exactly `train_time` after payment, whatever the frame rate, even after a hitch: leftover time carries to the next unit in line.
- A paid unit cannot be cancelled in this version. Its cost is not refunded.
- Army limit per side: `army_limit` (140). The per-type limit: `per_type_limit` (20). Units in training, alive and dying all count against both limits.
- Clones and test-button units are free spawns: they skip the price and the training time, but not the limits.
- Each unit appears `spawn_offset` in front of its own base.
- The Worker counts toward the per-type limit like any other unit type.
- Turning enemies with mind control can push a side above the army limit. That blocks new spawns until units die. Units already alive are never removed for it.
- Death is handled by Health, damage and death.

## Formulas

- Army count for a side: `queue_length + alive_units + dying_units` (structures excluded).
- Type count: the same, filtered to one type.
- A buy is allowed when `army + 1 <= army_limit`, `type_count + 1 <= per_type_limit`, and `gold >= cost`.
- Training: each unit in the queue counts down `train_time` seconds; overflow time carries to the next unit.

## Edge Cases

- Buying at a full army: refused, "Army is full (140)".
- Buying the 21st of one type: refused, "Max 20 <name>".
- Buying with too little gold: refused, "Not enough gold". Nothing is taken.
- A clone at the army limit: refused, with the same reason as a buy.
- Five buys in one step with gold for two: the first two are accepted, the rest are refused, each with its reason.
- A hitch: a long frame spawns every unit whose time has passed, in order, without losing time.

## Dependencies

- Balance data (`balance-data.md`): all costs, times and limits.
- Health, damage and death (`health-damage-death.md`): max health and death length.
- Gold economy (`gold-economy.md`): the gold that pays.
- Ability framework (`ability-framework.md`): clones are a free spawn.

## Acceptance Criteria

- Buying a 150-gold unit with 150 gold takes exactly 150 gold and queues one unit.
- The unit appears exactly `train_time` after payment, at any frame rate.
- Buying five units in a row takes five times the training time in total.
- The 21st unit of one type is refused, and nothing is taken.
- Army count includes queued, alive and dying units.
- The Worker counts against the per-type limit.

## Decisions taken as built

- The army limit is 140 per side (7 unit types × 20), and the per-type limit is 20. This follows your answer that each type can have up to 20 at once.
- A paid unit cannot be cancelled.
- The Worker counts toward the per-type limit.

## Open points

- Whether Workers have their own separate limit (build plan open point 16). Current build: they count toward the per-type limit.
- The build plan's 30-unit army limit is superseded by the 20-per-type decision. Confirm 140 as the total.

## Source

Build plan section 5.4. Built in `src/game/battle.gd` (`buy`, `_room`, `_spawn`, `_train`). Decisions: your answers on unit limits.
