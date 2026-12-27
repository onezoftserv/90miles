## ADDED Requirements

### Requirement: The card of raised hands
While a vote is open ("A show of hands at the arrow" of `journey`), every player who can vote in it SHALL have a card at the top of their screen, under the goal row: a title with the seconds left; a row for each of the two headings, ↑ before the arrow's first and ↓ before its second, with its name and its small print as the arrow says them, and the raised hands, each in the color of the player it belongs to and with the mark of their place on its palm. The row that the arrow points at SHALL show it, and so SHALL the row with the player's own hand. Nothing else SHALL stop: whoever reads it can walk, fight and talk, and no window closes. The libreta's page and the note of a sign, a chest or a hunt SHALL wait while it is open, as the page and a sign's do for the cutter's warning.

↑ (the d-pad on a controller) SHALL raise the hand for the first heading and ↓ for the second, or move it there. While a list or a panel that uses those keys is open they stay the list's, and the card shows no keys. At the dominoes table the two keys raise the hand and nobody leaves the game by them. On a phone the rows themselves are touched. Whoever called the vote sees their hand up already. The card SHALL take six lines at most, with the longest names and prints, at both sizes of letters and in both languages, never cover the player, the notice row or a danger's word, and close with the vote. The dead and whoever sleeps see none; one who wakes while it is open has it. With exactly 1 player it never opens.

#### Scenario: Raised with a controller
- **GIVEN** a client with a controller in the middle of the reef, and a vote opened by the host for the second heading
- **WHEN** the client presses up on the d-pad
- **THEN** a hand of the client's color shows on the first row on both screens, and the client never stopped walking

#### Scenario: With the crafting list open
- **GIVEN** a player whose crafting list is open when a vote opens
- **WHEN** they press ↓
- **THEN** the list moves and no hand goes up, and once the list is closed the card shows its keys

#### Scenario: At the dominoes
- **GIVEN** two players at the dominoes table and a third who calls a vote
- **WHEN** one at the table presses ↓
- **THEN** their hand is up for the second heading and the game goes on

#### Scenario: On a phone
- **GIVEN** a player on a phone while a vote is open
- **WHEN** they touch the second row
- **THEN** their hand is up for the second heading

#### Scenario: Solo, no card
- **GIVEN** one offline player beside El amarillo
- **WHEN** they hold at the post
- **THEN** the arrow turns and no card opens
