## ADDED Requirements

### Requirement: The raft on its side
The raft for sale SHALL be drawn as `docs/v2/art/se-vende-balsa.md` shows: propped up on its short end against two sticks, two tiles wide and about two people high, so that what is under its deck faces whoever buys (the planks and the door, the drums, the four tubes, the lashings, a patch, weed and barnacles), the same drawing whatever is fitted on it, for the sign already says it. It is only a drawing: nothing that looks for the island's raft finds it, players walk around it, and it opens round whoever is behind it, as every tall picture does. It stands beside the man, a row lower than he where there is room, and on his own row where there is not. The sign is a board on a stick, on his other side, whose words are read by standing at it, as every sign's are; no letter is drawn on it, but a small raft with a sail and two coins. The clerk's chain hangs round the raft, with his lock and his seal, when he had it as it was left. By night the man has a lamp at his feet that shows the four of them and is drawing only. When it is sold he carries the sign off, folded over its stick. The same with 1 player, and nothing of the simulation reads it.

#### Scenario: Solo at the sign
- **GIVEN** one offline player beside the man, by day
- **WHEN** the screen is captured at 640×360
- **THEN** the man, the sign, the raft on its side and the prompt do not cover one another

#### Scenario: Solo at the sign by night
- **GIVEN** the same player beside the man at night, whose raft was left with the clerk
- **WHEN** the screen is captured at 640×360
- **THEN** the raft, its chain, the sign and the man are told apart by the light of his lamp
