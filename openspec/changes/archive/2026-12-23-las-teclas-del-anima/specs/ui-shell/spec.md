## MODIFIED Requirements

### Requirement: Ánima keys
While the local player is dead and watches a living teammate in co-op, the HUD SHALL show one hint line above the watching line naming three keys (interact: Señalar, use: Avisar, give: Arrimar) for the device in use, each drawn as a key cap, and pressing one SHALL ask the host to do it at the spot the player looks at: the mouse's place in the world on a keyboard, the walk stick's lean from the watched teammate on a gamepad, kept within reach of that teammate. The local player sees a faint cursor at that spot; nobody else does. A player who only waits on the shore has no such keys. The hint line, and the line over it that says whether they come back, SHALL each stand on a dark plate as wide as its words, apart from each other and from the watching line, inside the screen in both languages, and marks of the world keep off them. Solo: the HUD has no ánima keys, hint or cursor.

#### Scenario: Dead and watching
- **GIVEN** a co-op player whose body died and who watches a teammate
- **WHEN** they press interact
- **THEN** one ask to point is sent, at a spot within reach of the watched teammate

#### Scenario: Alive, or solo
- **GIVEN** a living co-op player, or a solo player
- **WHEN** they press interact
- **THEN** no ask is sent and no hint line shows

#### Scenario: Read over the surf
- **GIVEN** a dead co-op player who watches a friend on a beach, in Spanish or in English
- **WHEN** the two lines show
- **THEN** each has its own plate, the plates touch neither each other nor the watching line, and each key is a key cap
