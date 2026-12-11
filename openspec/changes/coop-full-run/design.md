# Design: coop-full-run

## References

- **Don't Starve Together** (wiki pages "Dedicated Server", "Scrapbook"): the server simulates and every client draws what it is sent; the scrapbook is kept on each player's own machine. Borrowed: the client keeps its own album from what the server shows it, so a client's album fills like the host's. Rejected: nothing else from DST applies to test tooling.
- **DCSS** (its scripted Lua tests run headless by the `-test` mode): the game drives itself from a script and fails on a broken expectation. Borrowed: a scripted whole run that prints PASS and FAIL lines and exits non-zero.
- **Brogue CE** (seeded games and recordings): a seed reproduces a run. Borrowed: `--seed=N` fixes the run seed, CI plays seed 1, and the host prints the seed of every run.
- **Shattered Pixel Dungeon**: single player, nothing to borrow for co-op checks.

## Decisions

- **Two processes, a folder between them.** The processes talk only through the game's own network; the folder carries the script's own flags ("the crab is spawned", "the client has swung") and the snapshots. A flag is written to a temporary name and renamed, so a half-written file is never read.
- **What is compared.** Island id and index, flow, day, weather, clock (5 s slack), the travel state, the count of entities and pick-ups, and the run's kills; per player the position (12 px), the meters (3 points), statuses, bleeding, dead, downed, left, the inventory and the skill XP exactly, and the background for the client's own player (a background is known to the host and its owner only, by design: `Oficio.voice_id`); per creature its kind, position (40 px), hits, sleep, tangle and a boss's health; per pick-up its kind, count and place; the build site's progress, deposits and party; the raft's integrity and place; each crossing's time, integrity and riders.
- **Hooks, not bots.** The run bot steps a single offline process by hand and cannot drive a remote client. Here time is real and the client acts through the same calls the HUD makes (`attack`, `use_item`, `give_item`, `start_route`, the interact intent).
- **Kills on a client.** `CoopSession.show_kill(at, id)` names the kind when the host counted the kill (the creature had a world); `draw_kill` counts it on each client after checking the kind is in the catalog. The run record stays host state for everything else.
- **Kills on a join.** `_send_kills(peer)` goes out beside `join_state_sent`, on both paths (a new player and a player who takes their body back), after the join reply. The client replaces its list with the host's.
- **The rejoin.** The client's program goes back to the title (`GameShell.back_to_title`, which closes the connection) and joins again with the same saved identity, as a player whose game crashed and who starts it again does. The host must see the drop, then the same body under the new peer id, with the same inventory and skill XP.
