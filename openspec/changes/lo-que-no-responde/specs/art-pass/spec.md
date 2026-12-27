## MODIFIED Requirements

### Requirement: A broken vessel goes down in stages
A hull that a player sees break SHALL not be gone in a frame: the raft comes apart in two halves that go under from the break outward, a board snaps across, a boat and the car go down by one end, and La Vieja dives head first; the water boils where they went. Of a raft its planks and the sail's rag, of a board a plank and a rag, of a boat its planks come up and are carried astern; the car and the turtle leave nothing. While a raft can still be floated again, two tubes and a rag SHALL stay where it sank to say so (no wood: that is what it asks for), and when it is, it comes up out of the water in steps. The rules have already taken the deck away: no one can stand on, reach or take any of it. `CrossingWreck` tells when a hull broke and when the water closed over it (`broke_up`, `went_under`). One who comes later sees only what still floats. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player's raft breaks
- **GIVEN** one offline player on a raft with a sail, all it needs to be floated again still possible
- **WHEN** its integrity comes to 0
- **THEN** its two halves part and are under within 2 s, bubbles rise, planks and the sail's rag drift astern and go under, and two tubes and a rag stay

#### Scenario: Floated again
- **GIVEN** that wreck
- **WHEN** the player lashes it together again
- **THEN** what floated is gone and the raft comes up from under the water in steps to where it rides

#### Scenario: Coming to a wreck
- **GIVEN** a raft that broke before a player joined
- **WHEN** they first see it
- **THEN** two tubes and a rag float there and nothing goes down again
