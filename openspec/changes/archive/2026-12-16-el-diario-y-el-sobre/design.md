## Context

- `docs/ISLANDS.md` gives the mangrove key a camp ruin holding *El diario del Período Especial* and, 40% of the time, *El sobre de tres generaciones*; the lighthouse keeper's house holds the envelope 40% too. `docs/ITEMS.md` and `docs/CHARACTERS.md` describe both texts; `docs/LORE.md`'s table lists them as not built, and TASKS keeps "the camp ruin's texts" open among the el-manglar follow-ups.
- Found texts are meant to be items that "open a reading panel" and restore +10 morale once (npcs-dialogue "Found texts"). Nothing reads one yet. `TextData` has pages (`entries`), a pick mode, `morale_on_first_read` and `read_effects`, but no code runs them: its doc says reading "is built in" and its `uses` stay empty, so the inventory offers nothing. The only `TextData` in the game is the secret cay's note, shown once on the HUD's note label when the chest opens. The recipe pages read through an ordinary READ use (`ItemUseData.UseAction.READ`) and carry their words in their description.
- The game already has a paper card a player reads until they put it away: the sign note (`SignNote`, inventory-hud). The bottle's note (`BotellaKeeper.read_note`) opens a found note in it on the reader's own HUD through an unseen `IslandSign` that follows the reader, so the card stays open while they move.
- `FoundPages` lays the run's found pages beside a point of interest when an island loads (host only; the generator is not touched; rows of one item share its islands). It has no chance: every due page is laid.
- The mangrove's hardwood hammock (`hamaca_dura`) is the key's only dry campsite. Its drawing and its description already show a rotten hammock slung between two mahoganies, which is what is left of an old camp.
- Inventory and HUD scripts must not name `IslandTravel` (a load cycle; the islands gotcha). `ItemUser` runs on the host and, for its checks, on every peer's HUD. La-leccion's LOOK_UP use got past the same limit with a session signal (`CoopSession.looked_up`) that a run node listens to.

## Goals / Non-Goals

**Goals:**
- A found text can be read from the inventory: its pages open one at a time on the reader's screen only, chosen by the host, and the reader gains the text's Ánimo the first time they read it in a run.
- The diary (four handwritten pages) and the envelope (five) exist, written to `docs/LORE.md`'s rules, and lie where the docs put them: the diary beside the mangrove's old camp, the envelope beside the keeper's house or that camp, each at 40%, at most once a run.
- Solo: one offline player finds, reads and gains the Ánimo alone.

**Non-Goals:**
- A bigger reading panel with page turns, a page count or styles per `Presentation` (TASKS keeps "Reading panels for the note and the map" open). The sign note is the card for now.
- The AI diary that picks days mirroring the party's hunger (v2, `backend/`).
- Reading the secret cay's note again from the inventory: the chest picks its entry when it opens, and a read would draw another. It keeps no READ use.
- The run summary's "Textos" line (`RunSummary.texts_found`) and the `OPEN_TEXT` effect: neither is set or run by this change.
- Other camp ruins: the "camp of the ones who left" paraje keeps its own sign; `FoundPages` lays texts only beside points of interest.

## Decisions

### D1. The pages open in the sign-note card

The host tells the reader's peer which pages; that peer opens them one at a time in its own sign-note card, on an unseen `IslandSign` paper that follows the reader (the bottle note's way), each after the one before is put away with interact. Pause, going down, leaving the island or a screen ends the reading and drops the pages still waiting. The card already holds interact while it is open, so a page put away never reaches the world.

Rejected:
- The libreta's card (`LibretaCard`): its pages leave by themselves after a reading time. A letter should stay until the reader puts it away.
- The note label (`NoteLabel`): timed too, and one text replaces the one before, so five pages could not wait their turn.
- A new reading panel: a larger UI piece the sign note already covers for short pages; it can replace the card later without touching the texts.

### D2. Pages are written to fit the card

The sign note holds at most `SignNote.MAX_LINES` (8) lines of about 24 characters. A page is its heading on the first line, then its body. The data test measures every page in both languages (and the soft bodies, if any) with `SignNote.wrap_count`, as the bottle notes are measured. The texts were written short to fit, not split.

Rejected: splitting long bodies into extra cards at run time. That would need measuring on every peer's font, and a page that breaks mid-sentence reads worse than a short one.

### D3. Reading is a READ use the text carries in data

Each new text has one `ItemUseData` with action READ (2 s, `spends_use` false, no effects), the same as the recipe pages, so the inventory offers it like any use and refuses it for the usual reasons (down, at sea). `ItemUser` treats a READ use of a `TextData` as a read: `check` is OK while the text has pages, never NOTHING_TO_DO (a read always shows something), and `use` spends nothing and emits the session's new `text_read(player, text_id)` on the host. The run's reading node listens to it, so no inventory or HUD script names a run node (la-leccion's `looked_up` pattern). `TextData`'s and `ItemData`'s docs drop "uses stays empty": a text is read through its READ use.

Rejected: a read built into `TextData` with no use. The HUD offers only data uses, so it would need a special case in the inventory, the hold and the refusals, all of which a READ use already has.

### D4. The host decides, one message to the reader

`Lectura` is a child named "Lectura" of the run's `IslandTravel` on every peer (the bottle keeper's way: the path exists on every peer for the run, and a player's body may not). On `text_read` the host:
1. picks the pages (D5);
2. gives the reader `morale_on_first_read` (+10) and runs the text's `read_effects` on the reader, only the first time that peer's player reads that text this run;
3. sends the page ids to the reader's peer (`receive_pages`, host only; the host's own player at once).

The client checks the message: the item is a `TextData` of the catalog, at most 16 ids, each one of its pages. Nothing is sent to anyone else and nothing waits for a joiner: a read is over when its pages are put away. The host's memory of who read what is keyed by peer and lives for the run.

Rejected: keeping the memory on the player's body. A body can be gone on one peer while the other still holds it (Oficio's note), and the memory is host state no other peer reads.

### D5. Pick modes

Among the pages whose conditions hold for the reader:
- ALL_IN_ORDER shows every one, in order (the envelope);
- NEXT_UNREAD shows the first the reader has not read, and once they have read them all, the first again (the diary: a day per read);
- RANDOM_ONE draws one by weight with dice from the run seed, the text, the reader and how many times they read it. A page of weight 0 never shows. No new text uses it; the mode is built so every mode the data can name does something.

### D6. The camp ruin is the hardwood hammock

The mangrove key's old camp is its hardwood hammock. The hammock is the one dry campsite, so anyone who stayed on the key camped there, and its drawing and description already show a rotten hammock slung between two mahoganies. Its description now says that is what is left of someone's camp. The texts lie on the free dry cell nearest its anchor (`FoundPages`, NpcPlacement's rule), on both looks of the key.

Rejected:
- A camp ruin POI of its own. Points of interest keep 12 tiles from one another and the hammock is 30 to 45 cells, so a second POI cannot share it. Anywhere else on the key it would be a camp in the roots or on the beach the patrol watches, which no balsero would pick.
- A POI placed last (el-escondite's stage) on the beach: it could fit, but it would be the wrong place, as above.

### D7. The envelope's 40%: a roll per island, from the run seed

`FoundPage.chance` (default 1) is new. A page due on an island with a chance below 1 is laid only when that island's roll comes up: `hash([run seed, item id, POI id, island index])` seeds a generator whose first `randf()` is compared with the chance (`FoundPages.comes_up`). A reload rolls the same, so the restart rule holds, and the roll draws from no stream anything else uses, so no other page, pick-up or creature moves. An island whose roll fails lays nothing and does not count toward the page's islands.

The envelope has two rows (keeper's house, hammock), each with chance 0.4, `islands_per_run` 1 and `scaled_by_finds` false. The rows share the item's one island, so it lies on at most one island a run. A run that reaches both places finds it 1 − 0.6² = 64% of the time; a run that reaches one, 40%. That is the docs' "40% each".

Rejected: one roll per run for the item. The two places would then share a single 40%, not have 40% each.

The diary's row has chance 1, `islands_per_run` 1 and `scaled_by_finds` false: one diary, beside the camp on the mangrove a run reaches (a run reaches at most one).

### D8. The texts and the lore rules

Every page is handwritten. v1 has no AI text, and the diary keeps generation HANDWRITTEN until the v2 backend exists. Sources, all general history the rules allow:
- the diary: `docs/LORE.md` §3 (blackouts of up to 16 hours, milordo, grapefruit steak, the Chinese bicycles with no spare parts, the libreta);
- the envelope's 1965 letter: §2 (Camarioca's boat departures stopped in November 1965, flights from Varadero from December);
- the 1980 letter: §2 (Mariel, exiles hired shrimp boats, actos de repudio with eggs);
- the 1994 letter: §4, bullets 3 and 4 (rafters picked up at sea taken to the base; the camps' art from tent canvas and house paint, classes, newspapers);
- the 2017 note and the form: §6 (wet foot, dry foot ended in January 2017; *el bombo*).

Rules kept:
- No real person: the family's names are invented first names (Carmen, Rafael, Julio, Alexis, Daylin).
- No brands.
- No specific incident retold: the tugboat is never touched.
- Nothing jokes about the dead or the missing. The 1980 joke, the eggs thrown by people who stood in line for one, belongs to the family the act targeted and aims at the scarcity behind it, as the balsero-lore design asked. The history review (TASKS §11) keeps the final say on that entry.
- Spanish first with the spoken contractions where the writers would use them. The lottery form's printed fields stay in formal Spanish, the handwriting on its back does not. English keeps *apagón*, *milordo*, *bistec de toronja*, *libreta*, *acto de repudio*, *el bombo*, *Mamá* and *Abuela*.

### D9. The run bot

The bot never reads, so reading changes nothing for it. The texts are laid at load time by `FoundPages`, which draws from no generation dice and does not change the island's rows. The load-time dice that hash the rows (plants, buried caches) therefore stay put. The bot may pick a text up on its way. Bands are measured paired (main against this change, same seeds) on the shipped journey and the mangrove heading; see D10.

### D10. Measures

- **The envelope's rolls** (`FoundPages.comes_up`, run seeds 1–1000): beside the old camp at island 3, 393 come up (393 at island 4 too); beside the keeper's house at island 4, 389. A party that lands on the mangrove at island 3 and the lighthouse at island 4 finds the envelope on 622 runs (393 by the camp, 229 at the house), against the 64% two 40% rolls give.
- **The pages**: each of the nine, in both languages, wraps to at most 8 lines of the sign-note card (`SignNote.wrap_count`, held by a test).
- **Bands** (paired: main cd0cee63 against this change, the same seeds, frozen trees, `run_bot_table`, careful = `--policies=attentive --sight=11`):

| Lane | Wins, main → this |
| --- | --- |
| Shipped journey, careful, seeds 1–20 | 10 → 10 of 20 |
| Shipped journey, four players, seeds 1–10 | 5 → 5 of 10 |
| Heading the mangrove, careful, seeds 1–20 | 13 → 13 of 20 |
| Heading the mangrove, four players, seeds 1–10 | 4 → 4 of 10 |

Every run takes the same path and ends the same way. 53 of the 60 are the same to the second; the other 7, all through the mangrove, differ by 1 to 33 seconds on a later island (the bot may pick a text up on its way, D9). The island's rows do not change, so the load-time dice stay put, unlike `el-escondite`'s. Both shipped lanes are inside their targets; nothing was tuned.

## Reference games

- **Shattered Pixel Dungeon**:
  - `journal/Document.java` keeps each page of a document NOT_FOUND, FOUND or READ (`findPage`, `readPage`, `isPageRead`). `items/journal/RegionLorePage.java` gives each region a document of lore pages found in order, read in `windows/WndDocument.java` and `windows/WndStory.java`.
  - Borrowed: a text of several pages read in order, and a read state per page (the diary's next unread page).
  - Rejected: a journal that collects pages and keeps them across runs. Here a text is an inventory item that can be handed over, and nothing is kept between runs.
- **DCSS**: `item-use.cc` `read()` refuses through `cannot_read_item_reason` and then reads a scroll.
  - Borrowed: reading is an ordinary item use refused for the ordinary reasons.
  - Rejected: the item used up by reading. A found text stays and can be read again or passed on.
- **Brogue CE**: no readable texts. `Items.c` `itemDetails` writes an item's description. Kept: the item card carries what the object is (the description), and the pages carry what it says.
- **Don't Starve Together** (wiki "Books (DST)"):
  - Borrowed: reading is an inventory action whose effect lands on the reader.
  - Rejected: reading as one character's skill, books that wear out with use, and a sanity cost. Any player reads here, a text never wears out, and the first read lifts Ánimo.

## Risks / Trade-offs

- [Short pages] A page holds about 170 characters of body, so the letters are terse. → Each page keeps one fact and one human line. A larger reading panel can take longer texts later.
- [Pause ends the reading] Pause puts the page away (the sign note takes pause first), and this change then drops the rest. → Reading again starts the text over (the envelope) or shows the next unread page (the diary).
- [The envelope at the lighthouse] The keeper's house is Caridad's (endings thread); only a pick-up is laid beside it, as Ramón's photo and the recipe pages are beside other places, and her spawn rule and lamp are untouched.
