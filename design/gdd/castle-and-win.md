# Castle and win condition

## Overview

Each side has one castle at its base. Destroying the enemy castle wins the match. The castle is where the fight ends, so it is also where the fighters go when nothing else is in reach.

## Detailed Rules

- Each side has one castle, placed at its base when the match starts. Health 1,000, no attack, cannot be bought or built.
- Fighters march toward the enemy castle when no enemy is in their range, and attack it when it is in range.
- A castle is a target like any other: it takes damage through the normal path and is excluded from queries when dead.
- When a castle reaches zero health, its side loses. The other side is the winner. The match ends at once.
- Once the match is won, the simulation stops. Buys are refused with "The match is over".
- The win is announced to the end-of-match screen (see HUD and screens).

## Formulas

- Castle health: `1000`.
- Winner: the side opposite the destroyed castle.

## Edge Cases

- Both castles fall in the same step: the first to fall is recorded as the loss. Only one castle's destruction can set the winner, so the winner is decided at the first recorded loss.
- A castle is hit by splash damage from an explosion: it takes the splash like any other unit.
- Mind control on a castle: refused, castles cannot be turned.
- A buy after the win: refused, "The match is over".

## Dependencies

- Health, damage and death (`health-damage-death.md`): the castle's health and death.
- Walls and towers (`walls-and-towers.md`): structures that stand in the way.
- Sides and mind control (`sides-and-mind-control.md`): castles cannot be turned.
- HUD and screens (`hud-and-screens.md`): the end-of-match screen.

## Acceptance Criteria

- A castle at 1,000 health takes damage and reaches zero after 1,000 damage.
- When a castle reaches zero, the other side is recorded as the winner, once.
- After the win, buying and building are refused with "The match is over".
- Castles cannot be turned or bought.

## Decisions taken as built

- Castle health is 1,000, and the castle does not attack.
- The win is decided by the first castle to fall.

## Open points

- None raised by the build plan. The build plan listed the win condition as out of scope; it is now in scope (concept doc).

## Source

Concept doc (win condition). Built in `src/game/battle.gd` (`place_castles`, `hurt`, `winner`) and `data/structures.csv`.
