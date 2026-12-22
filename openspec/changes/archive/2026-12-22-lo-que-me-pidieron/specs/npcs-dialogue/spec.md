## MODIFIED Requirements

### Requirement: One favour
A standing NPC's first quest SHALL be its one favour, kept in the libreta of each player who was asked ("What people asked, in the libreta") and in no other quest log. While it is open, a player who has already met the NPC and for whom every step's conditions hold SHALL see the favour's prompt line ("[E] Darle la madera a Ramón"); their completed hold SHALL make the host apply every step's `on_complete` effects to that player, pay the quest's rewards to that player (an item that does not fit their inventory is laid at the NPC's feet), mark the favour done for the whole party, set the run flag `<quest id>_done`, tell every peer, and play `<quest>_done` to that player. A first talk SHALL never take anything. A player for whom the conditions do not hold gets the `<quest>_active` closing line and nothing is taken or paid. Once done, the favour SHALL never be taken or paid again in that run, by any player. Ramón's favour (`ramon_la_nasa`) SHALL ask for 2 driftwood held by the talking player and pay 1 lobster and 2 rope; his first refusal line SHALL be "Con eso no arreglo ni una jaula de grillos." Solo: one player does the whole favour alone, and the reef's own beach holds the driftwood. Co-op: any one player does it, once, for the party.

#### Scenario: Solo, the favour
- GIVEN a 1-player offline run on island 3 whose player has met Ramón and holds 3 driftwood
- WHEN the player completes the hold
- THEN the prompt had read "[E] Darle la madera a Ramón", the player holds 1 driftwood, 1 lobster and 2 more rope, the favour is done and the flag `ramon_la_nasa_done` is set

#### Scenario: Solo, refused
- GIVEN a 1-player offline run whose player has met Ramón and holds 1 driftwood
- WHEN the player talks
- THEN the closing line is "Con eso no arreglo ni una jaula de grillos." and the inventory is unchanged

#### Scenario: Solo, once
- GIVEN the favour done in a 1-player offline run
- WHEN the player brings 2 more driftwood and talks
- THEN nothing is taken or paid and the closing line comes from `ramon_la_nasa_after`

#### Scenario: Solo, he asks first
- GIVEN a 1-player offline run whose player holds 3 driftwood and has not met Ramón
- WHEN the player talks
- THEN the intro plays and the player still holds 3 driftwood

#### Scenario: Shared in co-op
- GIVEN a host and a client on island 3 (with 1 player the favour is that player's)
- WHEN the client's player does the favour and then the host's player, holding 2 driftwood, meets Ramón and talks again
- THEN the host took the client's wood and paid the client, both peers know the favour is done, the host's player hears `ramon_la_nasa_met_after` and keeps the wood
