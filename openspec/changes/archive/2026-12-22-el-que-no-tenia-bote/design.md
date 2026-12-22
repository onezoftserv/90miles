# Design: el-que-no-tenia-bote

## Decisions

**D1. The line names the way in words, not by `{rumbo}`.** The other islands' lines work out the way to their signature place, since they are generated. The village is drawn by hand and its houses are always to the east.

**D2. It says who left, not who is there.** The people of a visit are rolled: the balseros always, Ramón, the wedding and the line at the well by their dice. "Whoever had a boat left. Whoever didn't, made one" is true with all of them there and with none, and says what the player came to do.

**D3. The wedding moves, Ramón stays.** His boat needs the bay's deep corner. The wedding needs only sand, and the beach west of the houses is the way everyone walks from the landing.

## What other games do

- **Shattered Pixel Dungeon** (`levels/Level.java`, `feeling`; `scenes/GameScene.java`): the line on arrival names what is special about the floor and is always true of it. Borrowed.
- **DCSS** (`dat/des/portals/bazaar.des`, the `timed_msg` of its entries): a line tells of the place before it is in sight. Borrowed, with the way.
- **Brogue CE** (`Architect.c`, `addMachines`): a machine's interior is taken, and no other may use it. Borrowed as a check: no figure of a set piece stands within four tiles of where the boat ties.
- **Don't Starve Together** (wiki, *Set Piece/DST*; `docs/REFERENCE_DST.md` "Set pieces"): a set piece needs clear ground of its own size. Borrowed: the ground under every guest, not only under the props.

## Solo

The same with one player, offline; both tests play the village alone.
