# Design: la-que-no-salio

## Context

Set pieces with choices exist (`la-balsa-en-la-sala`): the site, the panel, the host's decision, the run flag that keeps it closed and what a joiner hears. They stand on drawn islands and aboard or beside a ship. The generated islands of the middle of the run have none that gives anything.

## Reference games

- **Brogue CE** (`src/variants/GlobalsBrogue.c`, "Mixed item library"): several things in the open, one to take, and the rest shut. Borrowed: everything is named before the choice. Rejected: putting it back.
- **Shattered Pixel Dungeon** (`levels/rooms/special/CrystalVaultRoom.java`, `paint`): two prizes seen before one is taken; and `ui/Compass.java`, an arrow that points at the exit once it has been seen. Borrowed: a sign on the screen that points. Ours points before the place is seen, because the reason to walk is what is missing. Rejected: the key, and the prize that bites (`CrystalMimic`).
- **DCSS** (`dungeon.cc`, `_place_minivaults`, `_place_extra_vaults`): small handmade places dropped into made levels wherever they fit. Borrowed: fit by the ground the piece needs, and a smaller piece where the ground is small.
- **Don't Starve Together** (wiki, "Set Piece/DST"; `docs/REFERENCE_DST.md`, Set pieces): the failed survivor lying with their gear, and never a trap. Borrowed: somebody who set out before and did not go. Changed: ours did not die. They fell in love at the bus stop, got the visa, or are still in line for coffee.

## Decisions

**D1. Something new, not the same things farther.** The review's own proposal was to lay the nails, the tubes and the drums at the named places. Read on 160 islands, they mostly are: the median rope of a reef lies 81 tiles in. Nobody walks for the eleventh rope.

**D2. One choice of three, each a plan for the crossings left.** The sail is speed; the nails and the lamp are 20 more of raft and rocks called earlier; the tubes are the fenders and the packing. Food, water or cures; a decoy, a fire or Ánimo. None is the answer every time: it depends on what the raft wears, what the bag holds and what hurts. One of the nine gives nothing to carry, for a full bag.

**D3. Parts, not a finished fitting.** They are fitted at the raft like any others, at the usual cost of time.

**D4. Dealt without a repeat.** Three pieces, two islands: the run's number shuffles them, island 3 takes the first and island 4 the second. The raft needs ground seven tiles wide, which the mangrove never has; there the run's spare stands in its place, so there is still no repeat.

**D5. Where.** Half to 85 hundredths of the walk to the farthest ground, and 28 to 55 tiles: 6 to 11 s of walking each way. Clear of places (6 tiles), posts (4) and everything else (2), on the island's own dice. And out of reach of El Viejo's bar on the mangrove (more than 19 tiles from the skiff he keeps, `kept_routes`): at first it could lie beside him, and a red rag that leads to a crocodile is a trap nobody was told about. That takes the long walk away from a few mangroves in a hundred, where it lies 10 to 30 tiles in. Every peer works it out from the island it built, so nothing is sent and the island's text is unchanged. The cell is among the island's taken cells, so what is rolled later keeps off it.
- **Rejected:** a cell in the island's text. One more line to check in what a client reads, for something it can work out.
- **Rejected:** beside the reef's empty raft, whose way the player already names on landing. The other islands have no such line, and two reasons to walk are better on two sides.

**D5b. The walk pays for itself.** Measured first without this: 89 of 120 landings for a careful bot that never goes, 78 for one that goes. Going, taking, picking up and fitting it is a minute or more ashore, and a minute in the sun is some 25 of thirst with the norte coming; a third of the runs that end, end of thirst. A thing that makes who goes for it lose is a trap with a flag on it. So whoever tied the rag tied two coconuts to its pole, and they come with any of the three things; and the walk is at most 55 tiles, not 75.

**D6. The rag.** `el-humito`'s smoke says that somebody is there; this says that something is. The same place on the screen, the same weathers that hide it, the same class under both (`EdgeSign`), another shape and color, and it keeps clear of the smoke. It goes for good once the player has stood near the thing with it in view, or once somebody has taken from it. The line names the way once an island, 9 s after the landing, when the island's own line is over.

**D7. Win rates.** Whoever goes gets something, so whoever goes wins a little more: that is what makes it worth it. Whoever does not is where they were. Both are measured (tasks 3.2) with the careful bot, which can now walk there, and the numbers go to whoever holds the difficulty.

**D8. State.** The choice is the set piece's run flag, kept with a kept run and sent to a joiner like any other. Nothing new is kept.

## Risks

- [The same three every run] → two of three a run in shuffled order, nine choices, and one more is a `.tres`, a picture and an id. `docs/v2/new-content.md` has bigger things for these islands.
- [The raft's picture is 120 px wide] → its ground is checked, 7 by 5 tiles, on every island a test reads.

## Measured

Careful bot, alone, seeds 1 to 40, walking to it (`--inland=1`) against not looking at it (`--inland=0`), one tree:

| Seas | Without | With | Island 3, median stay | Island 4 |
| --- | --- | --- | --- | --- |
| 1 | 29 of 40 | 27 of 40 | 195 s to 303 s | 111 s to 139 s |
| 2 | 30 of 40 | 30 of 40 | 381 s to 378 s | 110 s to 192 s |
| 3 | 30 of 40 | 31 of 40 | 204 s to 249 s | 102 s to 130 s |
| All | 89 of 120 | 88 of 120 | | |

Before the coconuts and the shorter walk (D5b) the same three gave 78 of 120 with it. A player who looks round on the way stays longer than the bot, which goes straight there and back.
