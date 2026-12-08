# Story 005: Play in Discord on PC

> **Epic**: Fruit Faction
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**:2026-12-07

## Context

**GDD**: `design/game-brief.md`
**Requirement**: `Brief MVP feature 14`

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal)

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] The web build loads inside Discord desktop as a Discord Activity
- [ ] A full match can be played with the mouse
- [ ] The right double-click unit menu and mind control targeting work
- [ ] The game fits the Activity window with no cut-off controls
- [ ] The phone web build still works
- [ ] The setup steps (developer application, HTTPS hosting) are written down

---

## Implementation Notes

- Check Discord's current Activity documentation before building; none of it is in this repo.
- The owner creates the Discord application and chooses the hosting. Keep any client secret out of the repo.

---

## Out of Scope

- Multiplayer
- Saving progress

---

## Files

- `export_presets.cfg`
- `docs/discord-setup.md`
- `build/web/` (re-exported, includes `discord-sdk.mjs`; not tracked in git)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: Test: waived at qa.level minimal. A retained screenshot of the game running in Discord in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-07
**Criteria**: 6/6 passing (mouse match, mind control, window fit and phone build confirmed by the owner)
**Deviations**: Advisory: hosting is a temporary Cloudflare quick tunnel from the owner's PC (new address on each restart, to be set in URL Mappings); no screenshot of the mind control menu or the phone build; the web build stops at "WebGL2 missing" in Firefox on this PC.
**Test Evidence**: `production/qa/evidence/story-005-discord-pc/02-discord-match.png`; automated test waived at qa.level minimal
**Reviewed by**: self, no independent review

## Calls beyond the design
- Discord SDK 2.5.0 is a local file, `build/web/discord-sdk.mjs`, not in git; re-download step in `docs/discord-setup.md` · kept 2026-12-07
- Discord code runs only when the URL has `frame_id` and `instance_id` (`export_presets.cfg`) · kept 2026-12-07
- The game does not wait for Discord's `ready()` handshake before starting (`export_presets.cfg`) · kept 2026-12-07
