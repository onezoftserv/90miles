# Design: seguir-la-aguja

## Decisions

- **The arrow post carries the choice.** The party already turns its heading at the arrow post (`los-rumbos`), so the needle is one more choice there, listed first: `departure_choices()` is the cay's id when the needle is offered, then the stop's offers (or the single next island when the stop holds one). The post stands whenever there is more than one choice, so a party with both pieces finds it even on an island with no fork. Its board points left for the needle, as for any first choice. *Rejected:* a separate prompt on the raft (a second place to look, and a raft does not stand on every route).
- **The needle is the default.** Unchosen, the departure follows the needle. That keeps `el-cayo-real`'s rule for a party that never looks at the post, and its tests, and the needle is what the party worked for. The choice is stored as a turned-away departure (`needle_declined`, by the index of the island left), so a heading chosen at a fork is kept as it was when the party turns back to the needle.
- **Open question 1 (one live level or split play): one live level.** A session runs one live island, so the choice redirects the whole island's exit, as a heading does: every crossing that leaves goes where the post points, and the first crossing to leave holds it for everyone still ashore.
- **Open question 2 (who chooses in co-op): any player, at the post.** Any player holds interact at the post; the host turns it and tells every peer who turned it, as for a heading. The choice fixes the destination for riders who leave later (it holds once a crossing has left). Solo: the one player chooses.
- **Party-scoped.** The pieces count between the party (`SecretRun.party_carries_both` reads every player's inventory), as `el-cayo-real` already does; no `ConditionData.Scope` was needed for it.
- **The cay is never named.** The post's prompt, the fork's line, a turn's line and the held line say "seguir la aguja" ("follow the needle") for the cay, through `RumboPost.heading_name`.
- **Choices can change mid-island.** Picking up or dropping a piece changes the choices with no signal of the travel keeper, so every peer's `RumboKeeper` compares the choices every 0.5 s and puts the post up or takes it down. A client reads the other players' inventories from the host's state, as it does for every body.
- **The needle at sea holds dead ahead.** A crossing's sea scrolls so the vessel heads up the screen, so the cay's bearing at sea is straight up (`AHEAD_RAD`, −π/2), held still (no wobble) while the carrier rides a crossing under way and the travel keeper's departure follows the needle. The HUD finds the crossing and the travel keeper by name, as the run HUD does, to keep the scenes out of a load cycle. *Rejected:* a bearing from the crossing's own progress (the sea has no map of where the cay lies; ahead is what the player sees).
- **Not built.** Open questions 3 to 5 of `secret-cay` (seeded and daily runs, exits for companions and vessel-less routes, the cay crossing's distance band and threats) stay open; the cay crossing is the ordinary crossing of its route.

## Reference games

- Shattered Pixel Dungeon: `SecretLevel` side branches entered once from the main line. Borrowed: the side island is a choice the party makes on leaving, once a run.
- FTL: Faster Than Light: the beacon map's jump choice, where any beacon in range can be picked and a quest marker shows one. Borrowed: the special destination sits among the ordinary ones in the same picker, marked rather than named.
- Don't Starve Together (wiki page "Telltale Heart"/"Compass"): a held item whose needle shows a direction. Borrowed only as the idea of a needle that points while carried.
