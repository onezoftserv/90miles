# Design: crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada)

## Decisions

- **A flotsam piece, like the bottle.** The crossing already knows how to float a piece down a lane, show a grab prompt, take it from the deck or by a swimmer's touch, sync it and draw it. Each encounter is a flotsam piece of weight 0 (the paced roll never draws it) named by an `EncounterTuning`; the plan rolls the crossing tuning's `encounters` in order after the bottle, each with its own chance, so the swells' and the bottle's draws are unchanged. Data, not code: a third encounter is a `.tres`, a flotsam id and a sprite.
- **Not from the sandbar.** `min_stage` 1: the first crossing teaches the raft. From the coast cay on, 12% plus 2% a stage.
- **The choice is the lane.** Taking the castaway costs what any piece costs: steering to its lane while rocks and debris come. Nothing else is charged. Leaving them costs Ánimo (20) for every rider, more than pulling them aboard gives (15), because the weight of leaving someone is the point.
- **The turtle.** 10% plus 2% a stage, from the coast cay on. Freed: +10 Ánimo for every rider and the net she was caught in (`net_tangled`, which already untangles into a cast net). Left: −8, less than a person.
- **The pod.** 10% plus 2% a stage. Reached: +12 Ánimo, no gift; missed: nothing lost, because nobody is in trouble. It reuses the encounter rules with `sorrow` 0 and no gifts.
- **A gift, not a companion.** The castaway hands the rescuer one thing from their wreck (a jug, rope, a can, cloth), picked on the host. They go their own way at the landing, so no NPC, save data or joiner state is added.
- **Missed means gone past.** Once the beat's time has passed and the piece has left the sea, the castaway is lost. A crossing that ends first loses nobody.
- **Solo.** Everything works with one rider; Ánimo changes apply to whoever is aboard.
- **Sync.** The play state's `encounters` is a list in the tuning's order: the helper's peer id, `-1` for lost, or 0. Clients read an entry only when it names a rider or is `-1`.

## Reference games

- Shattered Pixel Dungeon: the `Ghost` and `Wandmaker` quests offer a stranger's request whose reward is an item (`Ghost.Quest`). Borrowed: a stranger you help hands you a thing; rejected: a quest chain.
- Brogue CE: captive monsters in shackles that you may free to become allies (`freeCaptive`, `becomeAllyWith`). Borrowed: someone in trouble met on the way; rejected: they join you.
- DCSS: no close match; Ru's sacrifices and morale-free design. Nothing borrowed.
- Don't Starve Together (wiki pages "Sanity", "Boat"): sanity changes from events seen at sea. Borrowed only as the idea that what you see (or leave) moves the mind meter; nothing else.
