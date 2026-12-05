# HUD and screens

## Overview

The HUD tells the player what is happening without making them read: a health bar over each unit, the gold and army counts, and a short message when an action is refused. The screens frame the match: a start screen, and an end-of-match screen that says who won and offers Play Again.

## Detailed Rules

**Unit health bars**
- Each living unit, wall, tower and castle has a health bar above it: a red heart and a frame, with a team-coloured fill. No numbers.
- The bar shrinks as health drops, and its fill shows the team colour.
- The heart is a red square until HUD art exists.

**Team marks**
- Side 0 has a solid aqua ring. Side 1 has a notched cream ring. A turned unit shows a magenta spiral.
- Colour is never the only cue (see Sides and mind control).

**Gold and army**
- Your gold and army are shown as "Gold X   Army a/b", where `a` is your army count and `b` is the army limit.
- The enemy shows its gold and army count as "Enemy gold X   army a".
- The queue length is shown next to the gold for both sides.

**Messages**
- Refused actions show a short message (a toast) with the reason. Buttons do not shake in this version.

**Start screen**
- Shown before the match. Gives the player a way to start.

**End-of-match screen**
- Shown when a castle falls. Shows which side won, and offers Play Again. Play Again starts a new match.

**Test panel**
- A debug panel for checking every value. Shows the placeholder count and the fingerprint (see Balance data). Test buttons add gold and spawn units.

**Data error screen**
- Shown when the balance data is bad at startup. Names the file, line, column and reason (see Balance data).

## Formulas

- Health bar fill: `hp / max_hp`.
- Army count shown: the side's army count from Units and spawning.

## Edge Cases

- A unit at 0 health: its bar is empty, then the unit leaves with its death.
- A unit turned mid-fight: its ring and spiral change in the same frame as the turn.
- The army count above the limit (through mind control): shown as is, e.g. 145/140.

## Dependencies

- Health, damage and death (`health-damage-death.md`): health values.
- Gold economy (`gold-economy.md`): gold values.
- Units and spawning (`units-and-spawning.md`): army counts.
- Castle and win condition (`castle-and-win.md`): the end screen's winner.
- Sides and mind control (`sides-and-mind-control.md`): ring and spiral.
- Input and ability menu (`input-and-ability-menu.md`): the toast and targeting bar.

## Acceptance Criteria

- Every living unit shows a health bar, and the bar shrinks as health drops.
- Gold and army counts match the game state on every step.
- A turned unit shows the new ring and spiral in the same frame.
- The end screen shows the correct winner and Play Again starts a new match.
- The data error screen names the file, line, column and reason.
- Every HUD element is readable on a 6-inch phone screen.

## Decisions taken as built

- Health bars use a heart and frame with a team-coloured fill, and no numbers (the build plan's rule).
- Refusals show a toast; buttons do not shake.
- The end screen offers Play Again.

## Open points

- HUD art: the heart is a placeholder square until the art is made.
- Whether the start screen needs any options beyond starting the match (not decided).
- Whether to show damage numbers on screen. The build reports them; the design has not decided.

## Source

Build plan section 4 (HUD, presentation and testing) and section 2 (phone first). Built in `src/ui/arena_ui.gd`, `src/game/unit_view.gd`, and the start and end screens.
