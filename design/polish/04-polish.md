# Polish

## Interface
- One UI theme: font, button shapes, colours. Today the buttons are default grey.
- Fruit portraits on the buy buttons (reuse `src/ui/avatars/`), with price and training time.
- Ability menu with icons and a cooldown sweep instead of text only.
- Bigger touch targets; check nothing sits under a phone notch or Discord's overlay.
- Fade between screens.

## Readability
- Health bars hidden at full health, to cut clutter.
- Outline or marker so your Worker, Healer and Caster can be found in a crowd.
- Camera: check drag, add zoom limits and a "jump to front line" button.

## Loading and first run
- Branded loading screen with a progress bar.
- Short tutorial: buy a Worker, buy a fighter, use an ability. Skippable, shown once.
- Phone in portrait: show "turn your phone".

## Performance
- Measure on a real mid-range phone: frame rate and load time, 60 units and 140 a side.
- Cut the web download: check what is in the build, and whether the Effekseer plugin's need for
  extension support (a much larger `.wasm`) is worth keeping for four effects.
- Pool projectiles and effects if frames drop.

## Code and build
- Release export without the developer gold button.
- Remove or retire the old arena (`src/game/main.tscn`, `src/ui/arena_ui.gd`).
- Rename `test_areana` to a proper arena name (do it in the editor so references update).

## Bug pass
Play 10 full matches and log: units stuck or stacked, menu off screen, effects left behind,
a mind-controlled fruit keeping its old tint, a banana burst on an already dead target.
