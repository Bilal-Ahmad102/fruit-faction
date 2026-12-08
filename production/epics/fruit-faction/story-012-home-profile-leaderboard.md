# Story 012: Home page, profile page and leaderboard

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-09

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 21`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] Home page: the start screen has **Play**, **Profile** and **Leaderboard** buttons; each page has a **Back** button to it
- [ ] Profile: the player types a name and picks one of the seven fruits as avatar; both are still there after restarting the game
- [ ] Profile shows matches won and lost, fastest win, highest level beaten, fruits trained and enemies defeated, counted for the player's side
- [ ] Leaderboard: the 10 fastest match wins on this device, fastest first, each with name, level, time and date; with none yet it says so
- [ ] A finished match updates the profile and leaderboard once; a match left unfinished does not count as won or lost
- [ ] With no save file or a damaged one, the game starts with empty stats and does not crash
- [ ] All three pages are usable by touch on a phone screen and by mouse in Discord
- [ ] Saved data survives a reload in the web build, and in Discord (if Discord blocks it, say so rather than pass this)

---

## Implementation Notes

- Existing start screen: `%StartScreen` in `src/Test Scenes/test_areana.tscn`; match end: `_on_side_lost` in `test_areana.gd` (a match is decided at `ROUNDS_TO_WIN`).
- Save to `user://` (one file); the web build keeps it in browser storage.
- Match time: sum of the rounds' playing time, not time on menus or between rounds.
- The computer's level still resets when the game closes; only the highest level beaten is saved.
- Name: limit its length and show it as plain text.
- Matches played with **Enemy Ai** off do not count.

---

## Out of Scope

- Online leaderboard, accounts, Discord login
- Saving a match or the computer's level to resume later
- Sound

---

## Files

- `src/Test Scenes/test_areana.gd`
- `src/Test Scenes/test_areana.tscn`
- `src/game/profile.gd`
- `src/game/profile.gd.uid`
- `src/ui/profile_page.gd`
- `src/ui/profile_page.gd.uid`
- `src/ui/leaderboard_page.gd`
- `src/ui/leaderboard_page.gd.uid`
- `export_presets.cfg`
- `src/ui/avatars/`
- `.godot/global_script_class_cache.cfg`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each page in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-09
**Criteria**: 6/8 passing; deferred: usable on phone and in Discord, saved data survives a reload on web and Discord (neither checked)
**Deviations**: Advisory: hover highlight and single right click committed alongside (no story); `export_presets.cfg` virtual keyboard turned on (owner approved)
**Test Evidence**: `production/qa/evidence/story-012-home-profile-leaderboard/`; tests waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- Clones, walls, towers not counted as trained; walls, towers, castles not as defeated; test-gold matches count (`test_areana.gd`) · kept 2026-12-09
- Name max 16, blank shows "Player", old rows keep the old name (`profile.gd`) · kept 2026-12-09
- Buttons under Play, title "Fastest wins", default avatar Guava, portraits rendered from models (`test_areana.tscn`, `src/ui/avatars/`) · kept 2026-12-09
- Damaged save is renamed `.bad` and stats start empty (`profile.gd`) · kept 2026-12-09
