## Context

A standing NPC is one figure (`NpcBody`) with a talk point, placed by the host from its spawn rule and served by roles (`NpcRole`: trade, smugglers, companions). `NpcTalk` gives any NPC a favour, `TradeKeeper` gives any NPC with a trader file a shop, and an ending role with run-flag conditions puts lines of someone who never joined in the credits (Caridad's lamp). `SetPieceSites.rolled` gives a set piece dice of its own, held off under GUT. `NpcData` has group fields nothing reads, and a spawn rule's `chance` is not rolled.

## Goals / Non-Goals

**Goals:** a group that shares the island with the party, wants the same things, and answers to being helped or wronged across the run; built so the later set pieces are data and words on the same role.

**Non-Goals:** fighting them; balseros who follow the party; their raft at sea and set pieces 2, 7 and 15 (the next changes); teaching the run bot to trade, help or rob.

## Decisions

- **D1. One NPC with mates.** The group is one NPC (`otros_balseros`), who talks, trades and has the favour by the built roles; its mates are drawn figures the new role stands. Three full NPCs would triple the talk points and the dialogue for one situation. A `BalserosData` file beside the NPC (`npc_balseros_<id>.tres`, as traders and smugglers have) makes any NPC a group.
- **D2. The camp's dice are a set piece's.** `balseros_camp` (50%, islands 2–5) rolls through `SetPieceSites.rolled`, so nothing else of the island moves, seed 0 never has it, GUT holds it off and the run bot's `--set-piece` pins it. A list of island variants that always hold the camp serves the village ("other balseros always present"). At most two islands a run (`max_per_run`), so a group robbed on one can be met again, which is what makes "they remember you" mean something. Never on the last island: they have sailed.
- **D3. By a palm, on the beach.** `stand_by_palm` with beach or dune ground: they compete for the palms. An island with no palm puts them near the landing.
- **D4. Competing is bounded.** One trip each 45 s by day, one unit a trip, 3 of each a stay, never a palm's last coconut, never within 3 tiles of a player, and only what the island itself laid: what a player put down is the player's. All of it goes to the pile, where trade or robbery can get it back. So a slow party loses up to 3 coconuts and 3 driftwood, never the raft. Arrival is decided by the host's clock, and what is no longer there is not taken.
- **D5. The pile is what they have.** Its units are the starting goods less what was sold plus what was brought, so buying the tubes and then robbing the camp does not pay twice.
- **D6. Robbing costs everybody.** Every living player on the island loses 20 Ánimo, not only the robber: the party did it. The act is a 2 s hold labelled *Robarles*, so nobody does it by pressing through a talk. Two inner tubes are a raft's flotation, so the temptation is real; helping gives one tube for 2 rope, and trade the rest. Goods that do not fit lie at the pile.
- **D7. They remember by a run flag.** `balseros_robados` closes their trade, favour and small talk everywhere, and hides the pile on later islands. They do not call the patrol: people without papers do not call the guard.
- **D8. The credits.** Helped and never robbed: a line in every ending with an arrival. Robbed: another line, in every ending.
- **D9. Every peer.** The host sends the camp whole (looks, spots, goods, robbed) to every peer and to a joiner; a trip is one message with its path, and each peer walks the mate itself. A joiner sees a mate under way at its spot.
- **D10. Bands.** Careful solo (attentive, sight 11), seeds 1 to 20, against main: 11 won with and without the camp, the same seeds; 19 of the 20 runs are the same second for second, and seed 19 only spends its fourth stay differently and loses to thirst either way. Four players, seeds 1 to 10: 9 runs the same to a few seconds; seed 7, won without the camp, goes round between the first two cays until its time is out. It branches at the first piece of driftwood taken, with plenty lying, and does so whatever the camp takes afterwards (tried 1, 2 and 3 a stay): one run's luck, not a shortage. The bot neither trades, helps nor robs, so this measures only the competing.
- **D11. Only from plenty.** So that it never is a shortage, they leave three of an item lying for each player of the party.

## References

- **Shattered Pixel Dungeon, `Shopkeeper.java` (`flee()`)** — borrowed: wrong the keeper and the shop is gone. Rejected: he takes the stock with him; here the robbery is the point and the loss is the relationship.
- **Brogue CE, monkeys (`MA_HIT_STEAL_FLEE`, `Combat.c`)** — borrowed: somebody else on the level wants your things and carries them where you can get them back. Rejected: taking from the pack.
- **DCSS, `attitude-change.cc` (`gozag_break_bribe`)** — borrowed: a neutral group whose attitude is one state, broken by one act. Rejected: they do not turn hostile.
- **Don't Starve Together, [Pig King](https://dontstarve.wiki.gg/wiki/Pig_King)** and `docs/REFERENCE_DST.md` "A barter NPC in a village" — borrowed: a peaceful trader who lives among his people. Rejected: he holds no grudge; ours do. "Monkeys take items from the ground" — borrowed: rivals for what lies about, bounded so the player's own things are safe.

## Risks / Trade-offs

- Fewer coconuts and driftwood on half the islands: measured with the run bot, the camp stepped as the other keepers are.
- One player can cost the whole party 20 Ánimo. The label says what it is, and that is a co-op argument worth having.
