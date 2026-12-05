# Lane

## Overview

The battlefield is one straight lane, about 100 feet long (a working value). Each unit, wall, tower and castle has a single number: how far along the lane it stands. The lane records where everything is and answers one question for every part of the game: who is within this distance of this point? It never moves anything itself.

## Detailed Rules

- The lane runs from side 0's base at 0 feet to side 1's base at `lane_length` (a working value of 100 feet). Side 0 walks toward +x, side 1 toward -x.
- Each side's mine sits `mine_offset` (12 feet) in front of its own base, and new units appear `spawn_offset` (2 feet) in front of their own base.
- Range is measured centre to centre along the lane: a target is in range when `|target.pos - origin.pos| <= range`, with a 0.0001 tolerance.
- Every range question uses the same function. Targeting, healing, spells, explosions, tapping and mind control all call it, so they always agree on who is in range.
- Results are sorted nearest first. Ties go to the lower unit id, so the same situation always resolves the same way.
- Units are spread sideways on screen so a crowd does not look like one line. The spread is visual only and never changes range.
- An area effect hits every living unit within its radius of a chosen centre, measured along the lane. Its drawn band spans the lane's width and is visual only.
- Walls stop walking, not shots (see Walls and towers).

## Formulas

- In range: `|a.pos - b.pos| <= r + 0.0001`
- Side 0 base: `0`. Side 1 base: `lane_length`.
- Mine position for side s: `base(s) + dir(s) × mine_offset`, where `dir(0) = +1`, `dir(1) = -1`.
- Spawn position for side s: `base(s) + dir(s) × spawn_offset`.

## Edge Cases

- A unit exactly at a range boundary is in range (the tolerance includes equality).
- Two units at the same distance: the lower id is chosen first.
- A unit walking past the lane end is clamped to `[0, lane_length]`.
- Units at the same position have the same range distance; ties go to the lower id.
- A dead unit is never returned by a range query.

## Performance

The range query checks every living unit and sorts the matches. Each unit makes several queries per step, so the cost is roughly units × queries × sort. At about 60 units this must stay within the web budget of 30 frames per second on a mid-range phone. Measure it on the web build before adding more queries per step.

## Dependencies

- Balance data (`design/gdd/balance-data.md`): `lane_length`, `mine_offset`, `spawn_offset`, `lane_spread`.
- Sides and mind control (`sides-and-mind-control.md`): the range query can filter by side.

## Acceptance Criteria

- A target at distance exactly equal to range is returned; one a hair beyond it is not.
- Ties in distance return the lower id first, on every run.
- A query never returns a dead unit.
- Test `lane_spread`: change it, then assert that every range query returns the same units before and after.
- Spawn and mine positions match the formulas for both sides.

## Decisions taken as built

- Units have no physics engine, and the lane has no physics engine either.
- 1 lane unit equal to 1 foot.

## Open points

- Lane length (working value 100 feet) and mine distance (working value 12 feet) are placeholders in `config.csv` until the map is designed.

## Source

Build plan section 5.2. Built in `src/game/battle.gd` (lane section).
