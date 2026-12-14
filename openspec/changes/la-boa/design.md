# Design: la-boa

## Decisions

- **The grab lives in the ambush brain.** The bestiary hands the boa's hit to "grab_drag"; the boa never drags (`drag_speed_tiles_s` 0), so a HOLD state on `HiddenAmbush` is the whole sub-machine for now. A dragging grab (the crocodile) would add movement to the same state; el-viejo decided its boss has no grab.
- **Pinned, not captive.** `PlayerBody.pinned` already stops movement and still lets the player interact, which is exactly the mash. Nothing new on the player.
- **The mash is a press, rolled before the squeeze.** Each whole second: if the held player pressed interact since the last roll, roll 50%; only then squeeze. Holding still never frees, so mashing is the answer for a lone player, which is the bestiary's solo rule. Expected cost alone with mashing: about 10 health.
- **Two blows within 4 s from anyone but the held player.** The bestiary says teammates hit twice; a window keeps two stray blows a minute apart from counting.
- **Where.** The bestiary says the lighthouse garden. The `old_garden` POI is guaranteed on the lighthouse cay, so one boa sits in the scrub nearest it (the el-viejo POI placement). Hardwood hammock islands do not exist yet.
- **Caridad warns you.** That line belongs to the endings thread's Caridad; the field note and the creature's hint say "keep to the path" meanwhile.
- **Art.** Rough first: the moray's frames recoloured with leaf specks for the hidden frames and a tan, blotched head, in master palette colours.

## Reference games

- DCSS: constriction (`constrict.cc`, monsters with `AF_CRUSH`): a constrictor holds and damages each turn, and the held player struggles free with a chance per try. Borrowed: hold plus damage per tick plus an escape roll per attempt.
- Brogue CE: eels and bog monsters that `MA_SEIZES` hold the player, who escapes by struggling (moving) with a chance (`seizedBy`, struggle in `playerMoves`). Borrowed: escaping means acting, not waiting.
- Shattered Pixel Dungeon: `Roots` and the `Ensnared` style holds that pin the player in place. Borrowed: pinned in place while held.
- Don't Starve Together (wiki page "Cookie Cutter"/"Grab" mechanics in general): creatures that latch on until hit off. Borrowed only as the idea that a partner can knock the creature off; nothing else.
