# Ability framework

## Summary

The ability framework is the one path every ability goes through, for the player, the test tools and the computer alike. Hand-fired abilities are one button per side with a shared cooldown per unit type. Mind control is the Spell Caster's third ability, on a separate 60 s cooldown. Always-correct abilities fire by themselves on each unit. This keeps the player to a few real decisions a minute on a phone screen, instead of a tap per unit.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Balance data, Units and spawning, Targeting and attack, Lane, Sides and mind control`

## Overview

Every ability in the game is used through one path: check that the side can use it, check its cooldown, pick the unit that casts it, apply its effect, and start its cooldown. The ability menu, the test tools and the computer opponent all go through this same path, so an ability can't behave differently depending on who used it. Abilities come in two kinds. A **manual** ability is one button for the whole side, with one cooldown: the player chooses the moment ("my move"), and the game picks which unit casts it. An **automatic** ability fires by itself on each unit whenever its condition holds, like the Healer's aura, because firing it by hand would be busywork (Pillar 3). Which kind each ability is, and every cooldown, comes from the balance data. On a crowded 6-inch screen this keeps the player's decisions to a few a minute, not one per unit (Pillar 1), and it gives the computer no advantage from reacting faster.

## Detailed Rules

**Kinds of ability**

- Each ability row in `abilities.csv` has a `trigger` of `manual` or `automatic`. Ability effects and Support abilities decide which each ability is.
- Build orders (wall, tower) are a separate kind. They are given from one Worker's own menu and spend gold, not cooldown (see Walls and towers).

**Who can cast**

- A caster must be alive, not a structure, on the side using the ability, and have the ability in its unit row.

**Manual abilities**

- Each manual ability is one button for the whole side. It shows while the side has at least one living unit of a type that has the ability.
- Cooldowns are per side, per cooldown group. By default, all abilities of one unit type share one group, so using Booster Arrows also puts Multi Arrows on cooldown. An ability row can name its own group instead. Mind control has its own group, separate from Poison Cloud and Meteor Shower.
- Pressing a button runs these steps in order:
  1. If the group is on cooldown, the press is refused, showing the seconds left, rounded up.
  2. The caster is picked: the living unit of that type that is furthest along the lane toward the enemy base, among those with a valid target in its range. Ties go to the lower unit id. If no unit qualifies, the press is refused with "No [unit] in range".
  3. For a targeted ability, targeting opens, and only enemies within the picked caster's range can be tapped (see Input and ability menu).
  4. The effect is applied, the group's cooldown starts from the ability's `cooldown`, and the use is announced.
- A buff applies to every living unit of that type on the side at the moment of the cast, for its duration. Units that arrive later during that time don't get it.
- Send bomber is the one exception to step 2. Its caster is the frontmost living Suicide Bomber that has no send order yet, and it needs no target in range.
- If the caster dies during targeting, targeting ends with no cast and no cooldown.

**Automatic abilities**

- An automatic ability has no button and the player can't fire it.
- Each unit that has one checks the ability's condition every step. The condition is set by the effect's own GDD, for example "a damaged ally in range" for the Healer. When the condition holds and the unit's own cooldown is ready, the ability fires through the same path, and that unit's cooldown starts.
- Automatic cooldowns are per unit, because each unit acts on its own.

**One path for everyone**

- The computer opponent uses the same buttons, the same cooldown groups and the same caster pick, and it gets the same refusals.
- Given the same ability, the same game state and the same picked targets, the player and the computer get the same result.

## Formulas

The **cooldown tick** formula is defined as:

`cooldown_left = max(0, cooldown_left − dt)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| cooldown_left | float | 0 to 300 s | calculated | Time left, per side per group for manual abilities, per unit for automatic ones |
| dt | float | 0 to 0.25 s | calculated | The simulation step length |

**Output Range:** 0 to 300 s, never negative. A long hitch only clamps it at 0.
**Example:** 40.0 s left, step 0.033 s → 39.967 s.

The **cooldown start** formula is defined as:

`cooldown_left[side, group] = cooldown(ability)` (automatic abilities: `cooldown_left[unit] = cooldown(ability)`)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| cooldown(ability) | float | manual 1 to 300 s; automatic 0 to 300 s | data file (`abilities.csv`) | The ability's cooldown. 0 on an automatic ability means it acts every step |
| group | id | — | data file (`abilities.csv`, `cooldown_group`; blank = the unit type) | Which abilities share the timer |

**Output Range:** as the data allows. A manual cooldown below 1 s is refused at startup (see Balance data).
**Example:** a Spell Caster casts Meteor Shower (cooldown 20 s) → the Spell Caster group, which also covers Poison Cloud, is set to 20 s. Mind control, in its own group, is untouched.

The **seconds shown** formula is defined as:

`shown = ceil(cooldown_left)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| cooldown_left | float | 0 to 300 s | calculated | From the cooldown tick formula |

**Output Range:** 0 to 300 whole seconds. 0 means ready, and no number is shown.
**Example:** 39.2 s → "40s"; 0.4 s → "1s".

The **caster pick** formula is defined as:

`caster = the eligible unit with the largest front(u)`, where `front(u) = dir(side) × (u.pos − base(side))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| u.pos | float | 0 to `lane_length` | calculated (Lane) | The unit's position along the lane |
| base(side), dir(side) | float, ±1 | 0 or `lane_length`; +1 or −1 | constant (Lane) | The side's base and its marching direction |
| eligible | set | 0 to 20 units | calculated | Living units of the type with a valid target in range (Send bomber: Suicide Bombers with no send order) |

**Output Range:** one unit, or none, in which case the press is refused. Ties go to the lower unit id.
**Example:** side 0 Spell Casters at 30 ft and 42 ft, both with an enemy in range → the one at 42 ft casts.

**Cooldown values** (working values in `abilities.csv`):

| Group | Abilities | Cooldown | Reason |
|-------|-----------|----------|--------|
| Archer | Booster Arrows, Multi Arrows | 40 s | As built; one buff every 40 s, now covering every Archer |
| Twin Blader | Banana Shot | 15 s | As built; a working value |
| Spell Caster | Poison Cloud, Meteor Shower | 20 s | As built; one spell every 20 s |
| Mind control | Mind control (Spell Caster) | 60 s | A permanent swing of up to 4 units; once a minute keeps it the headline decision |
| Per unit, automatic | Healing Aura, Bomber Explosion | 0 s | Continuous (aura) or one-shot (the Bomber dies) |
| None | Clone; wall and tower builds | — | Clone is once per original; builds cost gold |

With these groups the player can make at most about 9.5 manual presses a minute (1.5 + 4 + 3 + 1), plus Send bomber, which 1,500 gold per Bomber gates.

## Edge Cases

- **If the side has no living unit of the ability's type:** the button is hidden. A press in the same step the last unit dies is refused, "No [unit] in range".
- **If units of the type are alive but none has a valid target in range:** the press is refused, "No [unit] in range". No cooldown starts.
- **If the cooldown group is on cooldown:** the press is refused with the seconds left, rounded up.
- **If two abilities in the same group are pressed in the same step:** the first one processed is used, and the second is refused because the group is now on cooldown.
- **If an ability has no target** (for example Clone, if it is manual): "a valid target in range" means "able to use it now". For Clone, that is a Cloner that hasn't cloned.
- **If a targeted ability is cast with nothing picked:** refused with a reason, and no cooldown starts.
- **If the caster dies, or is turned, during targeting:** targeting ends with no cast and no cooldown.
- **If a picked target dies or leaves the caster's range before Cast:** the Cast uses the targets still alive and in range. If none are left, it is refused and no cooldown starts.
- **If every Suicide Bomber already has a send order:** Send bomber is refused, "No free Suicide Bomber".
- **If a buffed unit is turned:** its buff ends at once. The buff was the old side's decision.
- **If a unit with an automatic ability is turned:** the ability keeps its per-unit cooldown and works for the new side from its next step.
- **If a side turns an enemy Spell Caster:** cooldown groups belong to the side, not the unit, so the extra caster adds no extra casts. It only gives the side one more possible caster.
- **If a buff is cast while the same buff is still active:** the duration resets for every unit of the type, and the effect does not stack (see Ability effects). With the current values this can't happen, because each cooldown is longer than the buff's 10 s.
- **If the match is over:** every press is refused, "The match is over", and automatic abilities stop.
- **If the computer opponent uses an ability:** it goes through the same path and gets the same refusals.

## Dependencies

**Depends on** (this system can't work without them):

- **Balance data** (`balance-data.md`): the ability rows, `trigger`, `cooldown`, `cooldown_group`, and each unit row's ability list. Hard.
- **Units and spawning** (`units-and-spawning.md`): which unit types have which abilities, and the living units of each type. Hard.
- **Targeting and attack** (`targeting-and-attack.md`): `range_of(unit)`, which decides "a valid target in range" for the caster pick and for targeting. Hard.
- **Lane** (`lane.md`): unit positions, base and direction for `front(u)`, and the shared range query. Hard.
- **Sides and mind control** (`sides-and-mind-control.md`): the one side record, which decides a caster's side and who counts as an enemy (ADR-0003). Hard.

**Used by** (these systems fire their abilities through this path):

- **Ability effects** (`ability-effects.md`): Booster Arrows, Multi Arrows, Banana Shot, Poison Cloud, Meteor Shower. Each row sets its `trigger` and cooldown group.
- **Support abilities** (`support-abilities.md`): Healing Aura and Bomber Explosion (automatic), Clone, and Send bomber.
- **Status effects** (`status-effects.md`): poison is applied through an ability's effect.
- **Sides and mind control** (`sides-and-mind-control.md`): mind control, the Spell Caster's third ability, in its own cooldown group.
- **Input and ability menu** (`input-and-ability-menu.md`): the player's way in, through the side-wide buttons, the targeting bar and the refusal messages.
- **Computer opponent** (`computer-opponent.md`): the AI's way in, using the same buttons and the same caster pick.

**See also:** Walls and towers (`walls-and-towers.md`). Build orders are given from a Worker's menu and cost gold, so they don't go through cooldowns.

## Acceptance Criteria

**Rules** (automated unit tests)

1. **GIVEN** a side with one living Archer and both Archer buffs ready, **WHEN** the player presses Booster Arrows, **THEN** Booster Arrows and Multi Arrows both show 40 s of cooldown, and pressing Multi Arrows is refused with "40s".
2. **GIVEN** a Spell Caster with an enemy in range and every Spell Caster ability ready, **WHEN** the player casts Meteor Shower, **THEN** Poison Cloud shows 20 s of cooldown, and mind control is still ready.
3. **GIVEN** side 0 Spell Casters at 30 ft and 42 ft, both with an enemy in range, **WHEN** a manual Spell Caster ability is pressed, **THEN** the one at 42 ft casts. **GIVEN** two eligible units at the same position, **THEN** the lower unit id casts.
4. **GIVEN** living Archers but no enemy within any Archer's range, **WHEN** Booster Arrows is pressed, **THEN** the press is refused with "No Archer in range", and no cooldown starts.
5. **GIVEN** a side with no living unit of a type, **THEN** none of that type's manual ability buttons is shown.
6. **GIVEN** five living Archers, **WHEN** Booster Arrows is cast, **THEN** all five have +5 range and +5 damage for 10 s. **AND GIVEN** an Archer that spawns 3 s later, **THEN** it has no bonus.
7. **GIVEN** mind control picked by a Spell Caster, **WHEN** the player taps an enemy outside that caster's range, **THEN** the tap is refused, and only enemies inside its range can be picked.
8. **GIVEN** targeting open for mind control, **WHEN** the caster dies or is turned before Cast, **THEN** targeting ends with no cast, and the mind control cooldown is still 0.
9. **GIVEN** three Suicide Bombers, two of them already with send orders, **WHEN** Send bomber is pressed, **THEN** the frontmost Bomber without an order is sent. **AND WHEN** it is pressed again, **THEN** it is refused with "No free Suicide Bomber".
10. **GIVEN** a Healer with automatic Healing Aura and a damaged ally in range, **THEN** the aura acts every step with no button shown, and the player has no way to fire it.
11. **GIVEN** the same ability, the same game state and the same picked targets, **WHEN** used once by the player's path and once by the computer opponent's path, **THEN** the caster, the targets hit and the resulting cooldown are identical.
12. **GIVEN** a dead unit or a structure, **THEN** it is never picked as a caster.

**Formulas** (automated unit tests)

13. **GIVEN** 0.1 s of cooldown left, **WHEN** a 0.25 s step runs (the largest allowed), **THEN** `cooldown_left` is 0, not negative, and the ability is usable on the next press.
14. **GIVEN** a 40 s cooldown just started, **THEN** it shows "40s". At 0.4 s left it shows "1s". At 0 it shows no number, and the button is ready.
15. **GIVEN** `abilities.csv` with a manual ability whose `cooldown` is 0, **WHEN** the game starts, **THEN** startup stops on the data error screen, naming the file, line and column.
16. **GIVEN** the mind control cooldown changed from 60 to 45 in `abilities.csv`, **WHEN** the game restarts and mind control is cast, **THEN** it shows "45s", with no code edit.

**Edge cases**

17. **GIVEN** a buffed Archer, **WHEN** it is turned, **THEN** its buff ends in the same step. (automated)
18. **GIVEN** side 0 turns an enemy Spell Caster while side 0's Spell Caster group is on cooldown, **WHEN** the player presses Poison Cloud, **THEN** it is still refused with the seconds left. (automated)
19. **GIVEN** the match is over, **WHEN** any ability button is pressed, **THEN** it is refused with "The match is over", and no automatic ability acts. (automated)
20. **GIVEN** a refused press on a 6-inch phone, **THEN** the reason appears as a readable toast, and no button shakes. (screenshot, UI story)

## Visual/Audio

- **Manual ability button:** a circle (art bible 3.3). While on cooldown it shows a radial fill in `#6E6A7C`, with the seconds in Cream. When ready, it turns Ability Violet `#B44DFF` with a Cream rim, pops to full size once, and plays a short ready chime.
- **Who cast it:** the picked caster flashes a violet ring for 0.3 s, so the player sees which unit acted (Principle 1).
- **Buff cast:** every unit of the type that gets the buff shows a short violet glint, then a small buff mark for as long as the buff lasts.
- **Targeted abilities:** while aiming, the world gets a 15–20% cool, desaturated overlay. Enemies that can be tapped stay at full value. At Cast the overlay snaps off with a short white flash. The whole moment is under 1 s of overlay (art bible 2.4).
- **Refusal:** a toast on a Plum Ink panel with Cream text and a soft, friendly "bonk" sound. No shaking, no red.
- **Automatic abilities:** no button. Their visuals belong to their own GDDs, for example Heal Mint for the aura.
- **Audio (provisional):** a press click, one ready chime per cooldown group, and the refusal bonk. Each is distinct enough to tell apart without looking. That doubles as the colourblind backup for violet against blue (art bible 4.6).

## Game Feel

- **Snap:** a press shows its feedback within one frame (about 33 ms at 30 fps), and the effect lands in the same simulation step.
- **No queued presses:** a press during cooldown is refused, not saved for later, so every cast is a choice made in the moment (Pillar 3).
- **Calm readiness:** the ready pulse runs for 2 s after the button becomes ready, then settles to a steady glow, so a full bar never strobes in the player's eye (Pillar 1).
- **Targeting:** a tapped enemy lights up in the same frame, and a second tap on it un-picks it. The Cast and Cancel buttons are at least 48 dp.
- **Target:** the player feels "I chose that moment". Never "I had to keep tapping".

## Cross-References

| Target GDD | Specific Element Referenced | Nature |
|---|---|---|
| balance-data.md | `abilities.csv` rows: `trigger`, `cooldown`, `cooldown_group`; startup validation | Data source |
| units-and-spawning.md | each unit row's ability list; the living units of a type | Data source |
| targeting-and-attack.md | `range_of(unit)` | Rule dependency |
| lane.md | positions, `base(side)`, `dir(side)`, the range query | Rule dependency |
| sides-and-mind-control.md | the side record; the mind control effect (up to 2, permanent) | Rule dependency and consumer |
| ability-effects.md | the five ability effects; buff duration and the re-cast rule | Consumer |
| support-abilities.md | Healing Aura, Bomber Explosion, Clone (once per original), Send bomber | Consumer |
| status-effects.md | poison applied by Poison Cloud | Consumer |
| input-and-ability-menu.md | side-wide buttons, the targeting bar, the refusal toast | Consumer. **Stale:** still describes the per-unit menu |
| computer-opponent.md | the AI's use path | Consumer. **Stale:** still assumes per-unit use |
| walls-and-towers.md | build orders from a Worker's menu | See also |

## Decisions

These replace the per-unit cooldowns as built (2026-12-06).

- Manual abilities are side-wide buttons. Cooldowns are per side, shared by each unit type's abilities.
- Mind control is the Spell Caster's third ability, in its own cooldown group, with a 60 s cooldown.
- The caster is the frontmost eligible unit of the type. Send bomber picks the frontmost Bomber with no order.
- Buffs affect every unit of the type alive at the cast.
- Automatic abilities fire per unit, with per-unit cooldowns.
- Refusals show a reason, and buttons don't shake (kept from the build).

## Open points

- Resolved: Archer and Spell Caster cooldowns are shared, with mind control kept separate. The placeholder cooldowns for Cloner, Healer, Bomber and Worker aren't needed (see Formulas). The Twin Blader's 15 s is a working value.
- Which abilities become automatic (Banana Shot, Clone, maybe Poison Cloud). Owned by `ability-effects.md` and `support-abilities.md` (review G-B2).
- How the side-wide buttons fit on a 6-inch screen, and how buying works. Owned by `input-and-ability-menu.md` (review W9).
- How the computer picks targets for mind control and Send bomber. Owned by `computer-opponent.md` (review F2).
- The current build (`src/game/battle.gd`, `use_ability`) still uses per-unit cooldowns and needs to change to match.

## Source

Build plan section 4 (ability framework) and open points 3 and 4. Built in `src/game/battle.gd` (`use_ability`).
