# Environment

Goal: it should read as a fruit world at phone size, without hiding the fruits.

## Pick one look first
Recommended: **sunny orchard**. Soft green ground, a dirt path for the lane, bright sky. Low-poly,
flat colours, to match the fruit models. Alternatives: kitchen table, market stall.

## What to build

| Item | Now | Target | Priority |
|---|---|---|---|
| Ground | Prototype grid | Grass with a clear dirt lane | Must |
| Sky and light | Default sky, one sun | Gradient sky, warm sun, soft ambient | Must |
| Castles | Block placeholders | Two fruit-themed bases, one per team colour | Must |
| Castle damage | Health bar only | 3 states: whole, cracked, rubble | Should |
| Gold mine and shaft | Yellow blobs | A mine entrance and a gold pile that reads as gold | Must |
| Lane edges | Nothing | Fences, rocks, grass tufts | Should |
| Background | Empty | Distant hills and trees, a few drifting clouds | Should |
| Walls and towers | Simple shapes | Match the castle style | Should |
| Level variety | Same for all 3 levels | Change sky and tint per level | Nice |

## Limits
- Renderer is `gl_compatibility`: no volumetric fog, no real glow effects to rely on.
- Keep scenery behind or beside the lane; nothing tall between the camera and the fighters.
- Repeated props use `MultiMeshInstance3D`.
- Only the sun casts shadows; scenery does not need them on web.
- Textures 512 px or less.

## Where it goes
- Scene: `src/Test Scenes/test_areana.tscn` (`WorldEnvironment`, `Sun`, `Lane`). Put scenery in its
  own `src/game/environment/` scene and instance it.
- Keep the `Lane` markers where they are; battle positions come from them.
- Models: `Assets/environment/`. Free CC0 sources: Kenney, Quaternius, Poly Pizza (check each file).

## Done when
Fruits are still easy to tell apart in a phone screenshot of a 60-unit fight, and the frame rate holds.
