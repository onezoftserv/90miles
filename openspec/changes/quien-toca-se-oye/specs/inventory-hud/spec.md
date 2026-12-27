## MODIFIED Requirements

### Requirement: What a press put in is said
When a player's press on a build site or a raft's job, or their choice in the raft's list, puts materials in, that player's notice row SHALL say what went in, in the recipe's order, with the sound of a thing set down: "Pusiste: Madera de la costa x4, Cámara x1, Soga x3". A heavy find that goes in from their hands is said in the same words. When a heavy find is among what went in, its weight is heard in place of a thing set down (audio "A heavy find goes in with its weight"). In co-op the host tells only the player who pressed. Solo the same.

#### Scenario: Solo, at the raft's site
- **GIVEN** one offline player with 4 driftwood, 1 inner tube and 1 rope at the raft's empty site
- **WHEN** they press interact
- **THEN** the row reads "Pusiste: Madera de la costa x4, Cámara x1, Soga x1" ("Put in: Driftwood x4, Inner tube x1, Rope x1") and a thing set down is heard

#### Scenario: Solo, too much for one row
- **GIVEN** a press that puts in more kinds than the notice row can hold at the letters' size in use
- **WHEN** the line is drawn
- **THEN** it takes the short names of the objective row, and if that is still too long ends "y 2 más" ("and 2 more"), inside the row

#### Scenario: Only who pressed
- **GIVEN** a host and two clients at a raft's mend, the first client with a rope
- **WHEN** the first client presses
- **THEN** its row says the rope went in, and the host's and the other client's rows say nothing

#### Scenario: Solo, a motor and its ropes
- **GIVEN** one offline player with 2 ropes at the raft's motor job, and a wreck motor lying by the raft
- **WHEN** they press interact
- **THEN** the row says that the motor and the ropes went in, and `heavy_drop` is heard once with no `put_down`
