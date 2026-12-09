# Story 014: Sound

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 23`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Sound effects play for buying a unit, a unit training, melee hits, arrows, each ability, a fruit dying, the bomber fuse and blast, gold delivered, castle hit and fall, and win and lose
- [ ] A menu loop plays on the home page and a battle loop during a match
- [ ] Master, Music and SFX volume sliders and a mute switch exist and work
- [ ] The same sound cannot stack past a small limit, and repeats vary a little in pitch, so a 60-unit fight is not noise
- [ ] Sound starts only after the first tap or click and works with Play as that tap
- [ ] No sound is hurtful: pops and squishes only
- [ ] Every sound file is free to use, listed with its source and licence in `Assets/audio/SOURCE.md`

---

## Implementation Notes

- No audio exists yet. Add one manager under `src/audio/` that listens to the arena's signals; no sound code in the battle rules.
- Buses (made at runtime): Master, Music, SFX. WAV files, 2 MB in all (budget about 3 MB). Owner chose to generate every sound in code.
- Sources: none outside the project: `tools/make_sounds.py` generates every file, so there is no licence to credit. Better files can replace them later under the same names.
- Plan: `design/polish/02-sound.md`. Check Godot 4.7 web audio notes before using bus effects.

---

## Out of Scope

- Voice, ambience beyond one loop, adaptive music
- Web, phone and Discord testing

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: a retained screenshot in `production/qa/evidence/` and the owner's sign-off in `production/qa/evidence/story-014-sound-evidence.md`.

**Status**: [ ] Not yet created

---

## Files

- `tools/make_sounds.py`
- `Assets/audio/` (25 generated .wav files, their .import files and `SOURCE.md`)
- `src/audio/audio_manager.gd`
- `src/Test Scenes/test_areana.gd`

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 1/7 confirmed (licence); deferred (owner will check when playing): all effects play at the right moments, menu and battle loops, volume sliders and mute, repeat limits and pitch variation, sound starts after the first tap or click, nothing harsh. The wiring was checked by script (buses exist, music plays after a simulated click, every WAV valid, loops full length) but nothing was heard.
**Deviations**: Advisory: no UI bus or UI tick sounds, no low-castle loop and no ambience; no `default_bus_layout.tres` (buses made at runtime); sound settings are not saved between sessions; bomber fuse sound length is a guess and not matched to the real fuse
**Test Evidence**: `production/qa/evidence/story-014-sound/` and `production/qa/evidence/story-014-sound-evidence.md`; tests waived at qa.level minimal
**Reviewed by**: self, no independent review; engine check by godot-gdscript-specialist

## Calls beyond the design
- Sounds generated in code by `tools/make_sounds.py` (owner's choice), so they are basic · kept 2026-12-09
- At most 3 copies of a sound at once, 0.05 s gap, pitch within +-10% (`audio_manager.gd`) · kept 2026-12-09
- Default volumes Master 0.8, Music 0.5, SFX 0.9; sliders not saved (`audio_manager.gd`, `test_areana.gd`) · kept 2026-12-09
- Win/lose jingle after every round; coin sound only for your own workers (`audio_manager.gd`) · kept 2026-12-09
- Menu loop 90 bpm 16 s, battle loop 132 bpm 14.5 s; starts on first input, swaps without a fade (`tools/make_sounds.py`, `audio_manager.gd`) · kept 2026-12-09
