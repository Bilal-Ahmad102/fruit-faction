# Fruit Faction

A 3D lane battle game in Godot 4.7, built for the web so it can run as a Discord Activity.
Two armies march toward each other along one lane and fight automatically. Workers mine gold,
and gold pays for units, upgrades, walls and towers. The player wins through timing: when to
spend, what to upgrade, and the moment to trigger an ability.

This repository holds the fruit faction and its test arena: seven units, their abilities,
walls and towers, gold mining, upgrades and the ability menu. Online play, the second faction,
maps, menus, a computer opponent and a win condition come later.

## Units

| Unit | Model | Abilities |
|---|---|---|
| Worker | Guava | Mines gold (5 digs per trip), builds walls and archer towers |
| Archer | Watermelon | Booster Arrows, Multi Arrows |
| Twin Blader | Banana | Banana Shot |
| Healer | Grape | Healing aura (automatic, cures poison) |
| Suicide Bomber | Orange | Explodes on contact |
| Cloner | Plum | Clone (2 clones, once, original only) |
| Spell Caster | Strawberry | Poison, Meteor Shower, Mind Control |

## Run it

Needs Godot 4.7.

```bash
godot --path .            # play the test arena
godot --path . --editor   # open the editor
```

In the arena:

- **Right double click** a unit (or **long press** on touch) to open its ability menu beside it.
- **Drag** to pan along the lane.
- Bottom bar buys units. **Test** (top left) spawns units, adds gold and upgrades for either side,
  and shows the data fingerprint and how many placeholder values remain.

## Tests

```bash
godot --headless --path . -s res://tests/run_tests.gd
```

Exits 0 when every test passes. The tests cover buying, training times, caps, upgrade maths,
combat, walls, towers, mining and every ability.

## Changing the balance

Every gameplay number lives in `data/`, editable in Excel or any text editor. Save as
**CSV UTF-8 (comma delimited)**.

| File | Holds |
|---|---|
| `data/units.csv` | Health, damage, speed, range, cost, training time, model, animation names |
| `data/abilities.csv` | Cooldowns, ranges, damage, durations |
| `data/structures.csv` | Walls and towers |
| `data/config.csv` | Economy, upgrades, unit caps, lane size (1 lane unit = 1 foot) |

The game checks the files on every start. A wrong value stops it with a screen naming the
file, line, column and reason. Working values that are not final are listed in each row's
`placeholders` column.

## Project layout

```
data/              balance CSV files
src/game/          battle rules (battle.gd), data loading (balance.gd), arena and unit visuals
src/ui/            HUD, ability menu, test panel
tests/             headless test runner
Assets/            fruit models (GLB and Blender)
design/            design decisions
```

Rules live in `src/game/battle.gd` with no visuals, so they can be tested headless.
The arena and UI only read state and send requests.

## Status

- All systems and abilities work in the test arena.
- Healer and Cloner show placeholder capsules until their models are exported as light GLBs.
- Models need reducing for phones (target 3,000 to 6,000 triangles and 40 bones or fewer per unit).
- No idle or death animations yet; death is a squish-and-pop in code.
- Web export and phone performance not yet tested.

Design decisions and open questions: [`design/fruit-faction-decisions.md`](design/fruit-faction-decisions.md).

## Licence

Private and confidential. All rights reserved.
