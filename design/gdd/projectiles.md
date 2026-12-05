# Projectiles

## Overview

Arrows, tower shots, spells and the banana fly along the lane at a fixed speed and hit the target when they reach it. A projectile decides its hit when it arrives, not when it is fired, so a target that moves out of reach or changes side is handled honestly.

## Detailed Rules

- A projectile is fired from a shooter toward a target, with a damage amount and a kind (arrow, spell, banana, or tower arrow).
- It moves `projectile_speed` (20 feet per second) each step toward its target's current position.
- On arrival it hits the target only if the target is still alive and still on an enemy side of the shooter. Otherwise it passes.
- A projectile keeps the side it was fired for, even if its shooter is turned later.
- Projectiles are drawn as they fly and removed when they hit or pass.
- A shot from a structure (tower) is a projectile like any other, with `from_structure` set.

## Formulas

- Travel per step: `projectile_speed × dt`
- Hit test on arrival: `target.alive and target.side != shooter.side`
- Flight time to target: `distance / projectile_speed`

## Edge Cases

- The target dies in flight: the projectile passes and does nothing.
- The target is turned in flight: the projectile passes the turned unit (it keeps its original side for this shot).
- The target moves away in flight: the projectile follows the target's current position.
- The shooter dies in flight: the projectile still arrives, because it keeps its side and damage.
- A projectile at a distance shorter than one step: hits on its first step.

## Dependencies

- Targeting and attack (`targeting-and-attack.md`): fires the projectiles.
- Health, damage and death (`health-damage-death.md`): the hit.
- Sides and mind control (`sides-and-mind-control.md`): the turned-in-flight rule.
- Ability effects (`ability-effects.md`): the banana and multi-arrow shots.

## Acceptance Criteria

- A projectile 20 feet away arrives after one second.
- A projectile whose target dies in flight deals no damage.
- A projectile whose target is turned in flight deals no damage to that unit.
- A projectile from a shooter who was turned still damages its original enemies.

## Decisions taken as built

- The arrow speed is 20 feet per second, shared by arrows, tower shots and the banana.
- A projectile is a hit decided at arrival, not at fire.

## Open points

- None raised by the build plan for this system.

## Source

Build plan section 4 (projectiles) and section 5.3 (arrows in flight). Built in `src/game/battle.gd` (`_fire`, `_move_projectiles`).
