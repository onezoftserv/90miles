## Context

A dialogue picks, among the entries of one state, the highest priority whose conditions hold; among entries with the same priority and conditions it plays the one its player heard longest ago in earlier runs (`nadie-empieza-de-cero`). Shouts also count what was shouted in this run (`a-grito-limpio`). So most of this change is data: a condition, or another entry. Code was needed only where nobody told the dialogue what had happened.

## Decisions

- **D1. A line that can be false is reworded, not gated.** "Good morning" becomes a greeting with no hour in it, and Caridad's sun becomes a door that has not shut since the hurricane: one line that always holds costs less than three that take turns. El Loco is the exception, because his joke is the shade he gives away; he gets a line for the squall and one for the night, and keeps his own by day.
- **D2. The friends' hail is a state, chosen in the keeper.** `call_friends` plays once the favour is done, after the thieves' and the storm's hails. A shout's ways are found by equal conditions, so a condition on `call_hail` would have mixed both sets.
- **D3. A talk counts as having been hailed.** "Hey! You know anything about motors?" after the motor was talked over is the keeper not looking.
- **D4. The squad silences them, not the boat.** They go quiet from the moment a squad rows in until it is back aboard (`PatrolRoute.Squad`), and say so once each way, to somebody near. A boat on its lap is there all night: silent people all night would lose the scene.
- **D5. The smugglers' memory of a run is the keeper's.** Each island starts them a new book, so `_told` holds which player heard the deal, over the whole run, and is kept with a run left for later. The short deal is a state of its own (`offer_again`); the same two lines are also a second way of `offer`: whoever heard the deal in an earlier run hears the form they heard longest ago, so the whole of it comes back now and then. The line for whoever the guard brought back goes only to somebody who heard the price before the capture: "same price" means nothing to a stranger.
- **D6. The robbery's three lines take turns** (`pick` = cycle, counted per player over the run). One of the runs that were read was robbed twice in five minutes with the same sentence.
- **D7. A talk by his boat leaves a run flag.** `ramon_junto_al_bote` is read by the greeting on the reef. The other way round (the reef first and then the cove, after a capture) is `esperanza_ii_greet_met`, picked by the keeper, because there it is not the run that knows but that player.
- **D8. `ISLAND_INDEX_AT_LEAST` is asked at last.** The kind was in the list and nobody answered it. It reads the journey's index as `CHAIN_FAMILY_IS` reads the chain. It holds back "this last stretch" to the sixth island, and with `negate` it tells the first cay.
- **D9. The first cay's return is a third outcome, on land only.** The party restarts the same cay either way. A cutter that catches a raft between the first cay and the second does take it back to a cay it left, so `captura_en_el_mar` keeps the old words there. The two ways of the outcome keep the two acts and the two goodbyes they had.
- **D10. On a return the act comes before the goodbye.** "I'm off to port" and then another form read out made him leave twice. Only the returns change: when he lets people stay, or lets them go, the act is the joke's last word.
- **D11. Old acquaintances sooner.** `de_siempre` asked for four runs behind and so opened in the fifth. Now it asks for three, for the six people who have those lines and for Rodríguez.

## Reference games

`docs/REFERENCE_DST.md`, "Favours and friendship (the hermit crab)" (wiki "Crabby Hermit"): the bond with the hermit shows in how she behaves, step by step, and a repeated favour does not earn the first one's reward again; borrowed: the friend's hail after the favour. Rejected: a friendship meter. "Examine lines" (wiki "Quotes"): a character has another line for the same thing when the weather, the moon or its state changes; borrowed: El Loco's squall and night, and the hour as a condition of the line. "Lore in fragments" already asked for lines that change on repeat meetings, with Rodríguez as the example; this change gives the first cay its own. From the notes of `te-conozco`: DCSS looks for the most particular line first and falls back to the plain one (`mon-speak.cc`, `_get_speak_string`), which is how a priority works here, and Shattered Pixel Dungeon does not introduce a quest twice (`Ghost.java`, `interact`), which is the smugglers' short deal. No code, text or number was taken from any of them.

## Risks

- Ramón's greeting for somebody he landed with (`State_greet_llegamos`) is written and not listed: its condition (`LANDED_WITH`) belongs to `en-la-cosa`. Whoever joins the two adds it to `states`.
- `fed_poco` and `huracan` are played by `en-la-cosa` for the other nine; Ramón's lines use the same names.
