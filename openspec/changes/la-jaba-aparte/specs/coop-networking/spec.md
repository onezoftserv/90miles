## ADDED Requirements

### Requirement: The bag is sent when it changes
The host SHALL send what each player carries in a message apart from the rest of their state: 20 times a second while it changes and for 0.4 s after, and twice a second while it does not. A change SHALL go out at once. A player who joins SHALL have everybody's bag with their first state. With one player nothing is sent.

#### Scenario: Two friends walk
- **GIVEN** a client and a host whose bags have not changed for a second
- **WHEN** two more seconds pass
- **THEN** the client is told of its bag about four times, and of its place about forty

#### Scenario: A mango is picked up
- **GIVEN** three players whose bags have not changed for a while
- **WHEN** one of them picks up a mango
- **THEN** that player and the others see it in the bag without waiting for the next half second

#### Scenario: The packet with the mango is lost
- **GIVEN** a player who picks up a mango
- **WHEN** the first message that tells of it is lost
- **THEN** the next one, a twentieth of a second later, tells it again

#### Scenario: One player alone
- **GIVEN** a run with exactly one player
- **WHEN** they pick something up
- **THEN** it is in their bag on that same frame and nothing is sent
