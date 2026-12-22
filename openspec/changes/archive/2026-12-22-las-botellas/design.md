## Context

- `docs/LORE.md` §1.1 and its table promise bottle notes *nos_pasamos* (a cousin who saw Florida's lights and was carried north to the Carolinas, rescued alive) and *noventa* (the ninety miles, and the sea that doesn't count them straight). `docs/CHARACTERS.md` and `docs/ITEMS.md` add a raft packing list and a curse at the current, the four handwritten offline versions of the AI bottle notes. `docs/CONTENT_MANIFEST.md` names the item `bottle_note`.
- Since `el-diario-y-el-sobre` a `TextData` with a READ use is read from the inventory: the host picks pages by the text's pick mode, only the reader's peer opens them one at a time in its sign-note card, and the first read in a run gives +10 Ánimo. `FoundPages` lays found texts beside a point of interest when a generated island loads, by rows in `found_pages.tres`.
- The crossing's bottle (`botella-al-mar`, `BotellaKeeper`) is another thing: a note found at sea that points to a wreck on the next island. It is not an inventory item and stays as it is. `ChainData.bottle_note_count` is 0 on every chain and read by nothing; this change does not use it.
- The coast cay's observation post has wall slogans as signs. Its first one, «AQUÍ NO SE RINDE NADIE», is a real person's words, which island-generation "Flavour signs" forbids. `docs/LORE.md` §2 has the gusano/mariposa joke ready for a wall.

## Goals / Non-Goals

**Goals:**
- The four bottle notes exist, written to `docs/LORE.md`'s rules (Spanish first, Cuban speech, invented people with no names or years, nothing that jokes about the dead), and a player can find and read them.
- No wall in the game quotes a real person's slogan.
- Solo: one offline player finds and reads the bottle alone.

**Non-Goals:**
- The AI bottle notes and the reply bottle (v2, `backend/`).
- Bottles on every beach (`ChainData.bottle_note_count`). One bottle a run keeps a found text a find.
- The sandbar's "first bottle note" in `docs/ISLANDS.md`'s hut row: the sandbar is handmade and many tests pin its pick-ups.
- `azucar` and the `milordo` recipe (LORE row 3) and *Pasajeros de pluma* (row 8): other work.

## Decisions

### D1. One bottle, four papers, the next unread

The four notes are one item, `bottle_note`, a bottle "filled hand to hand": each paper is in another hand, and a read takes out the next one (NEXT_UNREAD), starting over after the fourth.

Rejected:
- Four items, one a note. Each would need its own icon, and the icon check wants every silhouette different; four rolled papers would look alike, and four bottles too.
- RANDOM_ONE. A read draws again each time, so a player could read the curse three times and never find the cousin.
- ALL_IN_ORDER. Four cards in a row at a flotsam line is long; one paper a read lets the bottle be opened again later.

### D2. The order of the papers

The joke first (*noventa*), then the warning (*nos_pasamos*), the list, the curse. The first read is light and sets the number every player knows; the second is the lore's real warning and ends with a living cousin and a plain piece of advice. The curse comes last so the bottle never opens on swearing.

### D3. Beside the flotsam line, once a run

A `found_pages.tres` row lays the bottle beside `flotsam_line`, the first generated island that has one (every chain's island but the mangrove and the lighthouse), one island a run, scaled by finds like the other texts. The flotsam line is where the sea leaves things, so a bottle belongs there; once a run keeps it a find, not litter.

Rejected: the sandbar's ruined hut. Its pick-ups are pinned by the sandbar's own tests and the run bot's first minutes; one more pick-up there moves too much for a text.

### D4. The papers fit the card

Each paper is a heading (what it is written on) and a body of at most about 170 characters, measured in both languages and in the clean versions by `SignNote.wrap_count` against `SignNote.MAX_LINES` (8). The English *nos_pasamos* was cut twice to fit.

### D5. The wall slogan

«AQUÍ NO SE RINDE NADIE» becomes «EL GUSANO SE VA, LA PATRIA SE QUEDA» with, in charcoal underneath, the reply from LORE §2: a year later the worm comes back as a butterfly, loaded with presents for the same people who called him a worm. It is a made-up official line in the register of the real ones, and its reply laughs at the system's hypocrisy, not at the people who left. "VIGILANCIA REVOLUCIONARIA" (sign c) stays: it is an office's name, not anyone's words. A test lists the real slogans the lore keeps off the walls and fails if a layout sign or a consignas slogan carries one.

### D6. Run bot

The bot never reads. The bottle is laid at load time by `FoundPages`, which draws no generation dice and does not change the island's rows, so the load-time dice stay put. The bot may pick the bottle up on its way. The pinned run-bot seeds are left to CI.

## Reference games

- **Don't Starve Together**: messages in bottles wash up on the shore and are read from the inventory; each reveals something (a treasure spot). Borrowed: a bottle found where the sea leaves things, read from the inventory. Rejected: the bottle as a treasure map. Here it carries voices, not loot.
- **Shattered Pixel Dungeon**: `journal/Document.java` keeps a document's pages found and read, and region lore pages come in order. Borrowed: one item, pages read in order with a read state. Rejected: a journal kept across runs.
- **Brogue CE**: no found texts; an item's description says what it is (`Items.c`, `itemDetails`). Kept: the item card says what the bottle is, the papers say what is written.
- **DCSS**: reading is an ordinary item use, refused for the ordinary reasons. Borrowed, as in `el-diario-y-el-sobre`. Rejected: reading uses the item up.

## Risks / Trade-offs

- [One bottle a run] A party that skips the flotsam line misses it. → It lies on the first generated island; the row can widen to more islands later.
- [The curse] It swears on purpose (the Cuban voice). → The clean version shows with "Sin malas palabras", and it is the last paper.
- [The real cousin] Carolina rescues happened; this one is invented, with no name, year or boat, and ends alive, as the lore rules ask.
