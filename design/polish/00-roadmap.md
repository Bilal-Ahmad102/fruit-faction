# Polish roadmap

Build plan for what comes after the 12 stories. Written 2026-12-09 from the game as it is on `main`.
Times are rough guesses for one person, not measurements.

**Scope warning:** milestones 3 and 4 exclude the map, sound and UI pages. Agree and price this
work with Brandon before doing it for him.

## Where the game is
- Plays end to end: seven fruits, abilities, a computer opponent, three levels, profile and leaderboard.
- No sound at all.
- Scenery is a prototype grid floor, block castles, a default sky and one light.
- No pause or settings menu. No idle or death animations.
- Web, phone and Discord are only partly tested.

## Order

| Phase | Work | Time | Why this order |
|---|---|---|---|
| 0 | Finish milestone 3 (test buttons, permanent link, videos) | 0.5 day | Owed and paid |
| 1 | Load size and real-phone test | 1 day | Sets the budget for art and sound |
| 2 | Sound effects, volume, mute, pause | 2 days | Biggest change in feel for the effort |
| 3 | Core juice (hits, deaths, gold, castle damage) | 2 days | Makes fights readable |
| 4 | Environment (ground, sky, castles, mine, props) | 3-4 days | Biggest change in screenshots |
| 5 | UI theme, tutorial, loading screen | 2-3 days | Needs the art direction from phase 4 |
| 6 | Music, animations, balance pass | 3+ days | Best done once the rest is stable |

## Rules for all of it
- Gameplay numbers do not change in a polish task.
- Every addition is checked on a phone in the same task, not later.
- Every third-party file gets a line in a `SOURCE.md` with its licence.
- One story per row of the other documents; build with `/dev-story`.

## Documents
- [Environment](01-environment.md) · [Sound](02-sound.md) · [Juice](03-juice.md) · [Polish](04-polish.md) · [Things you missed](05-things-you-missed.md)
