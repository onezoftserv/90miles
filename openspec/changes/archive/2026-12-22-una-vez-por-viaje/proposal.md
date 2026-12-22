# una-vez-por-viaje: each scene of the reefs is met once a run

## Why

The reef cays played as the places a run visits most (2026-12-22, 100 run seeds; 48 reefs of 16 runs toured whole). A run is offered two or three of them (54 runs and 32 runs of 100), and the ground is never the same twice: five shapes, dealt without a repeat. What stands on the ground is:

- A reef could lay five parajes, and only three have a face or words: the dead light, the pole of names and the camp. A reef lays two to five. In 84 of the 86 runs with two reefs or more, at least one scene stood again on the second, sign and all. "The third light I have climbed, with the same plate" is the moment a player knows the islands are dealt from a small box.
- The blue hole is the reef's great surprise and it can come twice: 13 runs of 100 may meet two or three, with the same engine of the same Chicho at the bottom. And 35 of the 86 never see one.

## What Changes

- A paraje may be marked as met once a run. The run deals those of a chain to the stops that may hold it, so no reef can stand a scene another reef of the run has.
- Six new scenes and a second camp for the reefs, nine in all, three a stop: the bus stop, the billboard, the tray antenna, the straw militiaman, the sea bicycle, the refrigerator, and the hut of the bad weather. The camp of the ones who left stays on islands 1 and 2, where a run meets it first.
- A roof opens no tidal chamber: the stranded car, whose shade fell on rock, was taken for the limestone cave, and the ground beside it turned to deep water at high tide.
- The blue hole is drawn as often as the standard reef, and once a run at most.

## Capabilities

### New Requirements

- `island-generation`: "A scene once a run", "A roof is no cave".

### Modified Requirements

- `island-generation`: "Reef parajes", "Chain variants", "The blue hole".

## Impact

- `game/scripts/data/paraje_data.gd` and `chain_variant_data.gd` (`once_per_run`), new `game/scripts/levels/generation/paraje_deck.gd`, `paraje_dresser.gd`, `chain_variants.gd`.
- `game/resources/parajes/`: seven new files; `campamento.tres`, `faro_muerto.tres`, `palo_de_los_nombres.tres`; `game/resources/chains/reef_traps.tres`.
- Six new landmarks in `game/assets/art/structures/`, drawn by hand for the game.
- Seeds: a reef's ground is what it was, its parajes and its variant are not. Nothing new is sent, and a run kept from before opens with the new dealing.
