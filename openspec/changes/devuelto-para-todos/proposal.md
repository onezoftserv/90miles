# Proposal: devuelto-para-todos

## Why

PR 188's four-player co-op check went red on a run that every player finished: the three clients' profiles counted a landing, while the host's counted a loss and opened the *Pluma de galleguito*, the keepsake for being caught by the coast guard. The cutter's last pass had rammed the raft on the final crossing. The host did what el-estrecho's "Devuelto at sea" asks and ended the run as `devuelto`. Each client landed first.

`IslandTravel.check()` lands the party on every peer the moment everyone waits on the far shore of the journey's last island. Only the host's `CaptureScene` holds the travel for a whole-party capture (`holds_travel` answers "no" on a client), and the riders' capture flags reach a client in the synced state, after the crossing's end. So a client whose crossing ended in the ram closed its run as a landing: the ending card, the almendrón key, two Experiencia levels off. The host's `devuelto` word came a frame later, to a summary that was already up. A two-peer test reproduces it every time.

## What Changes

- Every peer reads a rammed final crossing from the crossing's result, which comes with the crossing's end: every living rider of a rammed crossing is a captive (`Crossing.catch_all`). With that, the host's whole-party rule (`CaptureRules.is_whole_party`) says whether nobody in the run is left free.
- While that holds, and the run has not yet left the chain, no peer lands the party: the run stays open for the host's `devuelto` word, which already reaches every peer and ends it.
- A ram that leaves a teammate free (one who already crossed and waits on the far shore, or one still on the island) is no whole-party capture, and every peer lands as before.

## Solo

Solo is unchanged in play: the solo peer is the host, whose capture keeper already held the travel. A 1-player test pins it: a lone balsero rammed on the Strait keeps the run open until the router answers, never lands, and is returned; an uncaught final crossing still lands.

## Capabilities

- Modified: `endings-progression` ("Devuelto at sea": no peer lands a rammed party while the router's word is on its way; two scenarios).

## Impact

- `game/scripts/levels/island_travel.gd` (`caught_whole_party`, the landing branch of `check`).
- Tests: `test_devuelto_para_todos_net.gd` (host and client), `test_devuelto_para_todos_solo.gd` (1 player, offline).
