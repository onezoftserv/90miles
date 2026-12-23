## Reference games

- **DCSS** (`hints_death_screen` in `hints.cc`): the advice at a death is picked by how the character was played, and at random among six when nothing stands out; its own comment there says it could be less random. Borrowed: advice at the moment somebody asks for it. Rejected: a random one, which can be the one just read.
- **Shattered Pixel Dungeon** (`Document.ADVENTURERS_GUIDE`, `Guidebook`): the guide's pages are found one after another, the first things to know first, and a page read stays read. Borrowed: an order, and remembering what was read. Rejected: pages to find; here the death itself opens the next one.
- **Brogue CE** (`gameOver` in `RogueMain.c`): the killer and the depth, the same words every time. Nothing taken.
- **Don't Starve Together** (wiki page "World Generation Screen", and our notes in `docs/REFERENCE_DST.md` "Loading-screen lines"): tips and bits of lore while the world loads, about anything, which a player can turn off. Borrowed: short tips, one at a time. Rejected: tips about anything; this one is about what just happened to this player.

## Decisions

- **In order, not by the seed.** The file's order is the order to learn them in. The seed gave a veteran the first tip and a newcomer the second.
- **Each player their own tip, the same joke for everybody.** Friends read the one-liners aloud to each other, so those stay the run seed's in co-op. The tip is only for whoever died, so nobody misses anything by reading another one. **Solo** has nobody to match, so the joke is chosen the same way as the tip.
- **The words before the tip change once the same thing happens twice in a row**, from what the log says of the run before. The saying is "tropezar dos veces con la misma piedra": the player is laughed with, not at, and no number of deaths is ever written (the same rule as `la-cruz`).
- **No new field in the profile.** The list of lines read (`te-conozco`) already does this job; it only needed room, and its order kept when two windows save it (`PerfilMerge`): what this side read since goes to the end. Before, the file's order won, and with everything read the oldest line came back for ever.
- **Read is what a summary showed.** A guest whose host is lost has their run counted at once, but its summary may never open. Its row's lines wait on it (`RunSummary.unread_lines`) until it does. A test counts every line that takes turns against it.
- **Tips that name a number or a tool are tied to it.** A test reads the tuning files for the sun's and the swim's thirst, the work's hunger, the three cups of a squall, the two pieces of wood, the cay the nailon starts on, the blade a coconut needs and the tube's half, so whoever tunes one of them finds the sentence to change.
- **Only the three meters' causes get more.** They are what most runs end on. Each creature keeps one tip: what stops it is one thing.
- **No difficulty number moves.**

## Risks

- A player who changes the language between two runs reads the usual words once instead of "la misma piedra", because the log keeps the cause as it was shown. Not worth a field.
