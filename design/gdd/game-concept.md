# Game concept: Fruit Faction

## Pitch

Fruit Faction is a 3D lane battle game. Two fruit armies march toward each other along one lane and fight automatically. The player wins through decisions: when to spend gold, which unit to upgrade, and the moment to fire an ability such as a meteor shower or mind control. Built in Godot 4 and exported for the web as a Discord Activity. It must work on a 6-inch phone screen.

## Design pillars

1. **Phone first.** Every unit, health bar and ability can be seen and tapped with a thumb in a crowded lane.
2. **Gold is the pressure.** Units, upgrades, walls and towers cost gold. Abilities cost cooldowns, never gold.
3. **Abilities are choices.** A triggered ability rewards good timing or targeting. If firing it is always busywork, it becomes automatic.
4. **Friendly fruit cartoon.** Defeat is a squish, a juice splash or a pop, never an injury.

## Core loop

Mine gold → buy or train units → upgrade → fight along the lane → siege the enemy castle.

## Win condition

Destroy the enemy castle. The first side to do so wins.

## Units

Worker, Archer, Twin Blader, Healer, Suicide Bomber, Cloner, Spell Caster.

Structures: wall (with a door), archer tower (up to 20 per side), and the castle.

## Economy

- Starting gold: 1,000 per side.
- Mining: 1 gold per dig, 5 digs per trip (5 gold per trip). Each upgrade level adds 1 gold per dig.
- Upgrades: 20 levels per unit type. The first level costs 2,000 gold, each further level +500, and each level adds +2 damage.
- Suicide Bomber: 1,500 gold, a late-game buy. It can be sent to a tapped enemy spot.

## Army

Up to 20 of each unit type per side, 140 in total.

## Computer opponent

Keeps workers mining, trains a mix of fighters, uses abilities when enemies are in reach, builds towers, and upgrades when rich.

## Scope

- **In:** the combat arena, the economy, all seven units, the structures, the computer opponent, the win condition, and the start and end screens.
- **Out:** online play, the human faction, and maps other than the single lane.

## Platform

Godot 4.7, web export, touch-first controls. Per-unit budget of about 3,000 to 6,000 triangles.

## Open points

Working values stay as placeholders until confirmed.

- Base stats for each unit beyond the given damage values.
- Clone health, damage and lifetime.
- Mind control: whether the player or the game picks the two targets.
- Whether mind control can turn walls and towers.
- Whether a separate Worker limit exists.

## Source

Build plan: `/home/bilal/Documents/Fruit Faction/fruit-faction-build-plan-1.pdf`. Playtest review: `/home/bilal/Documents/My game review.docx`.
