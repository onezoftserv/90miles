## MODIFIED Requirements

### Requirement: Ánima
A player who is dead, or who waits alive on the next shore, in a run with at least one other player alive and in play MAY ask the host to do one of three things at a spot: point, warn, or nudge. The host SHALL answer only when the asker's player is dead or waits so (never one the coast guard rowed away), the spot is within 9 tiles of a living player in play, that act's cooldown (6 s, 20 s, 30 s) has run out for that player, and 2 s have passed since that player's last answered ask; the limits are data. An answered ask is shown on every peer; an unanswered one changes nothing and costs nothing.
- Point: every peer shows a faint mark at the spot for a short time.
- Warn: only when a hostile creature or a patrol is within 6 tiles of the spot, every peer shows a cold gust at the spot blowing from that threat. With no threat there the ask is not answered.
- Nudge: the nearest loose pick-up within 1.5 tiles of the spot that weighs 1 or less, is a stack of 3 or fewer, takes no hold and is not concealed moves 12 px toward the nearest living player in play, on every peer and for any later joiner. It never moves onto water or onto ground nobody walks on, and an item already at that player's feet does not move. The moved item keeps its uses and its freshness, and a set trap goes on counting its night.
Neither SHALL change anything else: no player's meters, inventory or position, no creature, no structure, no noise. Clients never decide any of it. Solo: with exactly 1 player a dead player's run is over; every ask is refused, nothing is sent and nothing changes.

#### Scenario: A dead player points
- **GIVEN** a host and a client whose player is dead, the host's player alive
- **WHEN** the client asks to point at a spot 1 tile from the host's player
- **THEN** both peers show the mark at that spot, and the same ask 1 s later is not answered

#### Scenario: A warning is never false
- **GIVEN** a dead player and no threat within 6 tiles of the spot they look at
- **WHEN** they ask to warn
- **THEN** nothing is shown and their warning is still ready; with a raid crab 4 tiles from the spot, the gust is shown and the cooldown starts

#### Scenario: A nudge brings a coconut a little closer
- **GIVEN** a coconut lying 3 tiles east of the only living player
- **WHEN** a dead teammate asks to nudge at the coconut
- **THEN** one coconut lies 12 px nearer that player, on every peer, and nothing else changed

#### Scenario: A nudge cannot move what is heavy or put anything in the water
- **GIVEN** a piece of driftwood, or a coconut whose way toward the living player is water
- **WHEN** a dead teammate asks to nudge it
- **THEN** it stays where it is and the nudge is still ready

#### Scenario: The living cannot ask
- **GIVEN** a living client
- **WHEN** it asks to point
- **THEN** nothing is shown on any peer

#### Scenario: Solo, nothing changes
- **GIVEN** one offline player who has died
- **WHEN** any of the three is asked
- **THEN** it is refused, no mark is shown and nothing was sent

#### Scenario: A nudged snare still catches
- **GIVEN** a set snare that has noted a crab during the night
- **WHEN** a dead teammate nudges it
- **THEN** it is still a set trap with the same night and the same visitors

#### Scenario: A nudge does not freshen food
- **GIVEN** a rotten raw crab lying on the ground
- **WHEN** a dead teammate nudges it
- **THEN** it lies 12 px nearer and is still rotten

#### Scenario: From the next shore
- **GIVEN** a client who has crossed and waits alive on the next shore, and the host's player still on the island
- **WHEN** the client asks to point at a spot 1 tile from the host's player
- **THEN** both peers show the mark, with the same cooldown as an ánima's

#### Scenario: Rowed away
- **GIVEN** a friend whom the coast guard rowed away
- **WHEN** they ask for any of the three
- **THEN** it is not answered
