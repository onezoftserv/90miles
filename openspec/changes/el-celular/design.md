# Design: el-celular

## Context

`las-estampas` (2026-12-13) builds the ending picture in `EndingPicture`. For *Los que llegamos* it lays one chair per loss: each lost companion in id order with `chair_icon_of(npc, ending, fate)`, the icon of its first ending role for that ending and fate that names one, then a bare chair per dead player. Eight companions name an icon on one chair role each, with no conditions. `yunior` and `los-encargos` gave Yunior two chair roles on the same slot, `ending_chair` (his phone dead, while `yunior_el_telefono_done` is unset) and `ending_chair_charged` (the charger plugged in, once it is set), and the scene picks between them with `EndingScene.holds` against `RunSummary.flags`.

## Goals / Non-Goals

**Goals:**
- Yunior's chair holds the thing his line names, dead or charged, in the same style as the other chair icons.
- The icon and the line can never disagree.

**Non-Goals:**
- Any change to which line or ending plays.
- Props in other pictures.

## Decisions

1. **Two icons, one phone.** Decided: a phone 8 px wide and 14 tall standing on the seat, a black outline, a `#595652` bezel with a `#847e87` speaker and home button. Dead: a `#3f3f74` screen with a `#5b6ee1` glint and a `#cbdbfc` crack from the top right corner to the bottom left with a white impact point and one branch. Charged: the same phone shifted left, its screen lit `#5fcde4` with a `#b4ffe8` glint, the crack dark `#306082` over the light, and a 5×6 solar panel in the charger's blues (`#5b6ee1`, `#3f3f74`, a white glint) on a 1 px cable at its side. The panel is what tells charged from dead at a glance, and it is the thing the line names. Rejected: a battery or lightning sign on the screen (a UI symbol in a drawn picture, and too small to read at 1×); the item icon `cargador_solar.png` on the chair (the line's subject is the phone, not the charger).
2. **The chair follows the role the scene reads.** Decided: `chair_icon_of(npc, ending, fate, flags = {})` skips a role whose conditions do not hold against `flags`, with `EndingScene.holds`, the function the scene uses to pick its lines; `losses` passes `summary.flags`. Both peers hold the same mirrored flags, so every peer draws the same chair. Rejected: putting the dead phone on both roles (the charged line would sit over a dead phone), and reading the line's state from the built pages (the picture would depend on the text).
3. **Hand art through the existing tool.** Decided: hand sources `estampa_celular.png` and `estampa_celular_cargado.png` beside the other `estampa_` files, two `structure_sheets.json` entries after the baseball with outline `#000000`, built with a recipe holding only the two new sheets into `game/assets/art`. The builder rims each edge in black and refuses any off-palette pixel.

## Reference games

`reference/` is cloned in the main checkout. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `items/Heap.java` (the `Type` enum: `REMAINS`, `SKELETON`) and `Bones.java` (`leave`, `get`): a dead hero's remains hold one of their items for a later run to find. Borrowed: a lost person is remembered by one thing of theirs left where they should be. Rejected: making it something to pick up; the chair is a picture.
- **DCSS**, `crawl-ref/source/ghost.cc` (`ghost_demon::init_player_ghost`): a dead character's ghost carries their name, species and gear into another game. Borrowed: what is left reflects what that person did in the run (here, whether his phone was charged). Nothing of its rules is used.
- **Brogue CE**, `src/brogue/Items.c`, `itemName` with its details: an item's name and description change with what the player has learned about it. Borrowed: the same object drawn two ways by what the run did.
- **Don't Starve Together**, wiki page *Skeleton*: a player's skeleton stays where they died, and examining it names them. Borrowed: the dead marked by a thing of their own, not a label. Nothing is taken: no art, names, numbers or text from DST.

## Risks / Trade-offs

- **A future gated chair role.** Any companion may now give its chair roles conditions; the first role that fills and holds wins, in file order, as before.
- **Flags only.** `EndingScene.holds` reads flags and never warns twice; a role gated by a kind the ending cannot read never fills, and its chair stays bare, as its line would not show.
