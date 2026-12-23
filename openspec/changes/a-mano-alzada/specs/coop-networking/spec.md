## ADDED Requirements

### Requirement: The vote on every peer
The host alone SHALL open a vote, count the hands and turn the arrow. A client raises its hand by an RPC with the id of the heading, which the host checks: a vote is open, the sender's player can vote in it, and the heading is one of its two; anything else is dropped. On every change the host SHALL send the whole state: whose hands are up for which heading and the seconds left, and last how it ended. From that last one alone each peer says the minutes, names the heading on its row and writes its own libreta; nothing else is sent. Hands are sent by peer, never by who a player is.

A joiner SHALL be sent a vote only while it is open, and may vote. A player who drops out stops counting at once, hand and all, and may close the vote by it. Who lost the last vote of an earlier island, and who has called theirs on this one, SHALL be kept by the host for the player and not for the connection, so whoever comes back has the same turn to win; the first SHALL be kept with a run that is put down and given back to friends when it goes on, and an open vote SHALL not. With exactly 1 player offline nothing is sent.

#### Scenario: A client's hand
- **GIVEN** a host, two clients and an open vote
- **WHEN** a client raises its hand for the first heading and then moves it to the second
- **THEN** the three screens show one hand of that client, on the second

#### Scenario: A drop closes it
- **GIVEN** a vote among three where the host and one client have raised their hands, one each way
- **WHEN** the other client's connection is lost
- **THEN** the vote closes as a tie of two hands

#### Scenario: The only hand drops out
- **GIVEN** a vote among three in which only the client who called it has a hand up
- **WHEN** that client's connection is lost
- **THEN** the card closes, the arrow stays, nobody lost, and the client may call another when it comes back

#### Scenario: Somebody joins in the middle
- **GIVEN** an open vote with 9 s left
- **WHEN** a player joins the run
- **THEN** their card shows the hands that are up and at most 9 s, and they can raise theirs

#### Scenario: Somebody joins just after
- **GIVEN** a vote that closed a moment ago
- **WHEN** a player joins the run
- **THEN** they see the arrow as it was decided, and no card nor minutes

#### Scenario: A hand from nowhere
- **GIVEN** no vote open, or a player who has swum off
- **WHEN** their client sends a raised hand
- **THEN** nothing changes

#### Scenario: Taken in the middle
- **GIVEN** an open vote on island 3
- **WHEN** the whole party is captured and set down on another island
- **THEN** the card is gone, and that island's arrow is as it would have been

#### Scenario: The turn to win, kept
- **GIVEN** a party of two whose client lost the last vote on island 2, in a run put down on island 3 and gone on with
- **WHEN** they tie on that island's arrow
- **THEN** the client's heading wins

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player who turns the arrow beside El amarillo
- **WHEN** it turns
- **THEN** nothing was sent to anyone
