# Design: caras-propias

## Context

`caras-conocidas` (2026-12-12) built `tools/art/companions.py`. It draws a hair-layer part from a text recipe: frame 0 per facing as rows of master palette keys, the walk by the body's bob, the crouch, swim and lying cells by `poses.py`, then a black rim over `body_man`. It proved the method on six tracked pack hairs and gave Papo, Dayana and El Chino their heads, with a clothing rule (decision 7 there) checked only for those three. `mono-y-pomo` added item parts and recolours to the same tool. The six companions built after them (Yusnavy, Tania, Marisol, Alfredo, Tomás and Yunior) took pack heads and clothing ramps from their own changes. The proposal lists what that left wrong.

## Goals / Non-Goals

**Goals:**
- Give each of the six a head of their own, drawn from `docs/CHARACTERS.md`: age, trade and voice, at 16×28.
- Make every companion's clothing pass the slot rule against the slots, the soldiers' olive and all eight others.
- Change only data and art: no script, rule or message.

**Non-Goals:**
- Yunior's smaller body (D11) and Marisol's belly: body shapes, follow-ups 5.1 and 5.2.
- Lobby parts: *Tu pinta* keeps its own list of eight hairs.

## Decisions

1. **The same method, no tool change.** Decided: six more recipe parts, appended after Papo's flask, each a HAIR `LookPart` beside its PNG, rimmed over `body_man`. The two bodies share one alpha mask (`test_look_parts.gd`), so Tania's and Marisol's heads fit `body_woman` as Dayana's does. The rows were drafted with a throwaway generator (symmetric spans around the skull's centre) and checked on contact sheets at x4 in every pose. Rejected: new layers, bodies or tool features, because heads alone carry who someone is at 16×28 (caras-conocidas D1).
2. **Yusnavy: a navy ballplayer's cap.** A pitcher who never got his visa still wears the cap. Decided: crown `#3a6f92` with `#2a5578` seams, a `#2a5578` bill with a `#222034` underside that juts past the brow (sideways, past the face), a white `#ffffff` button on top, short `#45283c` sideburns, and from behind the strap's white gap over dark hair. Rejected: the olive `hair_cap` he wore, which is the soldiers' patrol cap; slot azul's blues (`#639bff`, `#5b6ee1`), player 1's shirt; red (a political cap, caras-conocidas D6); any letter, number or team emblem, because no logos go in the art (CLAUDE.md "Don'ts").
3. **Tania: a big curly puff and a yellow band.** The blogger who hid in the observation post. Decided: a puff wider than her skull (18 px on a 14 px head) in `#45283c` with `#663931` curls and a `#222034` underside, a `#fbf236` band with a `#df7126` shade across her brow, and `#fbf236` studs at the ears. Rejected: glasses, because Alfredo wears them, and two pairs of glasses in one cast merge at 1×.
4. **Marisol: an orange headwrap knotted on top.** Decided: a *pañuelo* in `#df7126` with a diagonal `#fbf236` stripe and an `#ac3232` shade, its knot standing up as two ears; no hair shows. Rejected after the first preview: red with white dots, which read as a famous mushroom-headed game character, and no copyrighted characters go in the art. Her body is unchanged (follow-up 5.2).
5. **Alfredo: white hair combed back, and wire glasses.** Sixty-seven, a doctor, twenty-five years in Hialeah. Decided: hair in `#ffffff`, `#cbdbfc`, `#9badb7` and `#847e87`, swept back from a receding hairline so his forehead shows, with full white hair from behind. The glasses are a `#595652` frame across the eye row with pale `#cbdbfc` lenses, the glare that reads as glasses at 1×. Papo is bald with a moustache and Ramón has full grey hair (`hair_1`), so the three older men read apart.
6. **Tomás: a wide straw hat.** Eighty and on his third crossing. Decided: a *yarey* hat, crown and brim in `#f6dcb4`, `#e4b488` and `#c08a5a` with a `#45283c` band. The brim is 20 px wide on a 14 px head, so his silhouette is unlike anyone's, even at the edge of sight. White `#cbdbfc` sideburns under the brim, and a white nape from behind. Rejected: the olive cap (D2).
7. **Yunior: a short black crop with bleached tips.** Twelve, eleven days alone on a cay. Decided: `#222034` roots with `#45283c` texture, four tufts standing up with brassy bleached tips (`#d9a066`, a `#fbf236` sheen) over a ragged edge, a short fringe and cropped sides: the bleach a boy got before leaving, grown out. A first draft in plain black with a `#3f3f74` sheen read too close to the balsera trigueña slot look's dark hair (0.40 of his head pixels differed where the test asks 0.5); the tips read as him and younger beside the adults' caps, hats and wraps. His body stays `body_man` (D11).
8. **Clothing for five, apart from the slots and each other.** Decided:

   | Companion | Highlight, base, shade, line | Why |
   |---|---|---|
   | Tania | `#847e87` `#595652` `#45283c` `#222034` | charcoal under the yellow band; El Chino's purple was hers too, and the two can share a run (they narrate the credits together) |
   | Marisol | `#ffedde` `#d77bba` `#76428a` `#45283c` | a pink dress, bright on her skin row; the verde slot's greens were hers |
   | Alfredo | `#cbdbfc` `#9badb7` `#847e87` `#595652` | a pale blue-grey shirt; his white highlight was amarillo's |
   | Tomás | `#418b77` `#2b6c5a` `#323c39` `#222034` | a dark green work shirt; azul's blue was his highlight |
   | Yunior | `#70d5e9` `#3a94b5` `#35678a` `#222034` | still sky blue, off azul's ramp |

   Yusnavy keeps his orange (`#eec39a`, `#df7126`), which already passes. The rule is caras-conocidas D7: no highlight or base is a slot or uniform colour, and each base reads apart from every slot mid and every other companion's base by 30° of hue or 1.3:1 of contrast. The closest pairs: Yunior and Dayana (34°, 1.05:1), Tania and rojo (34°, 1.13:1), Alfredo and Yunior (5°, 1.49:1), Tomás and Yunior (33°, 1.79:1). Rejected for Tomás: cream (`#f6dcb4`, `#e4b488`), which read as bare skin on his skin row in the preview.
9. **Skin rows and bodies unchanged.** Yusnavy `body_man` row 0, Tania `body_woman` row 1, Marisol `body_woman` row 2, Alfredo `body_man` row 0, Tomás `body_man` row 1, Yunior `body_man` row 1, as their changes chose.
10. **One look in every pose.** The standing frame (the portrait), the seated and swimming frames (`pose_frame_of`) and the lying cells come from the one composed look, so each head shows everywhere with no per-pose art. Each pose's frame shows every pixel of the head part, and at least half of those pixels differ from every other companion, player slot and soldier at the same place (tested).
11. **Yunior's smaller body is not built here.** A body part shorter than `body_man` needs pose rules per body. `poses.py` and its GDScript copy `PoseRules` hold the MetroCity rows: the lying rule moves rows 0 to 17 as the head block, and the crouch deletes rows 21 to 23 and 27 to 29. Shortening the body below the head moves the head down a row per row taken out, so the lying cells would cut his chin and the crouch would take his shoulders. Done right, it means rules made per body from the man's and a deletion table, and invariant tests that know them. That is follow-up 5.1.
12. **Ids.** `hair_` and the NPC id, as caras-conocidas D12.

## Reference games

`reference/` is cloned in the main checkout. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `sprites/SeniorSprite.java` (its constructor): the senior monk is drawn from the monk's texture with frames of its own, so it reads as kin but not the same. Borrowed: one shared body for everyone and a head that is only theirs. `sprites/MirrorSprite.java`, `updateArmor`: a copy dressed exactly like the hero. Rejected for companions: looking like a teammate is what this change removes.
- **Brogue CE**, `src/brogue/IO.c`, `getCellAppearance`: an ally keeps its own kind's glyph and colour on the map, and `printMonsterInfo` adds "(Ally)" only in the sidebar. Borrowed: who someone is reads from their look on the map, not from a label.
- **DCSS**, `crawl-ref/source/tilepick-p.cc`, `tilep_job_default`: each background dresses the player's doll in its trade (a hood and leather jacket for a stalker, an animal skin for a berserker). Borrowed: the trade worn where it reads, the pitcher's cap, the farmer's straw hat, the doctor's glasses. `tilepick.cc`, `_tileidx_monster_no_props`: uniques have tiles of their own, as before.
- **Don't Starve Together**, wiki page *Wickerbottom*: an elderly librarian whose grey hair and glasses carry her age at sprite size. Borrowed: white hair and glasses as the small-scale read of Alfredo's age and trade. Wiki page *Walter*: a child drawn shorter than the adult cast. Noted for follow-up 5.1, not built. Nothing else is taken: no art, names, numbers or text from DST.

## Risks / Trade-offs

- **Any new companion needs a head and a ramp.** The test holds the rule for the nine that exist. A tenth must be added to its tables.
- **A body change needs the rows redrawn.** If the heads' body changes shape, the drift and invariant tests fail first and name the part and cell.
- **The palette is filling up.** Nine bases now sit apart. A tenth companion may need a new palette colour before its clothing can pass.
