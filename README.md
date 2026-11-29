# Fruit Faction

A 3D lane battle game in Godot 4.7, built for the web so it can run as a Discord Activity.
Two armies march toward each other along one lane and fight automatically. Workers mine gold,
and gold pays for units, upgrades, walls and towers. The player wins through timing: when to
spend, what to upgrade, and the moment to trigger an ability.

This repository holds the fruit faction and its arena: seven units, their abilities, walls and
towers, gold mining, upgrades, the ability menu, a computer opponent and castles to destroy.
Online play, the second faction, more maps and menus come later.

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
godot --path .            # play the arena (src/Test Scenes/test_areana.tscn) against the computer
godot --path . --editor   # open the editor
```

In the arena:

- **Play** on the start screen begins the match; when a castle falls, **Play Again** starts a new
  one and **Main Menu** goes back. Untick **Show Start Screen** on the arena to skip it while testing.
- Bottom bar buys units. They train on top of your castle, then march.
- **Right double click** a unit (or **long press** on touch) to open its menu beside it: abilities,
  Build Wall / Build Tower for workers, and upgrades. Mind Control then asks you to click the enemies.
- Destroy the enemy castle to win.
- The computer plays the enemy (`EnemyAI`, numbers `ai_*` in `config.csv`). Untick **Enemy Ai** on
  the arena root in the Inspector to play both sides by hand with the enemy buy buttons.

The older code-built arena (`src/game/main.tscn`) with its test panel is still in the project.

## Web build

Install the Godot 4.7.2 export templates, then:

```bash
godot --headless --path . --export-release "Web" build/web/index.html
python3 -m http.server -d build/web 8000   # open http://localhost:8000
```

The preset is single-threaded, so it runs on any static host without special headers.

## Tests

```bash
godot --headless --path . -s res://tests/run_tests.gd
```

Exits 0 when every test passes. The tests cover buying, training times, caps, upgrade maths,
combat, walls, towers, mining, every ability and the computer opponent.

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

- All systems and abilities work in the arena, against the computer or by hand.
- Phone budget: textures are capped at 512 px on import (256 for bump and shine maps), Godot's automatic
  mesh LOD draws about 4,500 to 6,000 triangles per fruit at game distance, and the Spell Caster uses a
  reduced copy (`Strawberry_LP.glb`, made with Blender's Decimate). Fruits cast no shadows in web and
  phone builds. 60 fruits on screen: about 1,000 draw calls.
- No idle or death animations yet; death is a squish-and-pop in code.
- Web build: about 18 MB to download (compressed), runs in a desktop browser; not yet tested on a real phone.

Design decisions and open questions: [`design/fruit-faction-decisions.md`](design/fruit-faction-decisions.md).

## Licence

Private and confidential. All rights reserved.
