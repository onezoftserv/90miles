## MODIFIED Requirements

### Requirement: The HUD while watching
While a player watches a teammate, the HUD's bottom band SHALL read "Mirando a: <name>" with the keys that switch. The meters panel shows the watched teammate's meters. The inventory strip and the interact prompt are hidden, and quick chat still works. The notices SHALL still show, over the ánima's keys and never on them; what the item in the player's own hand would do SHALL not. When watching ends, the HUD shows the player's own meters again. The line's text is HUD text data. A dead player SHALL also read, above the ánima keys, whether they come back at the next landing or no more this run; 5 s after a teammate dies who can still come back, the living SHALL read that they do if the party reaches the next island; and at that landing everyone SHALL read who is back. Solo never shows any of these lines.

#### Scenario: The line and the meters
- **GIVEN** Yuni is dead and watches Papo, whose thirst is 30
- **WHEN** Yuni looks at the HUD
- **THEN** the bottom band reads "Mirando a: Papo" with the switch keys, the thirst bar reads 30, and Yuni's inventory strip is hidden

#### Scenario: Quick chat from the dead
- **GIVEN** Yuni is dead and watches Papo
- **WHEN** Yuni picks a quick-chat phrase
- **THEN** the phrase is said, as it is for a living player

#### Scenario: Back to the own HUD
- **GIVEN** a 2-player run where Yuni waits on the shore and watches Papo
- **WHEN** the party lands on the next island
- **THEN** Yuni's meters panel shows Yuni's meters, the strip shows again and the "Mirando a:" line hides

#### Scenario: Whether you come back
- **GIVEN** Yuni is dead, has not come back this run, and the island leads to another
- **WHEN** Yuni looks at the HUD
- **THEN** it reads "Vuelves en la próxima isla.", and after a second death or on the last island "Ya no vuelves en este viaje."

#### Scenario: What the party is told
- **GIVEN** Yuni is dead and watches Papo
- **WHEN** the crabs are on their way and Papo reads "¡Ahí vienen los cangrejos!"
- **THEN** Yuni reads it too, above the window with the ánima's keys

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** that player leaves the island
- **THEN** the notices go with the inventory strip, as they always did

### Requirement: Ánima keys
While the local player is dead and watches a living teammate in co-op, the HUD SHALL show one hint line above the watching line naming three keys (interact: Señalar, use: Avisar, give: Arrimar) for the device in use, each drawn as a key cap, and pressing one SHALL ask the host to do it at the spot the player looks at: the mouse's place in the world on a keyboard, the walk stick's lean from the watched teammate on a gamepad, kept within reach of that teammate. The local player sees a faint cursor at that spot; nobody else does. A player who only waits on the shore has no such keys. The hint line, and the line over it that says whether they come back, SHALL stand together in one window as wide as the longer of them, apart from the watching line, inside the screen in both languages, and marks of the world keep off it. Solo: the HUD has no ánima keys, hint or cursor.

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
- **THEN** both stand in one window that does not touch the watching line, and each key is a key cap
