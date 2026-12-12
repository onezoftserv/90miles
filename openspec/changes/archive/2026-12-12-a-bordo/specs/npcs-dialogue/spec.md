# Spec Delta

## ADDED Requirements

### Requirement: Companions drawn aboard
A companion that boarded a crossing SHALL be drawn on that crossing on every peer, a late joiner included, from the companion record the host sends (where it is and its route's riders). Nothing new is sent. It is drawn in its own composed look:
- seated on an intact shared deck (raft, car, boat, turtle, the mended launch), each in a seat of its own, clear of the riders' spots;
- in the water beside the riders, cut at the water line, on a swimmers' route, a board route or once the deck has broken.

Nothing is drawn for it once the crossing has ended. It works the same for one offline player.

#### Scenario: Solo, Papo on the launch
- **GIVEN** one offline player and Papo beside the mended launch
- **WHEN** the player sails it
- **THEN** Papo is drawn seated on the launch's deck for the whole crossing

#### Scenario: A client sees him aboard
- **GIVEN** a host and a client, both riders of a crossing that Papo boarded
- **WHEN** each peer draws the crossing
- **THEN** both draw Papo seated in the same seat on the deck

#### Scenario: The deck breaks
- **GIVEN** a companion seated on a raft's deck
- **WHEN** the raft breaks at sea
- **THEN** the companion is drawn swimming beside where the deck was

### Requirement: A companion's meters wait at sea
A companion's meters SHALL wait while it is aboard a crossing: its thirst, flask and health are the same when it lands as when it boarded, and nothing at sea hurts it. Solo the same.

#### Scenario: Solo, ten seconds at sea
- **GIVEN** one offline player who sailed the launch with Papo at thirst 70
- **WHEN** ten seconds of the crossing pass
- **THEN** Papo's thirst is still 70
