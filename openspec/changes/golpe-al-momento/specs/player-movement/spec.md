## ADDED Requirements

### Requirement: One's own swing shows at once
A client SHALL see and hear its own player's swing on the frame of the press, by the same rules the host has for who may swing, with what and how soon ("The attack button"), and only once, however late the host's word of it comes. A thrown weapon SHALL be drawn when the host says so, and so SHALL a swing at a ball pitched to the player ("Batting"), once and with the stick, and any swing while the player's steps do not reach the host. The harm, and the mark of it on the creature, SHALL be the host's. The host SHALL take a client's swing up to 0.15 s before the weapon's period has passed, and the next period SHALL end no sooner for it. The host's own player, and one player alone offline, SHALL swing as always: on the frame of the press and with no slack.

#### Scenario: A blow from another house
- **GIVEN** a client whose line takes 0.25 s there and back
- **WHEN** its player swings at a crab
- **THEN** their arm swings on that frame, the crab flashes 0.25 s later, and no second swing is drawn

#### Scenario: Two blows an uneven line brings together
- **GIVEN** a client who swings twice, a weapon's period apart, on a line that brings the second one 0.1 s sooner than the first
- **WHEN** both reach the host
- **THEN** both are swung, and a third one 0.1 s too soon is not

#### Scenario: The host stops for a moment
- **GIVEN** a client who presses attack as the host stops for 1.7 s
- **WHEN** the host goes on and its word of the swing comes
- **THEN** no second swing is drawn

#### Scenario: A ball thrown from another house
- **GIVEN** a client with the baseball in hand and a crab in its reach
- **WHEN** they press attack
- **THEN** the arm throws once, when the host's word comes, with the ball leaving the hand

#### Scenario: At bat from another house
- **GIVEN** a client with a stick in hand and a coconut a friend has pitched to them
- **WHEN** they press attack before it arrives
- **THEN** nothing is drawn at the press, and as the host tells how it went their stick is seen and heard once

#### Scenario: Aboard the raft
- **GIVEN** a client on a crossing, where the host refuses every swing
- **WHEN** they press attack
- **THEN** nothing is drawn, as for the host's own player

#### Scenario: Still recovering
- **GIVEN** a client who has just swung
- **WHEN** they press again 0.3 s later
- **THEN** nothing is drawn and nothing is asked of the host

#### Scenario: One player alone
- **GIVEN** a run with exactly one player
- **WHEN** they press attack
- **THEN** the swing is drawn once, on that frame
