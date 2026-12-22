## ADDED Requirements

### Requirement: Heads to win in Tu pinta
The hair row of "Tu pinta" SHALL offer, after the pack's eight hairs, the hairs and hats this install's profile has won, by name. A head not won SHALL never be named or counted; the window says only that some are won on the way, and not even that when the ones left are won by a secret item. Solo: the same.

#### Scenario: Solo, a hat won
- **GIVEN** an install that has won the yarey hat
- **WHEN** its player steps the hair row past the eighth hair
- **THEN** the row names the hat, the figure wears it, and the next step goes back to the first hair

#### Scenario: Only the secret one left
- **WHEN** every head but the red-band hat is won
- **THEN** the window says nothing of heads to win
