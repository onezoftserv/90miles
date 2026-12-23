## Reference games

- **Don't Starve Together** (wiki: "Boat", "Boat Patch"; `docs/REFERENCE_DST.md`, "Boat building", "Boat health and leaks"): a boat is a thing you own and keep mending over a whole world. Borrowed: what you built stays yours. Rejected: many boats kept at once; one raft is enough to look after.
- **Brogue CE** (`RogueMain.c`, `startLevel`): followers near you when you take the stairs arrive with you. Borrowed: what is yours comes along without a separate order.
- **DCSS, Shattered Pixel Dungeon**: only allies follow, never a thing left on the floor. Nothing borrowed.

## Decisions

- **Free, no rope asked.** The boat already costs its nails, resin and fuel or its captain's favour. One more price would keep the raft the better choice.
- **The landing's wear stays** (30 and 5 a stage). A towed raft still wants its mend, so the two ways cost about the same ashore, and the boat pays for itself at sea: more hull and half the hits.
- **Only boats.** Swimmers, the board, La Vieja and the dolphins have nothing to pull with. The almendrón is a vessel you already keep. Their prompts say the raft stays, so it is a choice and not a surprise.
- **Asked at the landing, not at the launch.** The host looks for a finished raft still standing on the island everybody has left. If somebody stayed behind and sailed it, there is none; no state follows the raft at sea.
- **Lost with the boat.** A boat that breaks, is rammed or is carried past the island brings nothing.
- **Seen, never touched.** Astern it has no body: nobody climbs on it and nothing hits it, so the crossing's numbers do not move.
- **Difficulty.** The run bot only ever leaves by raft, so its numbers cannot change. For the Duet chat: people who take boats will arrive better off than before.
- **Solo.** One player gets all of it. With somebody who would stay ashore the prompt says neither line, since they may still sail the raft.
