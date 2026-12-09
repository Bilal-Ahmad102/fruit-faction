# Sound

There is no audio in the project today.

## Style
Squishy, bouncy, cartoon. Nothing that sounds like injury (design rule: pop and squish, never hurt).

## Sound effects

| Event | Sound | Hook | Priority |
|---|---|---|---|
| Buy unit / not enough gold | Click, buzz | `buy()` | Must |
| Unit trained | Soft "pop" | `unit_added` | Must |
| Melee hit, arrow, banana, spell | Thwack, twang, whoosh | `attacked`, `projectile_added` | Must |
| Fruit dies | Splat | `unit_removed` | Must |
| Bomber fuse and explosion | Rising hiss, big boom | `effect` ("explode") | Must |
| Each ability | One distinct sound each | `ability_used`, `effect` | Should |
| Heal | Quiet chime, throttled | `healed` | Nice |
| Gold deposited | Coin clink | where a worker adds to gold | Should |
| Castle hit, castle falls | Thud, crumble | `damaged`, `side_lost` | Must |
| Win, lose | Two short jingles | `_on_side_lost` | Must |
| Menu open, button hover and press | UI ticks | UI | Should |

## Music and ambience
- Menu loop, battle loop, optional faster loop when a castle is low.
- Quiet outdoor ambience (birds, wind).

## Rules
- Buses: `Master`, `Music`, `SFX`, `UI`; each with a volume slider and a master mute.
- Limit voices: at most a few of the same sound at once, or a big fight turns to noise.
- Vary pitch a little (about ±10%) so repeats do not grate.
- Browsers start audio only after a tap or click; the Play button covers that.
- Check how web audio playback behaves in Godot 4.7 before using bus effects.
- OGG for music, short WAV or OGG for effects. Keep the total under about 3 MB.
- One `src/audio/` manager listening to `Battle` signals; no sound code inside battle rules.

## Sources
Kenney audio packs (CC0), freesound.org filtered to CC0, OpenGameArt. Record each in `Assets/audio/SOURCE.md`.

## Done when
A full match is understandable with eyes half closed, mute works, and it plays in Discord and on a phone.
