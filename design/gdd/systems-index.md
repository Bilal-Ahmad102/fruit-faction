# Systems Index: Fruit Faction

> **Status**: Draft
> **Created**: 2026-12-03
> **Last Updated**: 2026-12-06
> **Source Concept**: design/gdd/game-concept.md

---

## Overview

Fruit Faction is one straight lane with two armies that fight on their own, so most of its systems are about the fight itself: where things stand, who can hit whom, and how damage and death resolve. The player's choices sit on top of that: spending gold (Pillar 2) and firing abilities at the right moment (Pillar 3). Everything is tappable on a 6-inch phone screen (Pillar 1). Nineteen systems cover it. They come from the 25 parts of the build plan, grouped by what depends on what, and each system gets its own design doc in `design/gdd/`.

Presentation work (animation, effects, camera, and the test arena with its debug tools) is covered inside the systems above rather than as its own doc. It is written up when the milestone that needs it is built.

**Where the docs stand.** All 19 system docs are drafted, so every row below reads "In Design". None is approved. Only Lane has been reviewed so far (`design/gdd/reviews/lane-review-log.md`, verdict NEEDS REVISION, with two blocking items).

**Why the priorities fall this way.** A system is never later than anything that depends on it. Castle and win condition needs Walls and towers, and Input needs the Ability framework, so both sit in MVP. MVP is therefore a full lane match with no abilities beyond the framework. Vertical Slice adds the computer opponent, upgrades and the ability effects, because Pillar 3 says abilities are choices and the slice has to show one. Support abilities come last.

### Decisions carried in

- Gold is 5 gold per trip, with +1 per dig per upgrade level (system 6).
- The Suicide Bomber costs 1,500, and it can be sent to a tapped spot (systems 14 and 18).
- Up to 20 of each unit type, 140 per side (system 5).
- The computer opponent and win condition are in scope (systems 16 and 17).

### Open points

The open points in `design/gdd/game-concept.md` are answered inside each system's doc as it is written.

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Balance data | Core | MVP | In Design | design/gdd/balance-data.md | — |
| 2 | Lane | Core | MVP | In Design | design/gdd/lane.md | 1 |
| 3 | Sides and mind control | Core | MVP | Needs Revision | design/gdd/sides-and-mind-control.md | 2 |
| 4 | Health, damage and death | Gameplay | MVP | In Design | design/gdd/health-damage-death.md | 2, 3 |
| 5 | Units and spawning | Gameplay | MVP | In Design | design/gdd/units-and-spawning.md | 1, 4 |
| 6 | Gold economy | Economy | MVP | In Design | design/gdd/gold-economy.md | 1, 5 |
| 7 | Unit behaviour and movement | Gameplay | MVP | In Design | design/gdd/unit-behaviour-movement.md | 2, 4, 5 |
| 8 | Targeting and attack | Gameplay | MVP | Needs Revision | design/gdd/targeting-and-attack.md | 2, 3, 7 |
| 9 | Projectiles | Gameplay | MVP | In Design | design/gdd/projectiles.md | 4, 8 |
| 10 | Upgrades and buffs | Progression | Vertical Slice | In Design | design/gdd/upgrades-and-buffs.md | 5, 6 |
| 11 | Ability framework | Gameplay | MVP | Designed | design/gdd/ability-framework.md | 5, 8 |
| 12 | Status effects | Gameplay | Vertical Slice | In Design | design/gdd/status-effects.md | 4, 11 |
| 13 | Ability effects | Gameplay | Vertical Slice | Needs Revision | design/gdd/ability-effects.md | 9, 11, 12 |
| 14 | Support abilities | Gameplay | Alpha | Needs Revision | design/gdd/support-abilities.md | 4, 5, 11 |
| 15 | Walls and towers | Gameplay | MVP | Needs Revision | design/gdd/walls-and-towers.md | 7, 8, 9 |
| 16 | Castle and win condition | Gameplay | MVP | Needs Revision | design/gdd/castle-and-win.md | 4, 15 |
| 17 | Computer opponent | Gameplay | Vertical Slice | In Design | design/gdd/computer-opponent.md | 5, 6, 11, 16 |
| 18 | Input and ability menu | UI | MVP | Needs Revision | design/gdd/input-and-ability-menu.md | 11 |
| 19 | HUD and screens | UI | MVP | In Design | design/gdd/hud-and-screens.md | 4, 6, 16 |

What each system covers, from the build plan's parts: 1 balance data files; 2 the lane; 3 sides (teams) and mind control; 4 health, damage and death; 5 units and spawning, army limit and the training queue; 6 mining, the gold bag and deposit; 7 unit behaviour and movement; 8 targeting and attack; 9 projectiles; 10 upgrades, buffs and stat rules; 11 the ability framework, cooldowns and menu hooks; 12 poison and its cure; 13 booster, multi arrows, banana, poison cloud and meteor shower; 14 healing aura, cloning and the bomber explosion; 15 walls with doors and archer towers; 16 castles, win and lose; 17 the computer opponent; 18 unit picking, the ability menu, the send-bomber order and mind-control picking; 19 health bars, the gold counter and the start and end screens.

---

## Categories

| Category | Description | Systems |
|----------|-------------|---------|
| **Core** | Foundation systems everything depends on | 1, 2, 3 |
| **Gameplay** | The systems that make the game fun | 4, 5, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17 |
| **Progression** | How the player grows over time | 10 |
| **Economy** | Resource creation and consumption | 6 |
| **UI** | Player-facing information displays | 18, 19 |

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency |
|------|------------|------------------|----------------|
| **MVP** | Required for the core loop to function. Without these, you can't test "is this fun?" | First playable prototype | Design FIRST |
| **Vertical Slice** | Required for one complete, polished area. Demonstrates the full experience. | Vertical slice / demo | Design SECOND |
| **Alpha** | All features present in rough form. Complete mechanical scope, placeholder content OK. | Alpha milestone | Design THIRD |
| **Full Vision** | Polish, edge cases, nice-to-haves, and content-complete features. | Beta / Release | Design as needed |

Nothing is in Full Vision: the concept doc puts all 19 systems in scope.

---

## Dependency Map

### Foundation Layer (no dependencies)

1. Balance data (1): every number in the game comes from data files, so it comes first.

### Core Layer (depends on foundation)

1. Lane (2): depends on 1. Records where everything stands and answers every range question.
2. Sides and mind control (3): depends on 2. Which team each unit is on, and how that changes.
3. Health, damage and death (4): depends on 2, 3. **Bottleneck:** 7 systems depend on it.
4. Units and spawning (5): depends on 1, 4. **Bottleneck:** 6 systems depend on it.

### Feature Layer (depends on core)

1. Gold economy (6): depends on 1, 5.
2. Unit behaviour and movement (7): depends on 2, 4, 5.
3. Targeting and attack (8): depends on 2, 3, 7.
4. Projectiles (9): depends on 4, 8.
5. Upgrades and buffs (10): depends on 5, 6. Leaf: nothing depends on it.
6. Ability framework (11): depends on 5, 8. **Bottleneck:** 5 systems depend on it.
7. Status effects (12): depends on 4, 11.
8. Ability effects (13): depends on 9, 11, 12. Leaf.
9. Support abilities (14): depends on 4, 5, 11. Leaf.
10. Walls and towers (15): depends on 7, 8, 9.
11. Castle and win condition (16): depends on 4, 15.
12. Computer opponent (17): depends on 5, 6, 11, 16. Leaf.

### Presentation Layer (depends on features)

1. Input and ability menu (18): depends on 11. Leaf.
2. HUD and screens (19): depends on 4, 6, 16. Leaf.

### Polish Layer (depends on everything)

None. Presentation work is covered inside the systems above.

---

## Recommended Design Order

All 19 docs are drafted, so each step below is a review and revision session, not a first draft.

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | Balance data | MVP | Foundation | systems-designer | S |
| 2 | Lane | MVP | Core | game-designer | S |
| 3 | Sides and mind control | MVP | Core | game-designer | S |
| 4 | Health, damage and death | MVP | Core | systems-designer | S |
| 5 | Units and spawning | MVP | Core | game-designer | S |
| 6 | Gold economy | MVP | Feature | economy-designer | S |
| 7 | Unit behaviour and movement | MVP | Feature | game-designer | S |
| 8 | Targeting and attack | MVP | Feature | systems-designer | S |
| 9 | Projectiles | MVP | Feature | systems-designer | S |
| 10 | Ability framework | MVP | Feature | game-designer | S |
| 11 | Walls and towers | MVP | Feature | game-designer | S |
| 12 | Castle and win condition | MVP | Feature | game-designer | S |
| 13 | Input and ability menu | MVP | Presentation | ux-designer | S |
| 14 | HUD and screens | MVP | Presentation | ux-designer | S |
| 15 | Upgrades and buffs | Vertical Slice | Feature | economy-designer | S |
| 16 | Status effects | Vertical Slice | Feature | systems-designer | S |
| 17 | Ability effects | Vertical Slice | Feature | systems-designer | S |
| 18 | Computer opponent | Vertical Slice | Feature | game-designer | S |
| 19 | Support abilities | Alpha | Feature | systems-designer | S |

Effort: S = 1 session, M = 2 to 3 sessions, L = 4 or more. The Order column is the design order; the system numbers in the table above are the numbers the docs and the other tables refer to.

---

## Circular Dependencies

None found. Every system depends only on lower-numbered systems.

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|------------------|------------|
| Lane and Targeting and attack (2, 8) | Technical | Every range question runs through one function. About 60 units and 40 towers on a mid-range phone at 30 fps may make it too slow. | Prototype the range query at full load early. Lane review already asks for an expected cost at about 60 units. |
| Sides and mind control (3) | Design | Open questions: whether the player or the game picks the two targets, and whether walls and towers can be turned. | Settle in the system doc before the ability work starts. |
| Computer opponent (17) | Design | Depends on the economy, abilities and castle all being stable, so it is hard to tune early. | Build it last in the slice, with simple rules first. |
| Ability effects (13) | Technical | Visual effects such as meteor shower and poison cloud may be costly on the web export. | Check effect cost on a real phone early. |

---

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 19 |
| Design docs started | 19 |
| Design docs reviewed | 1 (Lane, NEEDS REVISION) |
| Design docs approved | 0 |
| MVP systems designed | 0/14 |
| Vertical Slice systems designed | 0/4 |

"Designed" here means approved. All 14 MVP docs and all 4 Vertical Slice docs are drafted.

---

## Next Steps

- [x] Review and approve this systems enumeration
- [ ] Revise Lane for its two blocking review items (`/design-system lane`)
- [ ] Run `/design-review` on each of the other 18 docs
- [ ] Run `/review-all-gdds` once the MVP docs are reviewed
- [ ] Run `/gate-check technical-setup` when the MVP systems are approved
- [ ] Validate the highest-risk systems with `/vertical-slice` before committing to Production
