## Why

`docs/LORE.md`'s table still lists the bottle notes *nos_pasamos* and *noventa* (row 1.1) as not built, and TASKS §11 keeps "the unbuilt lore texts and items" open. `docs/CHARACTERS.md` and `docs/ITEMS.md` promise four handwritten bottle notes (overshot to Carolina, a raft packing list, "ninety miles", a curse at the current) as the offline versions of the AI notes, and `docs/CONTENT_MANIFEST.md` names the item `bottle_note`. None of it exists. The table's row 2 also says the wall slogans are not built, but they are (the coast cay's post, the fishing village, the consignas walls); one of the post's slogans quotes a real person, which the island-generation "Flavour signs" requirement forbids.

## What Changes

- ***Una botella con papeles*** (`bottle_note`): one found text, a green bottle with four handwritten papers in it, read NEXT_UNREAD (a read shows the next paper, the first again after the last). It was filled hand to hand, so each paper is someone else's:
  - *noventa* (joke): the Key West sign says ninety miles; a fisherman grandfather says the sea doesn't count them straight;
  - *nos_pasamos* (warning): a cousin saw Florida's lights and the current carried him to Carolina; fishermen pulled him out alive; "see land? paddle";
  - *la_lista* (shopping list): what to pack for the raft, ending "and don't tell anyone";
  - *la_corriente* (curse): a curse at the current, with a clean version for the "Sin malas palabras" setting.
  Every paper is invented, names no one and gives no year. Each fits the sign-note card in both languages. It reads like every found text: a 2 s Leer use that spends nothing, +10 Ánimo the first time each player reads it in a run.
- **Where it lies.** One bottle beside the flotsam line (`flotsam_line`) of the first generated island the party reaches (reef traps, rock colony, storm family or the freighter wreck), once a run, through a `found_pages.tres` row. The handmade sandbar and coast cay keep their layouts.
- **The coast cay's post.** Its first slogan, a real person's words, becomes the gusano/mariposa slogan of `docs/LORE.md` §2 with its charcoal reply underneath («EL GUSANO SE VA, LA PATRIA SE QUEDA», and the worm who comes back a year later as a butterfly with presents). A test holds that no wall or consignas slogan in the game uses the real slogans the table lists.
- One own-work 16×16 icon. Item icons go from 133 to 134.
- Solo: one offline player finds the bottle and reads its papers alone; nothing needs a teammate.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "The bottle of notes".
- `island-generation`: MODIFIED "Flavour signs" (the coast cay's post carries the gusano slogan and its reply).

## Impact

- **Data:** `items/bottle_note.tres`; one row in `found_pages.tres`; the coast cay's sign "a" in `islands/coast_cay.tres`.
- **Art:** `tools/art/fixes/items/bottle_note.png` built into `game/assets/art/items/`; `tools/art/item_icons.json`; both `License.txt` files; `tools/art/test_items.py`'s icon count.
- **Code:** none.
- **Tests:** `test_las_botellas.gd` (data, the row, the wall slogans), `test_las_botellas_solo.gd` (1 player, offline, through the shell); `test_sign_note.gd` and `test_sign_note_net.gd` read the post's new slogan.
- **Docs:** `docs/LORE.md`'s table, `docs/ITEMS.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- **Run bot:** no new rule (it never reads). It may pick the bottle up on its way.
