# Test Evidence: Team colours

> **Story**: `production/epics/fruit-faction/story-009-team-colours.md`
> **Story Type**: Visual/Feel
> **Date**: 2026-12-07
> **Tester**: the owner (looked at the screenshots) and Claude (took them)
> **Build / Commit**: branch `balance/playtest-review`, uncommitted on top of 0972cb8

## What Was Tested

The real arena (`src/Test Scenes/test_areana.tscn`) with six fruits per side standing close together, rendered at 844x390 (phone landscape simulation) and 1280x720. Covers AC-1 to AC-4.

**Acceptance criteria covered**: AC-1, AC-2, AC-3, AC-4

## Acceptance Criteria Results

| # | Criterion (from story) | Result | Notes |
|---|----------------------|--------|-------|
| AC-1 | Your units and the enemy's can be told apart at a glance without looking at the ring | PASS | Yours aqua-green, the enemy's warm cream; models still recognisable |
| AC-2 | The two team colours come from data, not code | PASS | `team_color_you`, `team_color_enemy` in `data/config.csv`; a script set red and blue in memory and the live arena followed |
| AC-3 | It is readable on a phone-sized landscape screen (844x390) | PASS | Readable; fruits are small at this size |
| AC-4 | The web build is not heavier or slower for phones (no extra textures) | PASS (by design, not measured) | One shared see-through material per side, no textures; not measured on a phone or the web build |

## Screenshots / Video

| # | Filename | What It Shows | Acceptance Criterion |
|---|----------|--------------|----------------------|
| 1 | `story-009-team-colours/844x390.png` | both armies at phone size | AC-1, AC-3 |
| 2 | `story-009-team-colours/1280x720.png` | both armies at 1280x720 | AC-1 |

## Test Conditions

- **Game state at start**: level 1, enemy computer off, six fruits per side placed mid-lane by a throwaway script
- **Platform / hardware**: desktop Godot 4.7.2 window; the 844x390 shot is a screen-size simulation, not a real phone
- **Framerate during test**: not measured
- **Any special setup required**: camera moved closer than the arena default so fruits are visible

## Observations

- Tint strength is 0.45. At 0.0 the sides differ only by ring; at 0.55 the aqua side washes out to grey.
- Not seen with the tint on: hit and heal flashes, the turned spiral.
- Castles, towers, walls and training-timer previews are not tinted.

## Sign-Off

| Role | Name | Decision | Date |
|------|------|----------|------|
| Owner (look and feel) | the owner | [x] Approved | 2026-12-07 |
