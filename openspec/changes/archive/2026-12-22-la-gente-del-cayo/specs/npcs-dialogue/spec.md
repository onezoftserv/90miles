## ADDED Requirements

### Requirement: A rolled chance
An NPC spawn rule marked `rolled` SHALL place its NPC only when a draw from the run seed, the NPC's id and the island's number falls under the rule's `chance`; the same run and island always give the same answer. A rule not marked places whenever it matches. Solo: the same.

#### Scenario: Half the runs
- **GIVEN** the rule of *La señora del cayo* with chance 0.5
- **WHEN** 400 run seeds are asked, each twice
- **THEN** about half place her, and each seed answers the same both times

### Requirement: La señora del cayo
On half the runs she SHALL stand by a palm on island 1. Her talk SHALL end with the stories the party has not told her yet, of three: the barrio, why they leave, who stays. Telling one gives the teller one cup of rain water and her answer, and hides it for the whole party for the run. With all three told she only chats. With exactly 1 player, offline, that player may tell all three.

#### Scenario: Solo, three stories
- **GIVEN** one offline player at her palm
- **WHEN** they tell the three stories
- **THEN** they hold three cups of rain water, none can be told again, and her next talk offers none

### Requirement: The people of the tour boat
On the mangrove key in its standard look, *Yamilé*, *Suset* and *El turista* SHALL stand near the sunk tour boat, on beach, hammock or the edge of the roots, each on their own cell; on the river mouth none does. Yamilé asks for one tarp and pays by showing the key (escape-routes "Someone who shows the ways out", ui-shell "Someone drew you the island"). The tourist asks for one coconut and pays every player of the session 12 Ánimo, once a run. Suset asks for nothing. Solo: the same favours with 1 player.

#### Scenario: Solo, one bar
- **GIVEN** one offline player who has met the tourist and carries two coconuts
- **WHEN** they talk to him twice
- **THEN** the first coconut buys 12 Ánimo and the second stays in the bag

#### Scenario: The river mouth
- **GIVEN** one offline player on the river mouth
- **WHEN** the island is loaded
- **THEN** none of the three stands on it
