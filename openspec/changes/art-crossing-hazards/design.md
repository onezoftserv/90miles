# Design

## Context

See proposal.md, "Why".

- **Placement is crossing-gameplay's.**
  - `CrossingHazards` (z −30) draws the lane beats `shown_beats()` lists, each at `Crossing.beat_center`: its lane beside the vessel's lateral position, and its time to come measured up the sea from the deck's middle.
  - A rock is `rock_width_tiles` wide (2 today) and debris `debris_width_tiles` (1); the raft is `vessel_width_tiles` (4).
  - A child at z −19 draws each open leak at `Crossing.leak_position`.
  - Warnings are crossing-gameplay's too: a hazard shows at the sea's north edge `hazard_lead_s` (5 s) before it reaches the deck, and the HUD's line names a leak as it opens.
- **What art-mood-pass group 5 (#129) adds, which this change sits on:**
  - crests at z −38 and a wake at z −35;
  - flotsam drawn as loot through `CrossingHazards.piece_look`;
  - the pure rules in `CrossingArt`;
  - five sea pieces through `mood.py`.
- **Colours already taken on the sea:**
  - #ffffff is the fin's foam;
  - #cbdbfc and #9badb7 are the wake's and the flotsam ring's;
  - crests keep to the deep ramp and #4a85a8.
- **The contrast rule:** an actor's outline ring or mean colour reaches 3:1 on the grounds it is on (art-pass "Actors stand out from the ground"). On the deep, black reaches 3.34:1 and #222034 only 2.52:1.

## Goals / Non-Goals

**Goals:**
- Hazards whose silhouettes say "rock", "wreckage" and "leak" at a glance on deep water, each drawn exactly where and as wide as it hits.
- Frames from the plan clock, never by chance, so every peer agrees and the tests can read them.
- Art through the existing recipe, with its colour and outline checks.

**Non-Goals:**
- Changing any hazard's width, lane, time, damage, drain or warning lead.
- New hazard kinds.
- A sound for impacts.
- Flotsam's look (art-mood-pass D8).
- Island rocks.

## Decisions

### D1. Each hazard is as wide as its lane (owner QH1, recommended answer)
- **The rule.**
  - A rock's outlined body is `rock_width_tiles` × 16 px wide (32 px), and debris's `debris_width_tiles` × 16 px (16 px).
  - Each is centred on `beat_center`.
  - Its collar may reach 2 px a side past the body (`ArtTuning.hazard_collar_px`).
  - "At raft width" is read as "at the raft's own pixel scale": what the riders see is exactly what hits.
- **A test pins it.** It reads the tuning's widths and the art's opaque bounds, so a tuning change that widens a rock fails until the art is redrawn.
- **Rejected:**
  - (b) Drawing a rock 4 tiles wide, like the raft, over a 2-tile hit lane. Riders would steer away from water that is safe.
  - (c) Widening the rock's hit lane to 4 tiles in data. That is a balance change to crossing-gameplay, not drawing.

### D2. A rock head with a surf collar
- **`sea/rock.png`,** one 32×16 frame:
  - a low, wide wet rock head lit from the upper left, in #595652, #847e87 and #9badb7 highlights, with a #45283c crack, outlined in black;
  - its bottom row is the waterline, straight and cut, so it sits in the water instead of on it.
- **`sea/rock_surf.png`,** 3 frames of 36×6:
  - a broken ring of foam in #cbdbfc and #9badb7;
  - drawn over the rock's bottom rows, centred on its waterline, so the surf wraps its base;
  - the dashes swell outward over the three frames.
- **Frames** come from the plan clock and the beat's index, at `ArtTuning.hazard_fps`.

### D3. Debris as a jagged cluster
- **`sea/debris.png`,** one 16×10 frame:
  - a splintered board (#8f563b, lit #c08a5a) crossed by a buckled strip of tin (#847e87, #9badb7) with one bent nail, outlined in black;
  - a jagged top edge, unlike the flotsam plank's clean board, so wreckage that cuts never reads as a plank to grab.
- **`sea/debris_surf.png`,** 2 frames of 18×4, the same foam colours.

### D4. A leak's jet
- **`fx/leak_spurt.png`,** 3 frames of 9×12:
  - a black and #222034 crack at the bottom;
  - a jet of #cbdbfc with a #639bff core that rises 1 px a frame and falls back;
  - drawn bottom-centre on `leak_position` by today's z −19 child, so it sits over the planks and under the riders.
- The frame steps on the plan clock, offset by the leak's index, so two leaks never pulse together.

### D5. Data, the recipe and the rules
- **Textures.** `crossing.tscn` names the five textures on `Hazards`: `rock_texture`, `rock_surf_texture`, `debris_texture`, `debris_surf_texture` and `spurt_texture`. `check.py` requires each tracked PNG to be named by a scene or resource.
- **Numbers.** `ArtTuning` gains `hazard_fps` and `hazard_collar_px`.
- **Pure rules in `CrossingArt`:**
  - `hazard_frame(index, frames, elapsed_s)`;
  - `hazard_look(crossing, beat)`: the texture, its top left, its collar's frame and top left;
  - `spurt_look(crossing, leak_index)`.

  `CrossingHazards._draw` and `_draw_spurts` only consume them, as `piece_look` does.
- **The recipe.** `mood_fx.json` gains the five pieces:
  - the bodies with `"outline": "#000000"`;
  - the surfs and the jet with their colour sets, never #ffffff.

### Reference games
- **Shattered Pixel Dungeon:**
  - *Borrowed:* `effects/Ripple.java` grows and fades a ring where a character steps in water, and `effects/Splash.java` bursts a few pixels of one colour. They are the model for the surf collar's swelling frames and the jet's rise and fall.
  - *Borrowed:* `levels/traps/Trap.java` gives each trap kind its own colour and shape (`color`, `shape`) so it reads at a glance. Each hazard here has its own silhouette: a wide mound, a jagged cluster, an upright jet.
  - *Rejected:* SPD's particle emitters (`GameScene.emitter()`), which roll each particle at random. Frames come from the plan clock so every peer draws the same.
- **Brogue CE:**
  - *Borrowed:* `TM_VISUALLY_DISTINCT` (`Rogue.h`, used in `Globals.c`'s tile catalogue) marks terrain that must stand out from its background. Here that is a fixed 3:1 rule on the deep ground, checked by the tests.
  - *Rejected:* Brogue's run-time colour adjustment of such tiles. Our palette is fixed and the art is checked offline.
- **DCSS:**
  - *Borrowed:* `_pack_shoal_waves` (`tilecell.cc`) lays a wave overlay on water cells beside land or a wall. That is the foam collar where the sea meets a rock.
  - *Rejected:* `tile_apply_animations` (`tileview.cc`) picking a random water flavour each turn, for the same reason as SPD's emitters.
- **Don't Starve Together** (wiki pages "Sea Stack", "Leak", which redirects to "Floating Platform", and "Waves"; `docs/REFERENCE_DST.md` "Sea stacks", "Boat health and leaks"):
  - *Borrowed:* the roles. A sea stack is a fixed rock a boat collides with, and a leak is a damage state of the boat.
  - None of the three pages describes how these look. So nothing visual is borrowed, and the art is our own.
  - *Rejected:* the yellow paint some stacks carry near Moon Quay, a landmark marker that has no use here.

## Owner decisions

- **QH1. How wide is a rock drawn?** The review asked for rocks and debris "at raft width with a foam collar".
  - (a) *Recommended:* each at its own lane's width (rock 2 tiles, debris 1) at the raft's pixel scale, so what is seen is what hits (D1).
  - (b) A rock drawn 4 tiles wide like the raft over its 2-tile hit lane.
  - (c) The rock's hit lane widened to 4 tiles in data, a balance change.

  The spec is written for (a). (b) or (c) changes the spec's width rule, and (c) changes crossing-gameplay's tuning.

  **QH1: (a), owner 2026-11-27.** Each hazard is drawn exactly as wide as it hits: a rock 2 tiles, debris 1, at the raft's pixel scale. Drawing only, with no change to crossing-gameplay's tuning.

## Risks / Trade-offs

- **[The width depends on the tuning]** If crossing-gameplay retunes a width, the art no longer matches. → D1's test fails on any mismatch, so the art is redrawn with the retune.
- **[Collar over the rock's base]** The surf hides the rock's bottom rows. → The body's outline ring is measured above the collar, and the 3:1 test reads both.
- **[Debris against flotsam]** Debris could still be mistaken for a plank. → It has a jagged edge and a tin strip, and the plank has a clean board. The 1-player test checks the two use different art.
- **[Busy water]** Crests, wake, flotsam and hazards share the sea. → The hazards are the only dark, outlined masses on it, and crests stay in the deep ramp.

## Migration Plan

Art only. Rebuild with `python -I tools/art/mood.py`, then import twice. Roll back by reverting the commit: no save, network message or tuning depends on these pixels.

## Build notes (2026-11-28)

Built on `claude/art-crossing-hazards`, stacked on #129 (art-mood-pass group 5) as the coordinator asked on 2026-11-27, with QH1 (a). Main (a617b7a, with #129 and #133) was merged in before the final checks, and the PR targets main.

- **The art** (hand sources drawn in `tools/art/fixes/mood/`, copied by `mood.py`):
  - `sea/rock.png`: a 32×16 head in two humps, lit from the upper left, with a crack; its bottom row is a straight black waterline. Its opaque bounds are the full 32 px.
  - `sea/debris.png`: a 16×10 board with a splintered top, a tin strip across it and a nail. Its opaque bounds are the full 16 px.
  - `sea/rock_surf.png` (3 × 36×6) and `sea/debris_surf.png` (2 × 18×4): broken foam lines centred on the waterline, swelling outward frame by frame. Mostly #cbdbfc, so each frame's mean stays light.
  - `fx/leak_spurt.png` (3 × 9×12): a black and #222034 crack and a #cbdbfc jet with a #639bff core. Its rounded cap rises 1 px a frame and throws drops; a first pointed draft read as an arrow.
- **Contrast, measured** (the better of the outline ring and the mean colour):
  - the bodies reach 3.35:1 on the deep and 6.71:1 on the shallows;
  - the collars reach 4.22–4.50:1 on the deep, but only 2.11–2.25:1 on the shallows.

  The spec asks for the deep, the crossing's only ground, so the collar test reads the deep and tasks.md 1.1's wording was corrected to match.
- **Frames:**
  - `hazard_fps` = 5, so the rock's collar loops in 0.6 s, the debris's in 0.4 s and the jet in 0.6 s;
  - a collar is offset by its beat's index in the plan;
  - a jet is offset by the leak's place in the crossing's list (the host's order, which every peer reads). Offsetting by the leak's id was rejected: with 3 frames, ids 1 and 4 pulse together once two leaks have been plugged.
  - `spurt_look(crossing, leak_index)` keeps D5's signature.
- **The rules:**
  - `hazard_look_at` and `spurt_look_at` take a plan time (and a lateral position), so the two-peer test can read the host's look at the client's time, as `crests_at` does.
  - `hazard_look_at` repeats `Crossing.beat_center`'s rule rather than shifting its result, so the same inputs give the same floats on every peer. The 1-player test pins it to within 0.5 px of `beat_center`.
  - The textures are found through the crossing's `Hazards` node.
- **The drawing:**
  - `CrossingHazards` loses the placeholder colours, the 75% white boxes and `_clock_s`.
  - The spurt's sine bob gives way to the plan clock.
  - `shown_beats`, `shown_leaks`, z −30, z −19 and the flotsam drawing are unchanged.
- **Drawing only:** a new 1-player test runs one crossing with its `Hazards` node and one without, each a debris hit, a rock hit and a rock that misses. Integrity, leaks, the rider's state, the elapsed time and every beat's kind, lane and time come out equal. The crossing's own physics step is frozen in both runs, so only the test's 0.1 s steps advance it.
- **Captures:** the three windowed launches of `capture_crossing` took focus: `window_is_focused()` was true 3.2 s in, and about 1 s later the window was minimized. From then on the game ran on but nothing more was drawn, so every later shot repeats one frame. Per the owner's 2026-11-23 rule, windowed captures stopped and the coordinator was asked how to take them. On 2026-12-07 the coordinator said the question is with the owner and no windowed launch, off-screen or not, may run until they decide. Task 4.1 stays open.
  - The PR's images are composites on a real crossing frame (`crossing_aboard_0` from the run before the build): before, the removed placeholder geometry redrawn; after, the new art placed as `hazard_look` and `spurt_look` place it.
  - In the composite the jet draws over the HUD's prompt bar, which covers it in play.
  - `capture_crossing` gains its `crossing_hazards` shot for when captures resume.
- **Co-op:** `art_pass_run`'s host crossing also brings a rock down lane 7 at 25 s and debris down lane −7 at 27 s, both clear of the raft, and opens a leak at 32 s. The client waits for each and checks it is drawn from its art: rock and debris with their collars, the leak as a jet.
  - With main merged in, `art_pass_run` no longer reached the crossing. Main had changed two things under it, neither part of this change, and the harness was mended so 5.2 could run:
    - island-pressure's staged raft is worked only while E is held (D2) and costs energy a second (D3). `_work_site` now holds E through a staged build. The raft's 120 s of work costs more than a full meter, and A works it from the shallows, where a body with no energy floats off on the current (a run went 250 tiles out to sea at 83% built). So the host fills A's hunger and energy before the raft and again whenever A's energy falls under 20, as it already fills A's inventory. The raft's limits grew to 240 s solo and 360 s on a client, and the host notes each tenth of the work with A's hold, meters and reach.
    - island-pressure's launch in view (D4): by day the patrol boat sees every launch, so holding E at the raft no longer launched. As the crossing's GUT tests do, the harness takes the patrol boats off the island (`LaunchSight.boats_of`) before the solo and the host launch.
    - run-menu's Controles button moved Créditos to the title's sixth place (`CREDITS_INDEX` 5).
  - Host plus clients A and B then ran clean: host 35 of 35, A 74 of 74, B 27 of 27 checks, every process exiting 0. A drew the host's rock, debris and leak from their art. The solo route (`--mode=solo`) builds the raft whole with the same fixes. It still fails 4 checks that come from main, not from this change, and it is left for its own fix: on the crescent at night the player stops moving at (741, 903), the crab never raises its claws, Esc no longer pauses (run-menu), and by the launch the prompt is gone.
