## ADDED Requirements

### Requirement: Whoever watches hears
- While a peer's own player watches a teammate (dead, or waiting on the shore), every sound that peer places around its player SHALL be placed around the watched teammate's body instead, and the beds, the tunes, the danger music and the sounds of a crossing SHALL be those of the place that teammate is in. As the player changes whom they watch, or comes back, the ears SHALL go along at once.
- A peer whose dead player walks as a crab SHALL hear placed sounds from where the crab is.
- What a peer tells of its own player alone (their meters, bag, hands, hat, prizes, and the eye over their head) SHALL stay with their own body.
- Whom a peer watches SHALL be this peer's own business: it adds no synced property or RPC and no rule reads it. With one offline player the ears are always their own, in death too.

#### Scenario: Solo, a death
- **GIVEN** one offline player
- **WHEN** they die
- **THEN** sounds are placed around their own body as before

#### Scenario: A friend goes on
- **GIVEN** a party of two, 60 tiles apart, one of them dead and watching the other
- **WHEN** a dog barks beside the living, and another beside the dead
- **THEN** the dead player hears the first from its side, and not the second

#### Scenario: Back on their feet
- **GIVEN** a dead player who watches a teammate
- **WHEN** they are brought back
- **THEN** they hear from their own body again
