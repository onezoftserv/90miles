## ADDED Requirements

### Requirement: The breakers
On a crossing that slides to one side ("The sea that slides" of `crossing`) the water on that side SHALL be drawn breaking, as `docs/v2/art/mas-letra-chiquita.md` shows, from 7 tiles off the line to the edge of the screen: ten rows of foam that come and go in place while the sea scrolls under them, each at its own moment, rising, curling, falling and left as lace, first at the end by the raft and then outward, in the foam's own colors, own work. It SHALL be plain where they begin, by day, at night and in rain: every row always has something at that end, and at night the foam is lighter by itself and has no circle of light, because that side is also where the raft hides from the cutter. They cover no rock, piece, swimmer, cutter nor its light, being drawn right over the sea and under all of it; no rock, piece or fin SHALL look like part of them. While the raft is in them water goes up at its hull on that side once a second, with the toll, and round a swimmer who is in them, beside the head and under the chin, never over the face. It is drawing only and each peer does it for itself, from the crossing's clock. With exactly 1 player, offline, the same.

#### Scenario: Solo, one look is enough
- **GIVEN** captures of a 1-player crossing by `corriente`, to each side, by day, at night and in a blow
- **WHEN** they are looked at without the row
- **THEN** in every one it can be told which side has the breakers and whether the raft is in them

#### Scenario: The water at the hull is the toll
- **GIVEN** a 1-player raft that the current has taken to within 1 tile of its limit
- **WHEN** the rider paddles back out of that tile
- **THEN** the water went up at the hull on that side with each knock, and stops with the last one
