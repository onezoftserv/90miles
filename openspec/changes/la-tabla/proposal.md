# Proposal: la-tabla

## Why

"The board: a rental surfboard rigged with a sail (board, tarp, hardwood, 2 rope), trade wind, no bleeding; one board per rider. Fastest and loneliest: sharks ×1.3, drift ×1.5; a squall or shark dumps the rider; the board is lost on arrival" (`docs/GAME_DESIGN.md` §7) is one of the two designed routes not built. The crossing side exists (`vessel-car-board`: per-rider boards, shark dumps, arrival scatter, items spent at the start), the trade wind now rolls on the first cays (`alisio-por-cadena`), and `escape-routes` already specifies "Board route" and "Rolled routes are never the guarantee". Missing: the items, the recipe, the route, the rental shack, a workbench on a generated island, and the companions' side (Tomás and Marisol list which vessels they ride and leave the board out).

## What Changes

- **Items** `tabla_surf` (the rental board; "devolver antes de las 5") and `tabla_vela` (the rigged board: used in the trade wind, it starts the route; spent at the start by each rider). Hand-drawn icons through `tools/art/items.py` (`item_icons.json`, pin 106 → 109 with the expired pills the alfredo change left unpinned).
- **Recipe** `vela_tabla`: board + tarp + hardwood + 2 rope at a workbench, 60 s, Building (Mecánico) ×2.
- **Route** `tabla`: item use of `tabla_vela`; requires the trade wind; each rider needs a `tabla_vela` of their own (spent) and not bleeding (capacity one per rider); found by holding a board; vessel BOARD 60 each, lost on arrival, landing 10–20 tiles apart; 30–40 s (the fastest), sharks ×1.3, the trade wind's 1 tile/s current ×1.5, a squall or a shark throws the rider off.
- **The rental shack** (`caseta_alquiler` POI): a board-rental hut with a workbench at its anchor and shade around it, holding 1–2 boards, a tarp, hardwood and 2 rope, always.
- **Placement**: the reef chain gets a `tabla` row, weight 0.4, starter POI `caseta_alquiler`. ISLANDS.md puts the board on the mangrove maze (0.4), the storm-key resort (1.0) and the yacht graveyard (0.5), none built; the reef is the built island nearest the mangrove (both island 3–4 of the journey). Rolled, never guaranteed: the raft stays first.
- **A rolled route brings its starter** through `la-red-fantasma`'s starter stage (`PoiPlacer.place_starters`): the shack is laid after everything else on its own stream and recorded as the route's start; the row is `starter_required`, so a shack that fits nowhere takes the board off the island.
- **A starter POI's workbench** on a generated island: the first placed starter POI with the WORKBENCH feature puts the island's workbench on its anchor (writer glyph `=`, canonical line `bench`, written only when there is one, so every island without one keeps its hash).
- **Companions**: a board carries only the player who rigged it, so no companion boards it; one that refuses the vessel calls out a refusal of its own for the route when its dialogue has one (`refuse_tabla`: Tomás and Marisol), else its general refusal.
- **Launch warning**: the item line of a carried item whose use starts a route names who would stay ashore (teammates in reach with no board, and companions), as the a-bordo launch prompt does.

## Solo

One board is enough: the shack always holds a board, a tarp, hardwood and 2 rope, and a bench. `test_la_tabla_solo.gd` (exactly 1 player, offline, through the shell on a real reef that rolls the board) finds the shack, picks up its pieces, rigs the board at its bench (60 s), waits for the trade wind, launches alone and lands on the next island without the board.

## Out of scope

- The tourist wreck's 30% board and the yacht vault (their islands are not built).
- A drawn hut for the shack: it reads as its bench, its shade and the boards lying round it.
