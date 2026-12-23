## ADDED Requirements

### Requirement: The goal row while somebody has the raft
While somebody has the island's raft, the goal row SHALL say so and in how many of the game's hours he leaves ("Retenida: 1/3 cuños, cierra en 5 h", "En venta: se cansa en 5 h"), rounded up: the one exception to the launch line of "Objective at launch and at sea" and to "Objective waits for the dark". A raft under the 50 its launch is warned at is still told to be mended first, and at sea the row is the crossing's. The libreta's answer about the ways off reads the same row, with the other ways it already lists under it. With exactly 1 player, offline, the same.

#### Scenario: Solo, chained
- **GIVEN** one offline player whose raft is at 75 of 100 and was chained 100 s ago, with one stamp
- **WHEN** the HUD is drawn, by day or by night
- **THEN** the row reads "Retenida: 1/3 cuños, cierra en 5 h", inside (152,32) to (380,42)

#### Scenario: Solo, chained and worn
- **GIVEN** the same player with the raft at 40
- **WHEN** the HUD is drawn
- **THEN** the row reads "Remienda la balsa: 40/100"

### Requirement: The seller's panel
A press at the seller SHALL open a panel of the HUD's window kit on that player's own screen: his name, his words for now with what is still owed in coconuts, and one row for each thing to do. To give, with how many of what they hold in hand, and that he gives no change when it is more than he is owed; and, while he has a question left, to prove whose it is, with what a wrong answer does. While he asks them, the question and its three answers stand there instead, with the seconds left. A row that cannot be done now is dimmed and says why when it is picked. The rows follow the price and the hand as they change. It is laid out and used as "The set-piece panel" is, in both sizes of letters, and on a phone with the same buttons as every list, but a pick leaves it open: it closes when the player closes it, on pause, more than 3 tiles from him, when they go down or leave, and when the raft is let go. Nothing in it changes the game but through the host. With exactly 1 player, offline, the same.

#### Scenario: Solo at the seller
- **GIVEN** one offline player with 2 ropes in hand
- **WHEN** they press at the seller
- **THEN** the panel says "4 cocos", and shows "Darle: Soga x2" and "Probarle que es tuya (si fallas, sube el precio)"

#### Scenario: Solo changes hands
- **GIVEN** the same player with the panel open
- **WHEN** they take 5 coconuts in hand
- **THEN** the first row reads "Darle: Coco x4"

#### Scenario: Large letters
- **GIVEN** the panel with the question and its three answers, with large letters, in either language
- **WHEN** it is drawn
- **THEN** no word is cut
