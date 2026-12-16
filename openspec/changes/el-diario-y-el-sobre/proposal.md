## Why

The mangrove key's table in `docs/ISLANDS.md` has a camp ruin holding *El diario del Período Especial* and, 40% of the time, *El sobre de tres generaciones*, and the lighthouse keeper's house holds the envelope 40% too. Neither text exists, and no found text can be read yet: `TextData` has pages, a pick mode and a first-read Ánimo that nothing runs, so npcs-dialogue's "Found texts" (items that open a reading panel and restore +10 morale once) is still a promise. TASKS keeps "the camp ruin's texts" open among the el-manglar follow-ups, and `docs/LORE.md`'s table lists both texts as not built.

## What Changes

- **Reading a found text.** A `TextData` that carries a READ use is read from the inventory like any item (F, 2 s), and reading spends nothing.
  - The host picks the text's pages among those whose conditions hold for the reader: one drawn by weight, the reader's next unread page, or all of them in order, as the text says.
  - The reader gains the text's Ánimo (+10) and its read effects the first time they read it in a run.
  - Only the reader's peer opens the pages, one at a time, in its sign-note card, the next as the last is put away. Pause, going down, leaving or a screen ends the reading.
  - `ItemUser` emits the session's new `text_read` signal (no inventory script names a run node). A new run node, `Lectura`, keeps the host's memory of who read what and carries the one message to the reader.
- ***El diario del Período Especial*** (`diario_periodo_especial`): a teacher's 1993 diary of what her family ate. Four handwritten pages: a sixteen-hour apagón, milordo for the neighbour, bistec de toronja, the Chinese bicycle. A read shows the next page in order, and the first again after the last. The AI version that mirrors the party's hunger stays v2.
- ***El sobre de tres generaciones*** (`sobre_tres_generaciones`): a fictional family's papers, first names only, five handwritten pages read all in order:
  - Rafael's 1965 letter: too late for Camarioca, planes from Varadero;
  - Julio's 1980 letter from Key West: Mariel, a shrimp boat, the acto de repudio's eggs;
  - Alexis's 1994 letter from the base's tent camps;
  - Alexis's January 2017 note: wet foot, dry foot is over;
  - Daylin's unsent visa-lottery form.
- **The mangrove's old camp.** The hardwood hammock (`hamaca_dura`) is the key's one dry campsite, and its rotten hammock is already drawn, so it is the camp ruin; its description now says so. The diary lies beside it on every mangrove key the party reaches. The envelope lies beside it or beside the lighthouse keeper's house, each at 40% on the island that reaches it, on at most one island a run.
- **A found page's chance.** `FoundPage.chance` (default 1): a page below 1 is laid on an island only when one roll of the run seed, its item, its point of interest and the island comes up. A reload rolls the same, and no other dice move.
- Two own-work 16×16 icons. Item icons go from 131 to 133.
- Solo: one offline player finds, reads and gains the Ánimo alone; nothing needs a teammate.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`:
  - MODIFIED "Found texts": how a text is read, its pages, its Ánimo once a player, only the reader sees it.
  - ADDED "The Special Period diary".
  - ADDED "The envelope of three generations".
- `crafting-inventory`: ADDED "A found page's chance".

## Impact

- **Code:**
  - `game/scripts/crafting/lectura.gd` (new);
  - `item_user.gd` (a READ use of a text);
  - `coop_session.gd` (`text_read` signal);
  - `found_page.gd` (`chance`) and `found_pages.gd` (`comes_up`);
  - `game_shell.gd` (attaches `Lectura`);
  - docs of `text_data.gd` and `item_data.gd`.
- **Data:**
  - `items/diario_periodo_especial.tres` and `items/sobre_tres_generaciones.tres`;
  - three rows in `found_pages.tres`;
  - the description of `pois/hamaca_dura.tres`.
- **Art:**
  - `tools/art/fixes/items/diario_periodo_especial.png` and `sobre_tres_generaciones.png`, built into `game/assets/art/items/`;
  - `tools/art/item_icons.json`;
  - both `License.txt` files.
- **Tests:** `test_el_diario_y_el_sobre.gd`, `_solo.gd` (1 player, offline, through the shell) and `_net.gd`, plus any icon-count re-pins.
- **Docs:** `docs/ISLANDS.md`, `docs/ITEMS.md`, `docs/CHARACTERS.md`, `docs/LORE.md`'s table, `TASKS.md`.
- **Run bot:** no new rule (it never reads). Bands measured paired.
