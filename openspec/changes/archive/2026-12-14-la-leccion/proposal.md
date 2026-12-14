# Proposal: la-leccion

## Why

Caridad's third quest, *La lección*, is the last piece of her that is not built (docs/CHARACTERS.md: "find Polaris on three nights (she asks you to point; a mini-game). Reward: Navigation skill +2 and the charts"; "she will not give the charts to someone who cannot find Polaris"). She stands at the keeper's house with her lamp and her letter (la-farera), her chat already tells players that Polaris does not move while everything else turns, and the effect that lifts a skill (`ADD_SKILL_LEVEL`) exists in the data but nothing interprets it. What is missing is the lesson itself: the night sky to point at, the count of nights, her charts and the skill.

## What Changes

- **She asks at night.** After the first meeting, a talk with Caridad at night under a clear sky (the weather clear and the norte not yet greyed) ends with her asking the talker to point at Polaris, unless that talk's last line opens a choice (the letter's comes first). When the talk runs to its end, the sky panel opens on that player's screen. By day she tells a player who has not started to come back at night, once; under clouds she says there is no lesson tonight; too soon after their last find she says to let the sky turn.
- **The sky panel** (a mini-game): the real northern sky seen from the Straits (24° N): Polaris at the pole, the Big Dipper, Cassiopeia, the Little Dipper, Capella, Vega and Deneb at their true places, faint stars from the run seed, the sea under the horizon. It turns 15° an in-game hour around Polaris (so the Dipper can be under the sea and Cassiopeia must be used), is aimed a little differently each time so Polaris is never at the same spot on screen, and keeps turning slowly while open. The arrows move a highlight to the nearest star in that direction, interact points, pause closes. The first time with her, she traces the Dipper and Cassiopeia and the pointers' line; later with her, the shapes only; with her charts, nothing.
- **Three finds, two hours apart.** Each player has their own count. A pick of Polaris counts when their last find was at least two in-game hours (60 s) before; the third lifts their Navegación two levels and makes it one of their own skills for the rest of the run (it can climb to 5). A wrong pick holds them an in-game hour, and her answer names the mistake (a guardian of the pole, a bright star, any other). This replaces the design's "three nights" with three finds two hours apart on any nights, because a run lasts about four in-game days and the key is island 4 (design D1).
- **Her charts.** The first player whose find is made in front of her gets *Las cartas de Caridad* (`cartas_de_caridad`, her notes in the margin; at her feet if they do not fit). They chart like the charts (the Gulf Stream route, the map) and have the use "Mirar el cielo": at night under a clear sky it opens the sky panel for whoever holds them, anywhere, and a pick there counts the same. Passed hand to hand, they teach the whole party. The plain `charts` item is unchanged.
- **A lesson lifts a skill** (generic): the effect `ADD_SKILL_LEVEL` is interpreted: its subject's skill rises `amount` levels at once, never past the cap; with the param `own` the skill first becomes one of the subject's own for the rest of the run. The level notice and the run menu row show it, and every peer hears it through the practice state it already gets.
- **Looking up** (generic): a new use action, LOOK_UP ("Mirar el cielo"), whose use opens the lesson's sky for its user on the host's word; it spends nothing and refuses by day or in rain with words of its own.
- **Docs:** CHARACTERS.md (what was decided), TASKS.md.

Out of scope: Rodríguez's *El trato del capitán* (`el-trato`, next); any ending line for the lesson; the mouse.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `npcs-dialogue`: Caridad's lesson: her ask at night, the three finds and the hold, her charts, the sky panel, the lesson being the host's.
- `crafting-inventory`: the LOOK_UP use action and an effect that lifts a skill (`ADD_SKILL_LEVEL`).
- `endings-progression`: a skill taught by a lesson (levels at once, own cap, the notice).

## Impact

- Data: `leccion_tuning.tres` (the star catalogue, the lesson's numbers, the player's lines, the reward), `items/cartas_de_caridad.tres` (+ icon), `dialogue/caridad_talk.tres` (her lesson lines), `hud_text.tres` (the use verb, the panel's words, the refusal words, the skill effect's words).
- Code: `ItemUseData.UseAction.LOOK_UP`, `ItemUser.use` (the look-up), `EffectApplier` (ADD_SKILL_LEVEL) and `EffectLine` (its words), `Practica.teach`, `InventoryStrip.refusal_line` (the sky's refusals), a lesson role beside Caridad's other roles (`LeccionRole` under `NpcKeeper`), the pure sky (`PolarisSky`), and the HUD panel (`SkyPanel`, `SkyView`).
- Art: the charts' icon with her star (tools/art/item_icons.json, hand drawn); the sky is drawn in code.
- Tests: `test_la_leccion.gd`, `test_la_leccion_sky.gd`, `test_la_leccion_solo.gd` (1 player, offline, a journey whose second island is the lighthouse key), `test_la_leccion_net.gd`.
- Depends on la-farera (#242: Caridad, her talk, the choice role).
