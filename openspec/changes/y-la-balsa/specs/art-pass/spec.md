## ADDED Requirements

### Requirement: The clerk, the seller and their things
The clerk, the seller and the customer SHALL be drawn as the game's people are (`docs/ART_RULES.md`), and all of this as `docs/v2/art/y-la-balsa.md` shows: the clerk in shirt sleeves with a folder, bareheaded while he walks and waits, and at each window the same face under another cap, three new ones in all, which differ by shape and by lightness and not by colour alone; the seller with his hat and his hand on the raft's edge; the customer in a hat folded from a newspaper, holding out an empty bag. The beach umbrella is one drawing for the three of them, two tiles and a half wide over a pole that a player walks around: whoever is beside the pole or in front of it is seen whole, and the cloth opens round whoever is behind it, as every tall picture does. A window is a folding wooden frame with a counter and its number, that stands in one cell and that a player walks around: open while he attends it, shut with a small card on it while he does not, and open to the eye round a player behind it but never round him. The raft's chain and its paper seal lie over the raft as it is drawn, whatever its fittings, and go when it is let go. What the three of them say hangs over the hat of whoever says it, and over the number of the window or the cloth of the umbrella he is at; the prompt of a window lies under it, at the feet of whoever asks: neither covers the other, a face or a number. None carries a real badge, flag, brand or name, and no letter is drawn that would need translating. They SHALL not cover the raft's prompt, its box or its stove. Drawing only: the same with 1 player, and nothing of the simulation reads it.

#### Scenario: Solo at the second window
- **GIVEN** one offline player at window one when the clerk arrives from window three
- **WHEN** the screen is captured at 640×360
- **THEN** his cap is not the one he wore at the first, and from the top down his words, the window's number, his face, the player and the prompt do not cover one another

#### Scenario: Solo under the umbrella
- **GIVEN** one offline player who lies under the umbrella to wait
- **WHEN** the screen is captured at 640×360
- **THEN** the player, the clerk and the chained raft can all be seen, and when they go back to the raft nothing of his covers its prompt

#### Scenario: Solo behind a window
- **GIVEN** one offline player in the cell north of a window, and the clerk at another
- **WHEN** the screen is captured at 640×360
- **THEN** the window is see-through round the player, and the other window is whole in front of the clerk
