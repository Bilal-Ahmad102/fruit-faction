# Balance data

## Overview

Every number that changes how the game plays lives in data files, not in code. The game checks those files every time it starts, and it refuses to run on bad data rather than guessing a value. A silent guess would be a hidden balance change. Format and loading are recorded in `docs/architecture/adr-0001-balance-data-format.md`.

## Detailed Rules

- The data is four CSV files, edited directly in any spreadsheet or text editor: `units.csv`, `abilities.csv`, `structures.csv` and `config.csv`. Each file's columns, types and allowed ranges are defined in one schema kept in code.
- Each row has a `placeholders` column that lists the columns still on working values. Each placeholder value is marked, so it is never mistaken for a final number.
- The game loads and checks all four files at startup. Any error stops the game with a screen that names the file, line, column and reason.
- Both sides read the same numbers. There are no per-side values. A side decides only who is an enemy.
- Each fact is stored in exactly one cell. A gold price appears only in `units.csv`, `structures.csv`, or `config.csv`, so one price cannot differ between screens.
- Upgrade curves are stored as their rule (start cost, step, max level, damage per level), not as a row per level.
- A data fingerprint, an 8-character code built from the file contents, is shown in the game so a build can be checked against the latest edits.

## Formulas

- Upgrade cost for the next level: `cost = upgrade_start_cost + upgrade_cost_step × current_level`. With 2,000 and 500, level 0 costs 2,000 and level 19 costs 11,500.
- Upgrade levels are capped at `upgrade_max_level` (20).
- Fingerprint: `md5(units.csv + abilities.csv + structures.csv + config.csv)`, first 8 hex characters.

## Edge Cases

- A file saved with semicolons instead of commas: stop with "save as CSV UTF-8 (comma delimited)".
- Excel's `#N/A` in a cell: stop with the hint to use lowercase `n/a`.
- A missing or empty file: stop and name the file.
- A value outside its allowed range: stop and name the cell.
- A misspelled column name: stop and name the column.
- A reference to an ability or structure that does not exist: stop and name the row.
- A placeholder column left empty: stop. Working values must be written, even if they are placeholders.

## Dependencies

None upstream. Every other system reads its numbers from these files.

## Acceptance Criteria

- Each bad-data case in Edge Cases stops the game with the file, line, column and reason shown.
- A valid set of files starts the game, and the placeholder count in the debug panel matches the rows marked as placeholders.
- Changing a value in a CSV and restarting changes the in-game value, with no code edit.
- The fingerprint changes when any cell changes.

## Decisions taken as built

These were open in the build plan. The current build answers them this way, and this doc follows it. Either can be changed by a new ADR.

- **Four files, not eight.** The build plan proposed eight (separating economy, upgrades and limits). The current build keeps them in `config.csv`.
- **Schema in code, not a separate file.** The build plan proposed a schema file. The current build keeps it in the loader code.

## Source

Build plan: `/home/bilal/Documents/Fruit Faction/fruit-faction-build-plan-1.pdf`, section 5.1. Decisions record: `/home/bilal/Desktop/Brandon/design/fruit-faction-decisions.md`.
