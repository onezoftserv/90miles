# Design: las-consignas

## Shape

```
IslandTravel
└── NpcKeeper "Npcs"
      ├── … (Chivato, Lanchero, Trade, Candados, Comite, Inspector)
      └── ConsignaKeeper "Consignas"   scripts/npc/consigna_keeper.gd
            RPCs: place, read (any_peer), keep, reveal, set_dug
CoopSession (every peer, freed with the island's furniture)
├── Consigna0 … Consigna4   IslandSign, look "slogan"
├── ConsignaHint            IslandSign
└── ConsignaCache           BuriedCache (only once the order is read)
```

- `ConsignaTable` (`scripts/npc/consigna_table.gd`, `resources/consignas.tres`) with rows `ConsignaData` (`scripts/npc/consigna_data.gd`): the islands, how many per island, distances, the slogans and their marks, the sign's, the note's and the libreta's forms, the reach and the gap of a reading, the cache's contents. The row script holds `const SELF` (the engine's exit cleanup needs it).
- **Not an NPC, but a role** under the NPC keeper, as the domino boxes are: a fixed path on every peer for its RPCs, the same island and joiner hooks, and no edit to `game_shell.gd` or the island generator.
- **Placing** (`ConsignaKeeper.spots`, static and pure): from `NpcPlacement.free_cells` less the cells of NPCs, the domino box and clue and the island's own buried caches; shuffled by a generator seeded from `hash(run seed, island number)`; slogans picked greedily at least `min_landing_tiles` from the landing and `min_apart_tiles` apart (halved, then dropped, on a cramped island); the rows and the order shuffled by the same dice; the note within `hint_tiles` of the landing; the cache within `cache_tiles` of the order's last slogan. The host sends it once (`place`) and to joiners; every peer builds the same `IslandSign` nodes with the table's words.
- **Reading.** The sign note opens on the local press, as for any sign. The role listens to the HUD's `SignNote.opened` (no HUD edit), and for a slogan sends `read(slot)` to the host. The host checks the sender's own body (alive, standing, within `reach_tiles` of that slogan, not faster than `read_gap_s`), answers that peer with `keep(index, slot)` and moves the party's order. A client cannot move the order from afar or by flooding.
- **The libreta.** `keep` queues a line built from the table (`ConsignaTable.libreta_line`) and `LibretaKeeper.note` writes it when the sign note closes, so the libreta's card does not cover the wall being read. `note` already writes once per key.
- **The order.** `_progress[index]`: equal to the next slot of the order, plus one; otherwise 1 if it is the order's first, else 0. At the order's length the host sends `reveal(index)`.
- **The cache** is a `BuriedCache` node (tool-verbs): same prompt, same tool kind so the shovel-oar's verb applies, same hold and hand cost from `BuriedCacheTable`. The host's first completed hold drops the table's items round the hole and sends `set_dug`. It is not one of the island's own `BuriedCaches` (those are placed from the layout alone on every peer); it only looks and digs like one.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source could be read or cited (task 4.1). Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: signposts and engravings that hint at a level's secret, and keys or altars that open a vault. Borrowed as an idea: text in the world as the key. Rejected: a locked room; ours is a spot on open sand.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` and our study's row "Las consignas"):
  - *Ancient Mural*: a row of wall pictures that mean something only when looked at one after another. Borrowed: the reading order is the content. Rejected: lore only; ours pays out.
  - Examining things ("inspect" quotes): looking at an object is itself an action the game can count. Borrowed: a reading is an intent the host counts.
  - *Suspicious Dirt Pile* / buried things (through tool-verbs): a found clue leads to a dig.

## Decisions (made without the owner, for review)

1. Five slogans of ten per run; at least 4 tiles from the landing and from each other.
2. Any wrong reading starts the order over, except that the order's first slogan counts as a new start.
3. The readings of the whole party are one sequence, in the order the host receives them.
4. The cache holds 2 chavitos, 2 tins, 1 rum, 1 flare.
5. No sound cue.

## Risks

- A reef too small for five spread slogans gets them closer together; one with fewer than seven free cells gets none.
- The note's text is longest with the longest marks; a test holds it to the sign note's eight lines.
