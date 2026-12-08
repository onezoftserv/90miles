## ADDED Requirements

### Requirement: Reviving pays the reviver
When a player's use of an item stands a downed teammate up, the host SHALL add 15 morale (`revive_morale` in `party_tuning.tres`) to the player who used it, once, at the moment of the revive. The revived player stands as before, at 30 health with no other penalty and with their own morale unchanged by the revive. A use on a standing teammate, a free revive and a player standing themself up during a last stand pay nothing.

With exactly 1 player nobody can be revived by another, so this morale is never paid.

#### Scenario: A teammate revives
- **GIVEN** a player at morale 50 with a cup of rain water, beside a downed teammate at morale 40
- **WHEN** they use the cup on the teammate
- **THEN** the teammate stands at 30 health and morale 40, and the reviver's morale is 65

#### Scenario: The client sees it
- **GIVEN** a client whose player revives the host's downed player
- **WHEN** the host applies the use
- **THEN** the client's own morale reads 15 higher once the host's state arrives

#### Scenario: A drink for a standing teammate
- **GIVEN** a player at morale 50 beside a standing teammate
- **WHEN** they drink a cup, or use an item on the teammate that revives nobody
- **THEN** their morale is not raised by it

#### Scenario: Solo last stand
- **GIVEN** a 1-player run, offline, the player at morale 50 in a last stand with a cup of rain water
- **WHEN** they drink the cup
- **THEN** they stand at 30 health and their morale is still 50

### Requirement: Downed teammates drain morale
While a teammate is downed (not dead, and in play), every standing player of the run SHALL lose 4 morale a minute for each such teammate (`downed_teammate_morale_per_s` in `party_tuning.tres`), wherever they stand, on top of every other morale rule: with a teammate within 5 tiles the company's +2 a minute still counts. The drain ends when the teammate is revived or dies; a death then costs the −30 the "Morale" requirement already gives. A player who is downed, dead or in a last stand pays nothing. Only the host works it out, from the players of its own session.

With exactly 1 player health 0 is a last stand or death, never the downed state, and there is no teammate to count: the drain never applies.

#### Scenario: One teammate down
- **GIVEN** two players more than 5 tiles apart by day, one of them downed
- **WHEN** a minute passes
- **THEN** the standing player has lost 4 morale and the downed one none

#### Scenario: Two down
- **GIVEN** three players apart by day, two of them downed
- **WHEN** a minute passes
- **THEN** the standing player has lost 8 morale

#### Scenario: Staying beside them
- **GIVEN** a standing player within 5 tiles of their one downed teammate
- **WHEN** a minute passes
- **THEN** the standing player has lost 2 morale

#### Scenario: Revived
- **GIVEN** a standing player draining for one downed teammate
- **WHEN** the teammate is revived
- **THEN** the drain stops at once

#### Scenario: Host and client
- **GIVEN** a host whose player is downed and a client whose player stands
- **WHEN** time passes
- **THEN** the client's player loses morale 4 a minute faster than before on the host, and the client sees the host's value

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player at 0 health in a last stand
- **WHEN** the meters tick
- **THEN** no downed drain applies to anyone
