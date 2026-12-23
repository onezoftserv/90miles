## Context

`atencion-atencion` gave the cutter's lines several ways, pairs of Spanish and English in one list, and had `CrossingCutter` remember which one shows on a pass. The rest of the crossing's lines are single pairs read by `CrossingText.pick`, which takes the first two strings of a list: a list that grows still shows its plain pair to any reader that does not choose.

## Decisions

- **D1. One chooser a crossing.** `LineWays` holds what each line shows on this crossing, so a line keeps its words for as long as it shows, on a HUD that asks for it every frame. The cutter's own copy of that goes.
- **D2. A mood is another line.** What the robbed balseros do is remembered apart from what strangers do. Otherwise a player who has read three greetings would start the robbed ones in the middle.
- **D3. The fisherman's pages go together.** His two pages are one joke, so a way is all of his pages (`fisherman_more`), and the time he takes to let go, counted from the number of pages, stays the same.
- **D4. The paper in the bottle stays with the seed.** It is a thing the party finds: everybody reads the same paper, and it is saved as it was. Six papers in place of two are enough for something met once in several runs.
- **D5. The orders keep one wording.** Fins, rocks, squalls, swells and the fishing line are read at a glance, and a new wording would cost a hit.
- **D6. Two rows, not 64 letters.** The encounters' tests held each line to 64 letters, from when the row had one line. It shows two whole rows since `letra-entera`, so they now measure what the row measures.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- Shattered Pixel Dungeon (`Level.tileDesc()`, `CustomTilemap.desc()`, noted in `lo-que-pasa-flotando`): scenery with a line of its own, one text for each. Borrowed there: the line. Changed here: more than one, because a run is short and the sea is crossed five times in it.
- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): several texts under one key, drawn by chance. Borrowed: several texts. Rejected: chance, which with three repeats one time in three.
- DCSS (`dat/des` vaults with `allow_dup` off, noted in `lo-que-pasa-flotando`): what was seen once does not come again. Borrowed: the same for words, until all were read.
- Brogue CE (`blueprintCatalog` "Flavor machines", same note) and Don't Starve Together (wiki *Flotsam*, *Set Pieces*, same note) vary the thing and not what is said of it. Nothing borrowed.

No code or text was taken from any of them.

## Risks

- The profile remembers 600 lines. A run adds at most about fifteen from here.
- Two riders side by side may read different words for one thing. Each reads on their own screen, as with the coast guard's.
