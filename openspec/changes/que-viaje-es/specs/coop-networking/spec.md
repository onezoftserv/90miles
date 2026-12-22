## ADDED Requirements

### Requirement: The host says what kind of trip it is
The host SHALL tell every player who joins, or comes back, the kind of the run, its date and its name, with the rest of the world's state. In a run that takes nothing in, the host SHALL pass over the keepsakes, practice, recipes, bought help and plants that a guest asks to bring, whatever the guest's copy believes, and SHALL still take whom they know and what they have heard. Each guest's own game SHALL count the run or not by the kind the host told. Two copies SHALL meet only when both know every kind of run the newer one can host. Alone there is nobody to tell and the rule is the host's own.

#### Scenario: A guest with a full bag of memories
- **GIVEN** a host's clave and a guest with two keepsakes chosen, 30 Pesca XP carried and nine plants known
- **WHEN** the guest's player appears on the sandbar
- **THEN** they hold no keepsake, Pesca is at their oficio's start, the plants stay unknown to the party, and nothing was taken from the guest's profile

#### Scenario: The guest's own book
- **GIVEN** the same guest
- **WHEN** the clave lands and the guest's summary shows
- **THEN** it says the trip does not count, and the guest's count of runs is what it was

#### Scenario: Joining half way
- **GIVEN** a party's daily on its third island
- **WHEN** a friend joins
- **THEN** their game knows it is a daily and of which date before their player can move

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** a run of any kind starts
- **THEN** no message is needed, and the kind is known before the first island is made
