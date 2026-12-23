## ADDED Requirements

### Requirement: The clerk, the seller and their things
The clerk, the seller and the customer SHALL be drawn as the game's people are (`docs/ART_RULES.md`), from the parts there are and one new cap if none serves: the clerk in shirt sleeves with a folder, the same man at every window with another cap at each, three in all; the seller with his hat and his hand on the raft's edge; the customer with an empty bag. The beach umbrella is one drawing for the three of them, two tiles wide over a pole that a player walks around, and it hides nobody who stands or lies under it. A window is a folding wooden frame with a counter and its number, one tile wide, that a player walks around; the raft's chain and its paper seal lie over the raft as it is drawn, whatever its fittings, and go when it is let go. None carries a real badge, flag, brand or name, and no letter is drawn that would need translating. They SHALL not cover the raft's prompt, its box or its stove. Drawing only: the same with 1 player, and nothing of the simulation reads it.

#### Scenario: Solo at the second window
- **GIVEN** one offline player at window one when the clerk arrives from window three
- **WHEN** the screen is captured at 640×360
- **THEN** his cap is not the one he wore at the first, and his words, the prompt and the window do not cover one another

#### Scenario: Solo under the umbrella
- **GIVEN** one offline player who lies under the umbrella to wait
- **WHEN** the screen is captured at 640×360
- **THEN** the player, the clerk and the raft's prompt can all be seen
