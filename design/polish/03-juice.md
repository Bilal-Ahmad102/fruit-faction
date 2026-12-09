# Juice

Feedback that makes actions feel good. Small, short, and never in the way of reading the fight.

## Already in
Hit shake, damage and heal numbers, squish-pop on death, ability effects with juice splashes,
bomber camera shake, hover highlight.

## To add

| Moment | Addition | Priority |
|---|---|---|
| Hit | White flash on the target, 2-3 juice drops in its fruit colour | Must |
| Death | Splat decal on the ground that fades | Must |
| Spawn | Drop in with a squash and bounce | Should |
| Attack | Small lunge, squash on impact | Should |
| Arrows and bananas | Short trail | Nice |
| Gold deposit | Floating "+N", coins fly to the counter, counter bumps | Must |
| Buy button | Press squash, cooldown sweep, shake when refused | Should |
| Castle hit | Shake, falling chunks, health bar lags behind in white | Must |
| Castle falls | Slow motion, camera push, big burst | Must |
| Round start | "Ready... Go!" | Should |
| Win / lose | Confetti or wilt, stats counting up | Should |
| Upgrade bought | Ring burst on every unit of that type | Should |

## Limits
- Budget for 140 units a side: effects on ordinary hits must be tiny and capped (for example, 12 at once).
- Camera shake only for bomber, meteor and castle. Add a "screen shake" off switch.
- Slow motion changes only what is drawn, or is applied equally to both sides; it must not change results.
- Reuse `juice_drops.tscn` and the `effect_scenes` map in the arena.
- Timings and sizes are `@export` values so they can be tuned in the editor.

## Done when
Each Must row is visible in a retained screenshot or clip, and a 60-unit fight stays smooth on a phone.
