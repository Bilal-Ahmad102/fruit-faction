# ADR-0001: Balance data format and startup validation

## Status

Proposed

> Only the user can move this to Accepted. Until then, stories that depend on it stay Blocked.

## Date

2026-12-03

## Last Verified

2026-12-03

## Decision Makers

Bilal (project owner). Drafted from the build plan and the Brandon project's working build.

## Summary

Every gameplay number lives in four CSV files, read and checked by the game at startup. A bad file stops the game with the file, line, column and reason, so no value is ever guessed.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (per `docs/engine-reference/godot/VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md` |
| **Post-Cutoff APIs Used** | None claimed. File reading uses plain file access; confirm against the engine reference before implementing. |
| **Verification Required** | Load a valid set and a deliberately broken set on the installed editor, and check the error screen names file, line, column and reason. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | Every system that reads a number: units and spawning, economy, combat, abilities, structures, computer opponent, HUD |
| **Blocks** | Every story in systems 2 to 19 of `design/systems-index.md` |
| **Ordering Note** | Must be Accepted before any gameplay code is written. |

## Context

### Problem Statement

Every system needs numbers, and balance changes often. The numbers must be editable without touching code, and a mistake in them must never pass silently into play.

### Current State

The Brandon project already works this way: four CSV files, a schema in `src/game/balance.gd`, and a startup check that stops the game on error. Its decisions record lists this as built.

### Constraints

- Files must open in a spreadsheet and in a plain text editor, with no conversion step.
- The web build must read the same files as the desktop build.
- The game must not guess a missing or wrong value.

### Requirements

- Every number that changes an outcome is read from the files, never hardcoded.
- A bad file stops startup with a message naming file, line, column and reason.
- Placeholder values are marked, and the count is visible in the debug panel.
- A fingerprint identifies the data version in the build.

## Decision

Balance data is four CSV files: `units.csv`, `abilities.csv`, `structures.csv` and `config.csv`. A single schema in the loader code defines each column's type and allowed range. The game loads all four at startup, checks every cell, and refuses to start on any error.

### Architecture Diagram

```
data/units.csv ─┐
data/abilities.csv ─┼─► Balance.load_dir() ─► schema check ─┬─► ok: game starts
data/structures.csv ─┤                                       └─► error: stop screen (file, line, column, reason)
data/config.csv ─┘
```

### Key Interfaces

- `Balance.load_dir(dir) -> Balance`: loads the four files; `errors` is empty on success.
- `Balance.parse(texts) -> Balance`: the same check on text, for tests.
- `Balance.fingerprint`: an 8-character code from the file contents.

### Implementation Guidelines

- Must: read every gameplay value through the loaded `Balance` object.
- Must never: write a gameplay value as a literal in code.
- Must: stop startup on any schema error, and name file, line, column and reason.
- Must never: guess or silently default a missing value.
- Must: record each working value in the row's `placeholders` column.

## Alternatives Considered

### Alternative 1: Eight files (economy, upgrades and limits split out)
- **Description**: The build plan's split, with one file per concern.
- **Pros**: Each file is smaller and narrower.
- **Cons**: More files to open when tuning one interaction, and more cross-file references to check.
- **Estimated Effort**: Moderate. Loader and checks change.
- **Rejection Reason**: Not rejected yet. It is the open alternative for the user to decide. The current build uses four.

### Alternative 2: Schema in a separate file
- **Description**: The build plan's proposal. The schema is a data file the loader reads.
- **Pros**: Editable without touching code.
- **Cons**: One more file that can drift from the loader's expectations.
- **Estimated Effort**: Low to moderate.
- **Rejection Reason**: Not rejected yet. The current build keeps the schema in code. Confirm which to use.

### Alternative 3: JSON or resource files
- **Description**: Structured data files instead of CSV.
- **Pros**: Nested data, and types are explicit.
- **Cons**: Not editable in a spreadsheet without a conversion step, which the build plan rules out.
- **Estimated Effort**: Moderate.
- **Rejection Reason**: Breaks the requirement to edit in a spreadsheet.

## Consequences

### Positive
- Balance changes are data edits, not code edits.
- A bad value cannot reach play unnoticed.

### Negative
- Every new column needs a schema entry before data can use it.
- The error screen must be built and kept working.

### Neutral
- The files are plain text, so they diff cleanly in version control.

## Risks

- **Risk:** the schema in code and the CSV headers drift apart. **Mitigation:** the test suite loads the real files and fails on a mismatch.
- **Risk:** a placeholder ships as a final value. **Mitigation:** the debug panel shows the placeholder count, and the release gate checks it.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `design/gdd/balance-data.md` | Every number comes from the files, one home per fact | Four files, one loader, one schema |
| `design/gdd/balance-data.md` | Bad data stops the game with file, line, column and reason | Startup check on every cell |
| `design/gdd/balance-data.md` | Placeholders are marked and countable | `placeholders` column, read by the loader |

## Performance Implications

- **CPU**: One read and one check at startup. Negligible at this data size.
- **Memory**: A few kilobytes of data.
- **Load Time**: Small. Measure on the web build.
- **Network**: None.

## Migration Plan

None. This is the first system written in the new project.

**Rollback plan**: If the format proves wrong, write a new ADR and supersede this one. Data migration is a one-time script.

## Validation Criteria

- A valid set of files starts the game.
- A broken file produces the error screen with the correct file, line, column and reason, for each case in the design doc's Edge Cases.
- The test suite passes against the real data files.

## Related

- `design/gdd/balance-data.md`: the design this decision serves.
- `design/gdd/game-concept.md`: the game this serves.
- Brandon project, `design/fruit-faction-decisions.md`: the working build this follows.
