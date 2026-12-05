# Input and ability menu

## Overview

The player acts on the battle through touch first and mouse second. A long press (or right double click) on one of your units opens its menu. A tap picks a target when the menu asks for one. Every input that works on a computer has a touch version, and nothing works only on hover.

## Detailed Rules

**Opening the menu**
- A right double click, or a press held for 0.45 seconds on touch, opens the menu for your unit nearest the press.
- The pick uses a 64-pixel radius, about a thumb's width on a 6-inch screen.
- Only your own, living, non-structure units open a menu. Enemies and structures do not.
- A press that moves more than 14 pixels is a drag, which pans the lane, and never opens a menu.

**Menu contents**
- A title with the unit's name, its level, and "(clone)" for a clone.
- One button per triggered ability, with its cooldown seconds shown while on cooldown. Passive abilities are listed as "(automatic)".
- For a Suicide Bomber, a "Send to an enemy" button.
- An upgrade button with its level and price. It disables at max level.
- A close button.

**Targeting**
- Mind control: the menu closes and targeting starts. Tap enemy units to pick up to `amount` (2) within range. A tap on a picked unit removes it. A bar at the top shows the count and offers Cast and Cancel.
- Send bomber: the menu closes and targeting starts. Tap one enemy unit. The bar offers Cast and Cancel. The bomber runs to the tapped unit's position.
- Tapping empty ground or a friendly unit during targeting shows "Tap an enemy unit".
- If the caster dies during targeting, targeting ends with no cast.

**Refusals**
- Any refused action shows a short message with the reason, from the battle's own wording.

## Formulas

- Pick radius: `64 px` (screen distance from the press to the unit's head).
- Long press time: `0.45 s`.
- Drag start: `14 px`.

## Edge Cases

- A press on two units at once: the nearest to the press wins.
- A press on an enemy unit with no targeting active: no menu opens.
- A press that becomes a drag after 0.45 seconds: pans, does not open the menu.
- Opening a menu while targeting: refused; the targeting continues.
- A menu for a unit that dies while it is open: the menu closes.
- Mind control with a picked unit that dies before Cast: the Cast uses the units still alive.
- Cast with nothing picked: refused.

## Dependencies

- Ability framework (`ability-framework.md`): the menu lists the abilities and calls the use path.
- Sides and mind control (`sides-and-mind-control.md`): targeting picks enemies.
- Walls and towers (`walls-and-towers.md`): build abilities appear in the menu.
- Upgrades and buffs (`upgrades-and-buffs.md`): the upgrade button.
- HUD and screens (`hud-and-screens.md`): the toast and the targeting bar.

## Acceptance Criteria

- A right double click on your unit opens its menu; on touch, a 0.45-second hold does the same.
- A drag never opens a menu.
- Mind control picks at most 2 enemy units within range, and the Cast applies them.
- Send bomber marches a bomber to the tapped enemy's position.
- Every menu action has a touch path; nothing needs a hover.
- Refused actions show their reason.

## Decisions taken as built

- The menu opens for your own units only.
- Send bomber targets one enemy unit, not ground.
- Poison and meteor shower centre on the caster's nearest enemy, with no ground targeting.

## Open points

- Ground targeting for area spells (not in this version; the build plan lists it as a difference).
- Whether the cast and cancel bar should be larger on phones (decide at the phone test).

## Source

Build plan section 4 (input and unit picking, ability menu) and section 2 (phone-first rule). Built in `src/game/main.gd` (`_unhandled_input`, `unit_at`, `request_ability`, `start_send`, `finish_targeting`) and `src/ui/arena_ui.gd` (`open_menu`).
