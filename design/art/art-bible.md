# Art Bible: Fruit Faction

> **Status**: Draft
> **Owned By**: art-director
> **Last Updated**: 2026-12-04
> **Art Director Sign-Off (AD-ART-BIBLE)**: SKIPPED 2026-12-04 — lean mode

`/art-bible` writes these nine sections in this order and replaces each
section's `[To be designed]` line as that section is approved. A section still
holding its placeholder is incomplete; a later run fills only those.

## 1. Visual Identity Statement

**The rule: "If you can't read it at thumb size in a crowd, it doesn't ship."**

When any visual decision is ambiguous, ask whether a player on a 6-inch phone
can identify the thing (team, unit type, health, tappable target) in under half
a second inside a 60-unit melee. If yes, the choice is probably fine. If no,
simplify it, enlarge it, or cut it. The 24 px and half-second figures below are
working estimates, to be confirmed on a device.

### Principle 1: Silhouette and team colour first, detail never

**Serves Pillar 1, Phone first.**

Each of the seven units has a silhouette that stays distinct at about 24 px
tall. The silhouette comes from one exaggerated trait per unit: the Archer's
bow, the Healer's tall cross or halo, the Suicide Bomber's round bomb, the Twin
Blader's two blades, the Cloner's doubled shape, the Spell Caster's pointed hat
or staff, and the Worker's tool. Team identity is carried by large flat colour
blocks on the body or banner, not by small trim. The two army colours are
separated by both hue and value, so colourblind players can still tell them
apart. Surface detail is limited to what survives downscaling: flat or lightly
stepped shading, no fine texture, one material per unit. This also fits the
3,000–6,000 triangle budget, because the silhouette is built from big chunky
shapes, not fine geometry.

**Design test:** when a detail is ambiguous, keep the one that changes the
silhouette or the team colour block. Cut the one that only adds texture.

### Principle 2: Gold and ability state get the loudest colours on screen

**Serves Pillar 2, Gold is the pressure, and Pillar 3, Abilities are choices.**

Gold and ability readiness are the two things the player decides on, so they
get a reserved visual language that no environment or unit art may use. Gold is
a warm, saturated yellow with a distinct coin or number treatment. Whether a
unit, upgrade, wall or tower button is affordable shows through value and
saturation, not small text. Abilities use a separate "ready" signal, a bright
pulse or glow kept distinct from gold yellow, and a clear cooldown fill.
Abilities never cost gold, so the two never share a colour or icon shape. The
lane, sky and terrain stay muted and low in contrast so these signals always
stand out. A player glancing down mid-fight sees "I can afford this" and "this
ability is ready" before anything else.

**Design test:** when two elements compete for emphasis, the one tied to a
player decision (spend gold, fire an ability) wins. The other gets muted.

### Principle 3: Defeat is a squish, a splash or a pop

**Serves Pillar 4, Friendly fruit cartoon.**

Everything is built from soft, rounded, bouncy shapes with big simple faces: no
sharp wounds, no blood-red palette, no dark or grim tones. A defeated unit
squishes flat, bursts into a juice splash in its own fruit colour, or pops into
a few particles, then fades. Bright, sunny, high-key lighting keeps the mood
cheerful even in a big battle. Effects are cheap on purpose: a few billboard
sprites or a short flat-colour particle burst instead of heavy simulation,
which suits the Compatibility renderer and the web target. The splash colour
also carries team information, so each defeat reads as "mine" or "theirs".

**Design test:** when a hit or defeat effect is ambiguous, choose the version
that looks like a splash or pop of fruit juice. Reject anything that could read
as an injury.

## 2. Mood & Atmosphere

### The lighting plan, and why it is cheap

Every state uses the same setup: one DirectionalLight, a sky gradient, and the
ambient colour from a WorldEnvironment. Nothing casts real-time shadows on
units; each unit gets a flat dark blob-shadow quad instead. One state looks
different from another through four cheap changes only:

- a tween of the light's colour and energy (one value on one light);
- a swap of the sky gradient colours;
- a full-screen UI overlay (tint or vignette) on a CanvasLayer;
- which UI and VFX elements are lit up.

No lights are added and nothing is re-baked. The lane stays muted and low in
contrast in every state, so gold yellow and the ability colour always win the
eye (Principle 2). All states stay high-key. Even defeat is bright pastel,
never dark (Principle 3).

Over a match the light moves through one simple day: morning while mining,
midday for the main battle, golden afternoon for the siege. Each phase gets its
own look for the cost of one light tween, and the player feels the phase
without reading anything. The technical-artist should confirm the overlays and
the light tween stay cheap in the Compatibility renderer on the web export.

### 2.1 Start screen

- **Emotional target:** inviting and playful: "these little guys are ready to
  go, tap to join them".
- **Lighting:** mid-morning sun from the upper left, warm (about 5,500 K,
  slightly golden), medium contrast. Soft blue sky.
- **Descriptors:** welcoming, toy-box, breezy, bouncy, uncluttered.
- **Energy:** medium-low. Idle loops only.
- **Mood carrier:** a small group of both armies posed in front of their
  castles, bouncing in idle. The Play button is the only fully saturated UI
  element.

### 2.2 Opening and build-up (mining, lane mostly empty)

- **Emotional target:** calm, focused planning, a quiet "what do I buy
  first?". The pressure comes from gold, not from danger (Pillar 2).
- **Lighting:** early morning, soft and low in contrast. Slightly cool sky and
  warm sunlight; long soft light, no cast shadows.
- **Descriptors:** fresh, quiet, open, dewy, expectant.
- **Energy:** low to medium.
- **Mood carrier:** the gold mine glint and the Workers' coin pops are the
  brightest things in the world. The empty lane reads as space waiting to be
  filled.

### 2.3 Main lane battle

- **Emotional target:** a lively food fight. Busy but readable: the player
  feels "I'm steering this chaos", never "I'm lost in it".
- **Lighting:** midday sun from high overhead, neutral-warm, medium contrast.
  An overhead sun keeps a 60-unit pile-up from fogging into shadow mush.
- **Descriptors:** festive, crowded-but-clear, sunny, splashy, rhythmic.
- **Energy:** high and sustained.
- **Mood carrier:** team-coloured juice splashes and pops along the front
  line. Splash density is how the player reads "the fight is hot here".

### 2.4 Ability moment (aiming, then impact)

- **Emotional target:** empowerment and focus: "my move, spotlight on me".
- **Lighting:** while aiming, the world gets a 15–20% cool, desaturated
  full-screen overlay; the violet reticle and friendly units stay at full
  value. At impact the overlay snaps off and a short white flash plays. The
  whole moment lasts under a second, so it never hides the battle for long.
- **Descriptors:** focused, charged, punchy, decisive.
- **Energy:** a spike: a short hold, then release.
- **Mood carrier:** the violet targeting reticle on the dimmed lane, then the
  impact effect.

### 2.5 Castle siege and low castle health

- **Emotional target:** urgent and exciting, never grim: "the cake is about to
  topple", not "my home is burning".
- **Lighting:** golden afternoon, the warmest and highest-contrast light of the
  match. It starts when either castle drops below a health threshold; the
  threshold is a tuning value owned by the design docs.
- **Descriptors:** tense, wobbly, golden, climactic, loud.
- **Energy:** very high.
- **Mood carrier:**
  - The threatened castle wobbles, and juice drips from its cracks.
  - Its health bar pulses in warning pink-red.
  - If the player's castle is in danger, a soft pink-red pulse also appears
    around the screen edges.
  - If the enemy castle is in danger, the edges stay clear and only the enemy
    castle wobbles. That reads as opportunity, not threat.

### 2.6 Victory (end screen, win)

- **Emotional target:** joy and pride, a big cheer.
- **Lighting:** brighter and more saturated than any other state: light energy
  up, clear bright blue sky, high contrast.
- **Descriptors:** jubilant, sparkly, bouncy, generous.
- **Energy:** peaks, then settles into a happy idle under the results panel.
- **Mood carrier:** the enemy castle bursts into a giant splash in the enemy's
  colour, then confetti falls in player blue and cream.

### 2.7 Defeat (end screen, lose)

- **Emotional target:** a gentle, comic "aww", disappointed but cute. It leaves
  the player wanting a rematch, not feeling punished.
- **Lighting:** a soft pastel dusk (peach and lavender sky), low contrast,
  slightly lower saturation. Still high-key: never dark, never near-black or
  red.
- **Descriptors:** deflated, soft, sheepish, cosy.
- **Energy:** low, with a quick path back to playing.
- **Mood carrier:**
  - The player's castle squishes flat with a "pfft".
  - The surviving fruit have swirly dizzy eyes.
  - "Play again" is the brightest, most saturated element on screen.

### What keeps the states apart

The states differ along two axes: light (morning, midday, golden, bright,
dusk) and energy (low, high, spike, peak, low). No two neighbouring states
share both.

## 3. Shape Language

### 3.1 Character silhouettes

**The base body.** Every unit is built on a round fruit body (a circle or soft
ellipse) with a big simple face. Roundness makes the cast friendly (Pillar 4):
round shapes read as soft and harmless. Because every body is round, **the body
never identifies the unit type.** The type comes from one oversized prop or
feature, the "trait".

**Trait rules:**

- The trait sticks out past the body outline.
- It takes up at least 25–35% of the silhouette height.
- It is built from a different basic shape for each unit.

People sort shapes by basic form before they notice detail, so seven different
basic shapes on seven identical bodies is the fastest read at about 24 px
(Principle 1, Pillar 1). Big chunky traits also suit the 3,000–6,000 triangle
budget.

| Unit | Trait (one) | Basic shape and placement | Note |
|---|---|---|---|
| Worker | Pickaxe on the shoulder | A **diagonal** line poking up and back | Smallest body in the cast, so it also reads by size |
| Archer | Big bow | A **crescent** arc on one side | The bow is nearly as tall as the body |
| Twin Blader | Two toy wooden blades with rounded tips | A **symmetrical V or X** on both sides | Rounded tips keep it a toy, not a weapon (Pillar 4) |
| Healer | Tall staff topped with a plus sign | A **plus** above the head | Never a red cross on white (see Section 4) |
| Suicide Bomber | Cartoon round bomb carried overhead, with a sparking fuse | A **circle** above the head, plus a spark point | Reads as a comic firecracker |
| Cloner | A smaller translucent copy of itself, offset behind | **Two overlapping circles** side by side | Built in the same mesh and material |
| Spell Caster | Tall pointed hat | A **triangle** on top | The only pointed shape in the cast; allowed because it points up, away from everyone |

Three traits sit above the head (Healer, Bomber, Spell Caster); they stay apart
because their shapes differ: plus, circle, triangle. The side and diagonal
traits (Worker, Archer, Twin Blader, Cloner) differ in direction.

**Team identity** sits on one large block on the body or helmet and on a
banner, never on the trait, so the trait reads the same in both team colours.

**Structures:**

- **Wall:** a long, low **horizontal** band with rounded crenellations and one
  big arched door. The only wide, low shape in the game, so it reads as a
  barrier at a glance.
- **Archer tower:** a tall, narrow **vertical** cylinder with a rounded cap and
  a small team-colour pennant. Up to 40 can be on screen, so it is the simplest
  silhouette in the game and repeats like a fence post.
- **Castle:** the **largest and tallest mass**, stacked rounded tiers with a
  large team banner on top. Its trait is scale: nothing else comes close.

### 3.2 Environment geometry

**Horizontal shapes lead; vertical shapes mark the ends.**

- The lane is one long horizontal band, the main shape on screen.
- Castles and tower clusters are verticals at each end. They mark the two goals
  and frame the space.
- Terrain is soft and organic: rolling grass edges, rounded rocks.
- Buildings are soft boxes: rounded boxes and cylinders, no sharp corners, no
  spikes.

The environment uses **larger, flatter, simpler** shapes than the units. That
sets up a clear figure-ground split: small, busy, round units read on top of a
broad, calm ground. The horizontal lead also says at a glance that this is a
tug-of-war along a line.

### 3.3 UI shape grammar

**Its own HUD language that rhymes with the world.**

- Like the world: rounded corners, thick soft outlines, no sharp corners.
- Unlike the world: flat (no 3D bevels, no textures), so the HUD never blends
  into the 3D scene.

The HUD shape code is also a colourblind backup (see Section 4):

| Element | Shape |
|---|---|
| Ability button | **Circle**; the radial cooldown fill fits it naturally |
| Spending gold (unit, upgrade, wall, tower) | **Rounded rectangle** with a **coin** price tag |
| Gold | The **coin** shape only; nothing else may be a coin |
| Health bar | **Pill** |
| Warning | A **burst or starburst** badge |

All tap targets are at least 48 dp, a working estimate to confirm on a 6-inch
device (Pillar 1).

### 3.4 Hero versus supporting shapes

**Hero shapes, which draw the eye:** unit traits and team-colour blocks;
castles (the goal); the gold counter and gold buttons; ability buttons and
reticles; juice splashes.

**Supporting shapes, which recede:** the lane, terrain and sky; walls; towers.
Towers are many and static, so they are muted, with team colour only on the
pennant.

Supporting shapes recede through lower contrast, lower saturation, larger and
flatter forms, and no animation. Hero shapes come forward through saturation,
outline and motion. This applies Section 1's test that decision-linked elements
win (Principle 2), and Pillar 1: in a crowded lane the eye must land on units
and buttons, not scenery.

**What the shapes say emotionally:** round means friendly and squishable, so
defeat is a pop, not a wound. Exaggerated props mean toy-like and comic. A calm
horizontal ground means the chaos stays readable.

## 4. Color System

### 4.1 Primary palette

| # | Name | Hex | Role and meaning |
|---|---|---|---|
| 1 | Sunlit Sky | `#BFE0F2` (zenith) to `#EAF4F8` (horizon) | The open, cheerful world. High-key and low in saturation, so it never competes |
| 2 | Lane Sand | `#D9CBA6`, grass verge `#A9C48A` | The battlefield ground. Muted, warm-neutral, low contrast: the stage, not the show |
| 3 | Player Blue | `#2F6BD8` | "Mine". Saturated; the **darker** army value (about L* 47) |
| 4 | Enemy Persimmon | `#F57A3D` | "Theirs". Saturated; the **lighter** army value (about L* 65) |
| 5 | Gold Yellow | `#FFC814` | **Reserved: gold and affordability only.** The brightest saturated colour (about L* 83) |
| 6 | Ability Violet | `#B44DFF` | **Reserved: player abilities** (ready, aiming, active ability marks) |
| 7 | Cream | `#FFF6E5` | Neutral light: UI text, hit-flash tint, confetti, highlights |

Supporting UI colour: **Plum Ink** `#2A2340`, for outlines, text backing and
panels (see 4.5).

**Why these colours.** The world colours (1 and 2) are pale and low in
saturation; the signal colours (3–6) are saturated and spread around the wheel:
blue about 220°, persimmon about 20°, gold about 47°, violet about 275°. This
applies Principle 2 directly. The three signal colours that matter most are
separated by **value** as well as hue: blue darkest, persimmon middle, gold
brightest. That holds in greyscale and for most colourblind players. Violet
sits apart in hue and is always tied to circles and pulsing (see 4.6). The L*
values are hand estimates, to be checked with a colour picker.

### 4.2 Semantic colour usage

- **Gold Yellow = money you can spend.** The gold counter, coins, price tags
  of affordable buttons, the mine glint. **Never** on units, structures,
  terrain or abilities. Abilities never cost gold (Pillar 2), so they never
  borrow this colour.
- **Ability Violet = an ability decision.** The ready pulse of an ability
  button, the targeting reticle, the mind-control swirl. **Never** on
  environment art or base unit art. Ability VFX marks are allowed. Kept apart
  from gold so "I can afford" and "I can fire" never blur (Pillar 3).
- **Affordability = value and saturation.** An affordable button is full
  colour with a gold price tag. An unaffordable one is desaturated grey
  `#8C8898`, with its price in Cream at 60%. Read in one glance, no text.
- **Warning Pink-Red `#FF4F79` = something of yours is in danger.** Low castle
  health, the edge pulse, the warning starburst. A candy pink-red,
  deliberately **not blood red** (Principle 3); UI only.
- **Heal Mint `#5FE3A1` = recovery.** The healing aura, heal pops, the cure
  sparkle (mint with Cream).
- **Poison Chartreuse `#B8D62E` = a harmful area.** The poison cloud. Its
  bubbles look sickly but cartoony; no skulls.
- **Cream and white = impact and neutral.** Hit flash, ability-impact flash,
  text.
- **Team colour = ownership everywhere.** Unit body and banner blocks, tower
  pennants, the castle banner, health-bar fill and **juice splashes**. Splashes
  are tinted toward the team colour so each defeat reads as "mine" or "theirs"
  (Principle 3).
- **Fruit body colours** use a mid-saturation range kept away from the gold
  hue (no saturated lemon or banana yellow on bodies) and away from violet. A
  banana or lemon unit uses a pale, cream-leaning yellow such as `#F0DFA0`.

### 4.3 The two armies, and mind control

- **Player Blue `#2F6BD8` (dark) vs Enemy Persimmon `#F57A3D` (light).** They
  differ in hue (roughly opposite on the wheel) **and** in value (about 18 L*
  apart). Blue and orange is the pairing most robust to protanopia and
  deuteranopia. Red was avoided because it reads as blood.
- **Coverage:** team colour covers at least 30% of a unit's visible
  silhouette (helmet or body block plus banner), as one flat block.
- **Shape backup:** the player banner is a **rectangular flag**; the enemy
  banner is a **triangular pennant**. The two sides also always face and march
  in opposite directions.
- **Mind-controlled unit:**
  - Its team-colour blocks swap to the controller's colour, through a material
    parameter on the same single material.
  - A violet hypno-swirl ring floats above its head and shrinks as a timer.
  - Its eyes become spirals.
  - When the effect ends, the colour pops back with a small puff.

  The colour swap answers "who does it fight for now"; the swirl answers "only
  for now", and the shrinking ring shows how long is left. The same look
  applies when the computer opponent mind-controls the player's units.

### 4.4 Colour temperature by area

All of this is painted into textures and vertex colours; nothing is lit by
extra lights.

- **Lane centre:** neutral-warm and lowest in saturation. No-man's-land stays
  quiet.
- **Player base area:** slightly cool: blue-grey stone `#B8C3CF`, cool
  shadows, a low-saturation hint of the player's hue.
- **Enemy base area:** slightly warm: sandy terracotta `#D6B9A0`, a
  low-saturation hint of the enemy's hue.

The base tints are much paler and less saturated than the army colours, so
units always pop against their own base. The cool-to-warm gradient across the
lane also tells the player which half is theirs.

### 4.5 UI palette, and where it differs from the world

| UI role | Colour |
|---|---|
| Panels | Plum Ink `#2A2340` at 85% opacity |
| Text | Cream `#FFF6E5` |
| Outlines | Plum Ink, 3–4 px |
| Gold | `#FFC814` |
| Ability ready | `#B44DFF`, pulsing, with a Cream rim |
| Cooldown fill | `#6E6A7C` |
| Unaffordable / disabled | `#8C8898` |
| Warning | `#FF4F79` |

**Where it differs from the world.** The world is pale and soft; the UI is
dark-backed and fully saturated. Plum Ink appears nowhere in the world: dark
panels give the reserved colours the most contrast possible and keep the HUD
separate from the sunny scene. Plum is used instead of black because it is
softer and still friendly (Pillar 4).

### 4.6 Colourblind safety

| Pair at risk | Who it affects | Backup cue |
|---|---|---|
| Player Blue vs Enemy Persimmon | Tritan (mild shift) | Value gap of about 18 L*; banner shape (flag vs pennant); facing and march direction |
| Gold Yellow vs Enemy Persimmon | Protan, deutan | Gold appears only in the UI and on coins, never on units; always the coin shape; value gap |
| Ability Violet vs Player Blue | Protan, deutan (violet reads as blue) | Violet only on **circular** buttons and reticles; pulse animation plus Cream rim; the button pops to full size when ready; a ready chime (sound defined by audio direction) |
| Gold Yellow vs Ability Violet | Tritan | Shape code: coin and rounded rectangle vs circle; static vs pulse |
| Heal Mint vs Poison Chartreuse | Protan, deutan | Heal shows **plus icons rising**; poison shows **bubbles hanging and drifting down**, with wavy stink lines; different sounds |
| Warning Pink-Red vs Enemy Persimmon / health fill | Protan, deutan | Health is read by **bar length** first; a warning adds a pulse and a starburst badge; the castle wobbles |
| Affordable vs unaffordable | All | Saturation and value, which work in greyscale; the price tag changes from gold to faded Cream |
| Mind-controlled vs normal | All | Spiral eyes and the swirl ring shape, not colour alone |

**Healer emblem.** A red cross on white is a protected emblem under the Geneva
Conventions and is avoided here. The Healer's plus is Heal Mint with a Cream
outline, or a leaf or heart variant; never red on white.

**Validation.** Before sign-off, run protan, deutan and tritan simulators on
in-engine screenshots.

### Open points

- Which fruit is each unit, and do the two armies use different fruit? Team
  colour sits on gear and banners on the assumption that both armies share
  fruit types; a different answer changes the fruit-body colours in 4.2.
- Healer emblem variant: mint plus, leaf or heart.
- The "Suicide Bomber" name may matter for Discord and store content review.
  Visually it is a comic firecracker; the name is a creative-director and
  producer call.
- L* values, the 24 px silhouette size and the 48 dp tap target are estimates,
  to be confirmed with a colour picker and on a real device.

## 5. Character Design Direction

[To be designed] — the player character's visual archetype, how players tell
enemies, NPCs and allies apart at a glance, expression and pose style, and how
much detail survives at game camera distance (LOD philosophy).

## 6. Environment Design Language

[To be designed] — architectural style and its tie to the world's culture,
texture philosophy (painted, PBR or stylised, and why), prop density rules per
area type, and environmental storytelling guidelines.

## 7. UI/HUD Visual Direction

[To be designed] — diegetic versus screen-space HUD, typography (personality,
weight, size hierarchy, minimum readable size), iconography style, UI animation
feel, and any art-direction versus readability conflict and how it was decided.

## 8. Asset Standards

[To be designed] — file formats, naming convention, texture resolution tiers,
LOD levels, export settings, and the engine's hard limits (poly budgets per
asset category, texture memory, material slots). Where an art preference and a
technical limit disagree, record both and the trade-off chosen.

## 9. Reference Direction

[To be designed] — 3–5 references (games, films, art styles or artists). For
each: the specific element to take from it, and what to avoid so the result
does not read as a copy.
