# Proposal: la-cuenta

## Why

The harsh review of 2026-12-12 (main 8edb713, finding F8) found that the endings, the best writing in the game, are routed to the wrong facts:

- `EndingScene.pick` counts dead players as nothing. In co-op, if three of four players drown and one companion arrives, the run gets *Todos*, which closes with "Nadie se quedó atrás. Ni uno."
- Every landing ending narrates a raft ("La balsa toca fondo", "empujan la balsa", "La balsa se queda en la orilla"), even after the fishing boat, the dolphins or La Vieja carried the party in.
- *Los que llegamos* always says "Sobra una silla. Nadie la quita.", even when two players land and nobody was lost.
- Arrival one-liners exist only for the raft and the binoculars swim. The dolphins, the boat, the turtle, the wreck, the sail and the Gulf Stream all get "Llegó. Cómo, nadie sabe, y mejor no preguntar."

## What Changes

- **A dead player is a loss.** *Todos* needs two or more survivors, at least one companion met, no companion lost and no player dead or gone. A party with dead players and survivors gets *Los que llegamos*, and its last survivor gets *Solo*.
- **The ending names the vessel.** Each landing ending (*Todos*, *Los que llegamos*, *Solo*) has a `vessel` slot filled from its own states: `vessel_raft` (the raft lines as written), `vessel_boat`, `vessel_turtle`, `vessel_swimmers`, `vessel_dolphin_pod`, and `vessel_any` for a vessel with no line of its own or none known. The vessel is that of the route most survivors left by (a tie goes to the first survivor).
- **A loss line only after a loss.** A `loss` slot shows its state only when a player died or a companion was lost: *Los que llegamos* keeps "Sobra una silla. Nadie la quita." there, and *Solo* gains "Por costumbre cuentas cabezas. Te da una sola." for the last of a party.
- **Every route has its arrival lines**: two each for the sail, the Gulf Stream, the fishing boat, the wreck, the dolphins and La Vieja. `other` stays for a route added later.

## Solo

Works with exactly 1 player, offline. A lone balsero who lands on the dolphins reads *Solo* with the dolphins' line, no head count, and the dolphins' arrival line. 1-player tests in `test_la_cuenta.gd`.

## Capabilities

- Modified: `endings-progression` ("Ending selection", "Survivor one-liners", "Companions in the ending").
- Added: `endings-progression` ("The ending names the vessel", "A loss line only after a loss").

## Impact

- `scripts/run/ending_scene.gd` (`pick` takes the dead, `pages` takes the vessel and the dead, `own_lines`, `vessel_lines`, `vessel_state`, `lost_count`, `vessel_of`).
- Data: `dialogue/ending_todos.tres`, `ending_los_que_llegamos.tres`, `ending_solo.tres` (vessel and loss slots and states; the raft lines keep their ids), `dialogue/survivor_one_liners.tres` (six new states).
- Network: none. Every peer fills its own summary from what it already has.
