# Fruit Faction — decisions

The build plan PDF (`fruit-faction-build-plan.pdf`) is the spec. This file records what
changed after Brandon's answers (Nov 18) and where the build differs from the PDF.
Every number lives in `data/*.csv`; rows list their working values in `placeholders`.

## Brandon's answers, as built
| Topic | Rule | Where |
|---|---|---|
| Scale | 1 lane unit = 1 foot | `config.csv` |
| Ranges | Archer 13, tower 15, banana shot 13; poison, meteor, heal, explosion, booster all 5 | `units/abilities/structures.csv` |
| Cooldowns | Per ability, for every unit (Archer 40 s, Spell Caster 20 s) | `abilities.csv` |
| Banana shot | Upgraded base damage + 5% | `abilities.csv` `uses_unit_damage` |
| Ability bonus | Flat 5% on the upgraded base damage, applied once | `config.csv` `ability_bonus_pct` |
| Mind control | Player taps up to 2 enemy units within the caster's range; walls and towers never turn; a turned unit's gold, explosions and upgrades follow its new side | `battle.gd` |
| Clones | Original only, once, 2 clones, each with its own health bar | `abilities.csv` `clone` |
| Tower fire rate | Next arrow leaves just before the last one lands | `config.csv` `tower_lead` |
| Training | Worker 5 s, Twin Blader and Archer 10 s, others 15 s; no refunds | `units.csv` |
| Upgrades | Per unit type per side, 20 levels, 2,000 + 500 per level, +2 damage | `config.csv` |
| Unit caps | 20 per type and 30 per side (30 still to confirm with Brandon) | `config.csv` |
| Mining | Bag on the ground, 5 digs per trip, 5 gold per dig (+5 per upgrade), then walk home and empty it | `config.csv` |

## Differences from the PDF
- 4 CSV files instead of 8: `config.csv` holds economy, upgrades and limits; placeholders are a column; the schema is in `src/game/balance.gd`.
- Poison and meteor shower centre on the caster's nearest enemy in range (no ground targeting yet).
- Refused actions show a toast with the reason; buttons do not shake.
- Health bar heart is a red square until HUD art exists.
- Tests are a plain headless runner (`tests/run_tests.gd`), not gdUnit4.

## Open
- Army cap 30 vs Brandon's "20 of each type at once" (7 × 20 = 140, far over the ~60-unit phone budget).
- Placeholder stats: costs, move speeds, attack intervals, Spell Caster damage, Healer distance, build times.
- Clone stats and lifetime: same as the original and unlimited for now.
