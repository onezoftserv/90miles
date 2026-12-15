# Proposal: coop-party-run

## Why

coop-full-run plays a whole run with two processes, a host and one client. Since then the run has grown things that only show with more players or that the two-player run never touches: the turtle seats two and leaves the rest of the party on the island (a split party), the dolphins and the fishing boat take everyone at an hour of the clock, the raft carries a locker and a stove, players bring keepsakes, boosts and carried skill XP from their profile, and the run plays at the host's Experiencia level. Joining a run already under way and a client's game crashing were only tested in one process (`NetHarness`), where nothing really crashes.

## What Changes

- **The whole-run check plays a party of four** (`tests/manual/coop_full_run.tscn`, `--party=N`, 2 to 4). The host drives the run and hands each client a task through the shared folder; each client does it through its own messages, as a player would. Client 1 does what the two-player run did (fights, the tiger, pick-ups, eating, a revive, a hand-over, a quit and rejoin on island 3, the raft build). Client 2 stows two cocos in the raft's locker on island 1 and its program is killed on island 4 (a crash): the run script starts it again and it must take its player back with all it carried. Client 3 joins the run already under way on island 2 and takes the cocos the locker carried across.
- **New features in the run**: client 1 fits the locker and the stove on the raft and lights the stove; on the first island that offers each, the party hails the fishing boat after dusk with a fire on the shore, follows the dolphins at dawn, and client 1 frees and feeds the turtle and rides her with client 2 while the host and client 3 take the raft (the two who rode wait on the next shore). With seed 1 that is the boat on island 3, the dolphins on 5 and the turtle on 6.
- **Profiles**: each process starts from a profile written for the run (the host's at Experiencia level 2; each client with chosen keepsakes, a boost and, for client 1, carried fishing XP). The host checks every player brings them once, also after the rejoin and the crash, that every peer plays at the host's level, and at the summary that every profile counted one landed run, banked a point per island, opened the almendrón key and lowered its level.
- **Snapshots** now also compare the run's Experiencia level, the raft's maximum, fittings, open job, locker contents and stove, and each sighting's stage, care and visibility.
- **`tools/net/coop_full_run.sh`** starts `COOP_PARTY` processes (default 4), restarts client 2 after its crash, and fails when any fails. CI plays the party of four with seed 1.
- **Fix, a crash in a full party**: ENet took three clients, so with four players a client whose game crashed could not connect again until the host timed its old connection out (15 to 30 s), and the "back before the host noticed" takeover (coop-reconnect) never happened in a full party. The server now takes one connection more than a full party, and the session turns away a new player past four with a "full" answer (`CoopSession.party_full`, `receive_join_refused`, `NetManager.refuse_join`), so the join screen says the party is full instead of "could not connect".
- **Fix, a launched raft's late message**: a launched raft leaves the tree at once and is freed at the frame's end; the host's locker message sent as it launched could still reach a client's copy there, where `multiplayer` is null, and logged a script error on every client. The raft's messages are now dropped once it is out of the tree.
- **Fix, a freed stove in the creature cues**: the cues keep the raft stoves they found for a few seconds; once a raft launched, its freed stove was cast every frame until the next scan (300 script errors across the party in CI). A freed stove is now passed over.

## Solo

Nothing here changes solo play: a solo session has no connections, never fills, and a raft's messages only come from a host. The full run is a co-op check by nature; solo whole runs stay with the run bot (`test_run_bot.gd`). The raft fix has a one-process test (`test_el_cajon_net.gd`).

## Calls made without the owner

1. One connection of slack, not more: a takeover needs exactly one, and a fifth real player still gets an answer from the game rather than being let in.
2. The four-player run replaces the two-player run in CI rather than running beside it: it covers everything the two-player run did, client 1 doing the same tasks.
3. Hooks set the clock for the boat and the dolphins and give the turtle's fish: catching three fish and waiting a game day would add many minutes to a run that checks replication.
4. The fishing boat's stop roll is not forced: a boat that does not stop is hailed in its next hour, up to four hours, so the real roll and its "passed" message are exercised too.
