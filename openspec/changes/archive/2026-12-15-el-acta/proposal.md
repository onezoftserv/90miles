# Proposal: el-acta

## Why

The 2026-12-12 harsh review measured four-player parties of the run bot (seeds 1 to 10): 9 of 10 were caught on the coast cay and sent back to the sandbar, three never got past island 2 again, and seed 1 was caught on the sandbar five times in a row and never left act 1 in 86 game minutes. Captures per run: 18, 0, 6, 6, 14, 7, 15, 4, 5 and 4. The bot never hides and never frees a captive, so it is caught more than a person would be, but nothing in the rules stops the loop either:

- A capture lands the party on the previous island (on island 1, island 1 again), and that island's patrol boat starts its lap with its 20 s horizon warning as the island starts. The party stands on the open landing beach, without its raft or its fire sources, when the boat comes round; on island 1 there is no landing grace at all.
- A capture on the island a capture just sent the party to sends it back again, so a party that cannot shake the squad walks back down the chain and replays the sandbar until thirst ends the run.

A capture should cost a lot once (the raft, the fire sources, the island's progress, an island back), and then let the party get on with it.

## What Changes

- **The boat goes to port with the acta.** After a whole-party capture, the patrol of the island the party lands on (by a restart or a release) stays in port for its `capture_standoff_s` (patrol boat: 300 s): no boat is on the island, so nothing laps, lands a squad or sees a launch, even by day. Then each boat comes back as on any island, with its horizon warning. Rodríguez says so as the scene ends: "Y yo me voy pa' puerto a entregar esto. Eso me lleva un rato."
- **No second acta on one visit.** On an island visit a capture began, with no crossing since, a whole-party capture whose check fails no longer sends the party back: Rodríguez won't sign two actas so close together. He takes the fire sources, as a return does, and sets the party down on that island's landing cells with the island as it is (its raft site, its fires, what lies on it). His boat goes to port for its stand-off again. A good plea still releases the party at the next island.
- A crossing's landing (or any crossing ending) closes the visit's acta, so the next capture works as before.

## Solo

Every rule here holds for one player: a solo player is always the whole party, so a solo capture's restart lands with the patrol in port, and a second solo capture on that visit sets the player down on the same beach. The tests are solo (`test_el_acta.gd`), plus one host-and-client test for the landing on both peers (`test_el_acta_net.gd`).

## Capabilities

- Modified: `guardacostas-stealth` ("Capture outcome").
- Added: `guardacostas-stealth` ("The patrol stands off after a capture", "A second capture on one visit").

## Impact

- Data: `PatrolData.capture_standoff_s` (patrol boat 300 s); `beat_la_captura.tres` gains the staying outcome, the port line in every outcome, and the plea's release moves to priority 3.
- Code: `CreatureSpawner` (patrol held in port, sent to port, back after the stand-off; a patrol's dice are drawn in the same order whenever it spawns), `PatrolRoute.to_port`, `IslandTravel` (the visit's acta flag `ya_hay_acta`, the landing in place), `CaptureScene` (an outcome that sends the party nowhere sets it down before the scene ends).
- Docs: `docs/GAME_DESIGN.md` §9.
