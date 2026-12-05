# Cross-GDD Review Report

Date: 2026-12-05
GDDs Reviewed: 19 of 19 present
Not read: none
Focus: full (consistency, design theory and scenario walkthrough all ran)
Systems Covered: balance data, lane, sides and mind control, health/damage/death, units and spawning, gold economy, unit behaviour and movement, targeting and attack, projectiles, upgrades and buffs, ability framework, status effects, ability effects, support abilities, walls and towers, castle and win condition, computer opponent, input and ability menu, HUD and screens

**Coverage limits (do not read these as clean):**
- Unit stats (cost, speed, attack range, attack interval, train time, base damage except Archer 12, Bomber 15, tower 10) are in no GDD, and no `units.csv` exists in the repo. Time-to-kill, real income per second and heal-versus-damage are bounded, not computed. Findings that depend on them are marked as estimates.
- Edge Cases sections were not loaded, except one targeted search (clone at the limit is covered there; turn-during-build and healer stacking are not).
- No GDD has a Cross-References table, and the entity registry (`design/registry/entities.yaml`) does not exist. The prose scan was the only reference check. Run `/consistency-check` after this review to populate the registry.
- No GDD has a Player Fantasy section (advisory at `standard`). Pillar and fantasy checks used each doc's Overview and rules instead.

---

### Consistency Issues

#### Blocking (must resolve before architecture begins)

🔴 **C1. Mind control has no owning unit and no cooldown**
`sides-and-mind-control.md` defines the effect fully but never names its caster or cooldown. `ability-framework.md` lists cooldowns only for "Archer 40 s, Spell Caster 20 s, Twin Blader 15 s", and `ability-effects.md` gives the Spell Caster Poison Cloud and Meteor Shower. No data file exists that could carry it. The mind-control acceptance criteria in `sides-and-mind-control.md` and `input-and-ability-menu.md` cannot be tested. Options: assign it to an existing unit and give it a cooldown; add an 8th unit type (changes the 140 = 7 × 20 army limit in `units-and-spawning.md`); or move the effect's ownership into an effects GDD.

🔴 **B7. A Worker turned during a build is undefined**
`sides-and-mind-control.md`: "A turned worker resets to walk to the mine, on its next step." `walls-and-towers.md`, `gold-economy.md` and `health-damage-death.md` refund only "If the Worker dies during the build". After a turn, the paid gold, the half-built structure and the side's structure count are all undefined. Options: cancel and refund the original side; finish the build for the original side; or the build passes to the new side.

#### Warnings (should resolve, but won't block)

⚠️ **A1. Dependencies lists mix "depends on" with "used by".** Ten GDDs list edges that point the opposite way from the systems index (for example `lane.md` lists Sides; `health-damage-death.md` lists Units, Gold and Castle; `ability-framework.md` lists Input, Computer and every effect system). Options: split each list into "Depends on" and "Used by", or change the index.

⚠️ **A2. Index edges missing from the GDDs.** `health-damage-death.md` omits Sides; `unit-behaviour-movement.md` omits Units; `ability-framework.md` omits Targeting; `status-effects.md` omits Ability framework; `hud-and-screens.md` uses Balance data (placeholder count, fingerprint, data error screen) but neither it nor the index has that edge.

⚠️ **A3. One-way references.** 14 GDDs list a system that does not list them back (for example `computer-opponent.md` lists Units, Gold, Upgrades, Walls and Castle, and none of those list it). Fixing A1 resolves most of them.

⚠️ **B1. Projectile side after its shooter is turned.** `projectiles.md` rule: "A projectile keeps the side it was fired for". Its formula: `target.alive and target.side != shooter.side` reads the shooter's current side, which breaks the rule and its own acceptance criterion. Option: store the side on the projectile.

⚠️ **B2. Where a build happens.** `walls-and-towers.md`: "The build starts at the Worker's current position". `unit-behaviour-movement.md`: "A Worker ordered to build walks to its build spot." This decides whether placement is a player choice, and where the computer's tower lands.

⚠️ **B3. Where clones appear.** `units-and-spawning.md`: every unit appears `spawn_offset` in front of its base, with no placement exception for free spawns. `support-abilities.md`: clones are "placed just behind the original".

⚠️ **B4. Who an area effect hits.** `lane.md`: "hits every living unit within its radius". `ability-effects.md` and `status-effects.md` say enemies only, and Poison skips structures. Option: Lane states that side and kind filtering belongs to the caller.

⚠️ **B5. Tapping and the shared range function.** `lane.md` says tapping uses the lane range query and the sideways spread never changes range. `input-and-ability-menu.md` picks by a 64 px screen radius, which the spread does change. Option: drop "tapping" from Lane's list.

⚠️ **B6 / E3. Healing auras have no stacking rule.** `support-abilities.md` heals 5 hp/s per Healer and does not say whether auras add up. If they do, 20 Healers heal 100 hp/s on every ally within 5 ft (all units have 100 hp), which may make a blob unkillable. Compare `status-effects.md`: poison does not stack. It is also unstated whether auras heal structures.

⚠️ **B8. The Healer has no `dead` state** in `unit-behaviour-movement.md`, while its acceptance criterion requires every unit to be in exactly one state.

⚠️ **C2. Clone expiry.** `health-damage-death.md` mentions "an expiring clone"; `support-abilities.md` says clones have no lifetime.

⚠️ **C3. Shots over walls.** `walls-and-towers.md` cites Projectiles for "Shots and spells fly over walls"; the rule exists only in `lane.md`.

⚠️ **C4. The upgrades worked example cannot happen.** `upgrades-and-buffs.md` tests an Archer with the 5% bonus, but only Banana Shot (Twin Blader) uses the bonus; the Archer's abilities are flat buffs.

⚠️ **C5. Bomber damage and upgrades.** `support-abilities.md` uses `unit_damage` (15); `upgrades-and-buffs.md` adds +2 per level to every unit of the type. A level-20 bomber hits for 15 or 55.

⚠️ **D1. Two owners for the upgrade cost curve and cap** (`balance-data.md` and `upgrades-and-buffs.md`). They agree today.

⚠️ **D2. Three owners for the build-death refund** (`health-damage-death.md`, `gold-economy.md`, `walls-and-towers.md`). The health system defines a gold rule.

⚠️ **E1. Tower fire rate has no ceiling at close range.** See Game Design B3 (same issue).

⚠️ **E2. Income against prices.** Income ceiling is 1 gold/s per level-0 Worker before walking time. Maxing one type's upgrades costs 135,000 gold (945,000 for all 7), at least 1.9 hours at the 20-Worker cap. No GDD states a target match length to check prices against.

⚠️ **E4. Performance budget versus caps.** `lane.md` budgets about 60 units at 30 fps; the caps allow 280 units plus 80 structures, plus castles and projectiles.

⚠️ **F1. How many units mind control turns.** `sides-and-mind-control.md` criterion: "exactly `amount`"; its formula and `input-and-ability-menu.md`: "up to" / "at most 2".

⚠️ **F2. Menu and computer give the same result.** `ability-framework.md` requires it, but targeted abilities are picked by the player's taps, and `computer-opponent.md` never says how the computer picks targets.

ℹ️ Info: no Cross-References tables (A4); per-unit upgrades after a turn still open in Sides but stated in Upgrades (B9); Twin Blader cooldown both decided and a placeholder (C6); cooldowns placeholdered for passive or once-only abilities (C7); variable name mismatches (C8); the two earlier Lane review findings look fixed in the current text, for the Lane reviewer to confirm (C9); bomber targets a unit, not the concept's tapped spot (C10); 11 values defined twice in agreeing form (D3); computer retries an upgrade it cannot afford every second from level 5 (E5); wall, tower and bomber value against unit scaling (E6); blow splitting can give fractional damage (E7); debug gold breaks "income only from mining" (F3); turning your own unit cannot be done from the menu (F4).

---

### Game Design Issues

#### Blocking

🔴 **G-B1. Per-unit triggered abilities overload the player and give the computer an execution edge** (attention budget; Pillar 1)
`ability-framework.md`: "Cooldowns are per ability, per unit." Each cast needs a 0.45 s hold on the right unit (`input-and-ability-menu.md`). A modest army (5 Archers, 5 Twin Bladers, 3 Spell Casters) gives about 53 ability uses per minute; a full army about 260. Seven systems need active decisions at once mid-match (buy, upgrade, abilities, mind-control picking, bomber send, builds, panning) against a comfortable limit of 4, on a 6-inch phone. The computer fires every ready ability every second at no cost. The match rewards tap speed, not the decisions the concept promises. Options: side-wide abilities per unit type (one button, one cooldown); one tap fires every ready unit of that type; make always-correct abilities automatic; cap the hand-managed ability units.

🔴 **G-B2. Several abilities are always right to fire the moment they are ready** (Pillar 3)
`ability-effects.md` says none should be "the best play the moment it is ready", but Banana Shot fires at the nearest enemy (+1 damage from the 5% bonus at base 12), Poison and Meteor centre on the nearest enemy with no friendly fire and no cost, and Clone (`support-abilities.md`) is once per original with no lifetime, so waiting never pays. Pillar 3 itself says such abilities become automatic, and the Healer already follows that rule. Options: make Banana, Clone and perhaps Poison automatic; add a real timing trade-off (ground targeting, friendly fire, wind-up, clone lifetime); keep fewer, stronger manual abilities.

🔴 **G-B3. Tower fire rate goes to infinity at close range** (dominant strategy; also consistency E1)
`walls-and-towers.md` and `targeting-and-attack.md`: next-shot delay `distance / projectile_speed × 0.9`, damage 10. At 15 ft: 14.8 damage/s. At 1 ft: 222 damage/s. At 0 ft the delay is 0, so the tower fires every step and its damage depends on frame rate. Towers do not block walking, so every attacker reaches 0 ft; a 100 hp melee unit dies in under half a second. Melee cannot siege towers, a fortified base may stall the match, and frame-rate dependence breaks the "same situation plays the same" rule. Options: fixed tower attack interval (keep the lead for visuals); a minimum delay; or record it as intended point defence.

#### Warnings

⚠️ **W1. The first Worker upgrade dominates, and income snowballs with no catch-up.** Worker level 1 (2,000 gold) doubles income; Archer level 1 adds about 17% damage. No bounties or comeback income. Options: separate economy upgrade, diminishing mining gains, catch-up income.

⚠️ **W2. A starting-gold rush probably beats investing** (estimate, needs unit stats). The castle has 1,000 hp and no attack, nobody can afford a tower at the start, and no doc says whether sides start with Workers.

⚠️ **W3. The Suicide Bomber is never worth buying.** 1,500 gold for 15 damage per enemy in 5 ft; one free Meteor (25, every 20 s) beats it. It is the only unit the player aims, so the one aiming mechanic goes unused.

⚠️ **W4. The Cloner gives three bodies for one price, permanently** (unless priced at about 3× other units; prices are not in the GDDs).

⚠️ **W5. Healer stacking and structure healing undefined; poison is all-or-nothing** (3 dps forever without a Healer, worthless with one in range).

⚠️ **W6. Walls are poor value next to towers.** 2,500 gold, same 150 hp as a 2,000-gold tower, no damage, and archers shoot over it.

⚠️ **W7. The computer will rarely or never upgrade or build its tower.** Its rule order buys a fighter as soon as it can afford one, before checking the 4,000-gold upgrade threshold, so gold never builds up. Its difficulty never rises within a match.

⚠️ **W8. Offence scales and nothing else does.** Upgrades add damage only; health never scales; most upgrade levels are out of reach in a plausible match. Options: health upgrades, a shorter ladder, a castle that fights back, target time-to-kill and match-length numbers.

⚠️ **W9. Phone-first gaps.** No GDD defines how the player buys or trains a unit; the long-press pick cannot single out one unit in a crowd; the caps allow about 4.7× the measured performance budget.

⚠️ **W10. Pillar 4 has no owning system.** No GDD defines how defeat is shown (squish, splash, pop), and player-facing names include "Suicide Bomber" and "Poison Cloud".

⚠️ **W11. Mind control's balance cannot be assessed** (no owner, no cooldown; see C1). It is permanent and can push a side past its caps.

⚠️ **W12. In practice the ability loop replaces the gold loop.** A meaningful buy comes every few minutes; ability prompts about once a second. The pillar order is reversed.

ℹ️ Info: no meta-progression beyond Play Again (fits scope); upgrading a Healer adds damage to a unit that does not attack; Booster and Multi Arrows always fire together if their cooldowns are separate; per-unit abilities let gold indirectly buy more ability uses; turning enemy Workers or un-cloned Cloners moves value across; the computer's fixed seed lets a player learn a winning script; infrastructure systems serve no pillar directly (expected); the side that is behind fights closer to its own spawn, the only implicit comeback lever.

**Pillar coverage** (Overview and rules used as the stand-in for Player Fantasy): Pillar 1 is served by HUD, input, lane and sides; Pillar 2 by gold, units, upgrades, walls and towers, and the computer; Pillar 3 by the ability framework, ability effects, support abilities and sides; Pillar 4 only incidentally (heart health bar, the bomber "pops"). Systems working against a pillar: ability framework and input (Pillar 1, G-B1), ability effects and Clone (Pillar 3, G-B2), gold and upgrades (Pillar 2 snowball, W1), naming (Pillar 4, W10).

---

### Cross-System Scenario Issues

Scenarios walked: 5
1. Turning an enemy Worker with mind control
2. A sent bomber turned mid-fuse
3. A castle falls
4. Cloning at the army limit
5. A poison cloud on a crowd with a Healer nearby

#### Blockers

🔴 **Turning an enemy Worker: Sides, Gold economy, Walls and towers, Health, Unit behaviour**
Step: mind control lands on a Worker in the `build` state. The turned Worker resets to walk to the mine; no GDD says what happens to the gold paid, the structure in progress or the per-side structure count (refund happens only on death). Broken state transition. Same root as consistency B7.

🔴 **A castle falls: Castle and win, Health, Projectiles, HUD**
Step: both castles reach 0 hp in the same simulation step (from different units at opposite ends). `castle-and-win.md` says "The win is decided by the first castle to fall"; `health-damage-death.md` says a castle at 0 "ends the match in the same step". Neither says who wins a same-step tie, so the outcome falls to update order. Undefined behaviour; low likelihood but a wrong end screen if it happens. Options: define a draw, or a fixed tie rule.

#### Warnings

⚠️ **Turning an enemy Worker: Sides, Walls and towers, Unit behaviour, Input**
A turned Worker is now the player's, so its menu opens, and a build starts "at the Worker's current position", which is in enemy territory near the enemy mine and base. Walls stop enemy walkers, Workers included. One turned Worker plus 2,500 gold can wall in the enemy's spawn and mine, cutting both its army and its income. A rules-allowed exploit. Options: build only in your own half, or only near your own base; walls do not stop Workers.

⚠️ **Poison cloud on a crowd with a Healer: Ability effects, Status effects, Support abilities, Health**
Any Healer aura that touches a poisoned ally clears the poison at once, so Poison Cloud does nothing against a side with one Healer in range, and kills slowly (100 hp in about 33 s) against a side without. With aura stacking undefined (B6), healing may also outpace all other damage near a Healer group.

#### Info

ℹ️ **A sent bomber turned mid-fuse: Support abilities, Sides, Input, Health**
The fuse started because an enemy came into range; after the turn, the bomber's "enemies" are its former allies. Reading "hurts every enemy within its range" at pop time, it explodes on its old side. Probably intended, but not stated. The credit question is already an open point.

ℹ️ **Turning an enemy Worker: Gold economy, Unit behaviour**
A Worker turned with a partly full bag walks to its new side's mine at the other end of the lane. Whether it digs a full 5 more times or tops the bag up to 5 digs is not stated.

ℹ️ **Cloning at the army limit: Support abilities, Units and spawning, Ability framework**
Edge Cases cover a clone at the full limit (refused, like a buy). Not covered: a Cloner with room for only one of its two clones, and whether a refused clone uses up its once-per-original use (the framework starts a cooldown only on a successful use, which suggests not).

---

### Art bible cross-check (added by the main session)

⚠️ **`hud-and-screens.md` team marks disagree with the art bible.** HUD: side 0 "solid aqua ring", side 1 "notched cream ring", turned unit "magenta spiral", health bar "a red heart". Art bible Section 4 (approved 2026-12-04): Player Blue `#2F6BD8` vs Enemy Persimmon `#F57A3D`, banner shape backup (rectangular flag vs triangular pennant), a violet hypno-swirl ring with spiral eyes for mind control, and warning pink-red rather than red. One of the two needs to change.

---

### GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| sides-and-mind-control.md | Mind control has no owner or cooldown (C1); turned Worker mid-build undefined (B7); "exactly amount" criterion (F1) | Consistency | Blocking |
| ability-framework.md | No mind-control owner or cooldown (C1); per-unit ability model overloads the player (G-B1); same-result criterion vs targeted picks (F2) | Consistency / Design Theory | Blocking |
| input-and-ability-menu.md | Per-unit long-press menu at about 53 to 260 uses a minute (G-B1); no buy UI (W9) | Design Theory | Blocking |
| ability-effects.md | Abilities always right to fire when ready (G-B2) | Design Theory | Blocking |
| support-abilities.md | Clone always right when ready (G-B2); healer stacking (B6); bomber value (W3); clone placement (B3) | Design Theory / Consistency | Blocking |
| walls-and-towers.md | Tower fire rate unbounded (G-B3); turn mid-build (B7); build placement (B2); wall-in exploit (scenario) | Design Theory / Consistency | Blocking |
| targeting-and-attack.md | Tower delay formula (G-B3) | Design Theory | Blocking |
| castle-and-win.md | Same-step double castle death undefined (scenario) | Scenario | Blocking |
| health-damage-death.md | Same-step castle tie; refund ownership (D2); clone expiry reference (C2) | Consistency | Warning |
| projectiles.md | Hit formula breaks keep-side rule (B1) | Consistency | Warning |
| computer-opponent.md | Never upgrades or builds (W7); targeted picking undefined (F2) | Design Theory | Warning |
| gold-economy.md | Worker upgrade dominant, snowball (W1); refund ownership (D2) | Design Theory | Warning |
| upgrades-and-buffs.md | Impossible worked example (C4); bomber upgrade (C5); cost curve ownership (D1) | Consistency | Warning |
| units-and-spawning.md | Clone placement (B3); caps vs performance budget (E4, W9) | Consistency | Warning |
| unit-behaviour-movement.md | Build spot contradiction (B2); Healer has no dead state (B8) | Consistency | Warning |
| lane.md | Area-effect wording (B4); tapping (B5) | Consistency | Warning |
| status-effects.md | Poison all-or-nothing against Healers (W5) | Design Theory | Warning |
| hud-and-screens.md | Team marks disagree with the art bible | Consistency | Warning |
| balance-data.md | Upgrade curve has two owners (D1) | Consistency | Warning |
| All 19 GDDs | Dependencies lists mix directions and miss back-references (A1 to A3) | Consistency | Warning |

---

### Verdict: FAIL

Five blocking issues (two consistency, three design) and two blocking scenarios must be resolved before architecture begins. Parts of the review were bounded by missing data (see Coverage limits); that does not lower the verdict.

### If FAIL — required actions before re-running:

1. Assign mind control to a unit and give it a cooldown (`sides-and-mind-control.md`, `ability-framework.md`, and `units-and-spawning.md` if a new type is added).
2. Define what happens to a build when its Worker is turned (`walls-and-towers.md`, `sides-and-mind-control.md`, and the refund owner).
3. Decide the ability control model: per unit, per type, or partly automatic (`ability-framework.md`, `input-and-ability-menu.md`, `computer-opponent.md`).
4. Give each manual ability a real timing trade-off, or make it automatic (`ability-effects.md`, `support-abilities.md`).
5. Bound the tower's fire rate, or record point defence as intended (`walls-and-towers.md`, `targeting-and-attack.md`).
6. Define the same-step double castle death (`castle-and-win.md`).

Then re-run `/review-all-gdds`. Adding unit stats to `units-and-spawning.md` (or the data file) would let the next run compute time-to-kill, income and match length instead of bounding them.
