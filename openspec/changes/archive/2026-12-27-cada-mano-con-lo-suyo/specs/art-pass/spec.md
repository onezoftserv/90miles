## MODIFIED Requirements

### Requirement: Giving is seen
While a player holds the use of something on somebody else, or holds on to hand it over, every peer SHALL draw them turned to who it is for with the thing held out in their hand: on their feet with the arm out to one who stands, on a knee beside one who lies. The arm SHALL go out and back on a beat that starts with it stretched out, and the thing SHALL be drawn over whoever takes it, from the start of the hold until it ends or is let go. The giver's own peer SHALL draw it at once and tell the host in one short message; the host SHALL check that the thing and the person are there and within reach and tell the others, and it SHALL be over by itself when no hold can still last. The host tells of no two offers of one player in less than 0.15 s: one that comes sooner SHALL wait, and be told then if it has not been let go. Whoever walks off holds nothing out. What is handed to an animal goes at a press, and to a companion at the end of a short hold: once it is given every peer SHALL draw it held out to them for about half a second, on a knee beside an animal. So it is with the thing that a companion's favour takes, wherever in the bag it was. What an animal takes in its mouth to eat aside SHALL be drawn going to its mouth, and not in the hand. It SHALL be seen on every island of the run. It gives nothing and changes no time. With exactly 1 player there is no other player to give to, and what they hand to a companion or an animal is seen the same way, offline.

#### Scenario: Water for a friend
- **GIVEN** a host and a client standing together, the client bleeding and the host not
- **WHEN** the host holds the use of an aloe leaf beside them
- **THEN** both peers draw the host turned to the client with the arm out, the leaf in hand, until the wound is closed or the leaf is let go

#### Scenario: A friend on the ground
- **GIVEN** a host and a client, the client's player down with their head towards the host
- **WHEN** the host holds the use of a home-made serum on them
- **THEN** both peers draw the host on a knee, turned to them, with the bottle in sight over them, until they get up

#### Scenario: Let go
- **GIVEN** the same hold, half way
- **WHEN** the host lets go
- **THEN** both peers draw the host standing again, with empty hands

#### Scenario: Solo, food for a companion and for a dog
- **GIVEN** one offline player with a hungry companion and a stray dog beside them
- **WHEN** they hand food to one and then to the other
- **THEN** each time the player is drawn turned to them with the food held out for about half a second, on a knee for the dog

#### Scenario: On the next island
- **GIVEN** a host and a client who have landed on an island
- **WHEN** one of them gives the other something
- **THEN** it is seen on both peers as before

#### Scenario: Solo, what a favour asks for
- **GIVEN** one offline player whose companion Yunior asks for a solar charger, the charger in the bag and a machete in hand
- **WHEN** they give it to him
- **THEN** the player is drawn turned to him with the charger held out, and not the machete

#### Scenario: Solo, meat for a wild dog
- **GIVEN** one offline player with raw fish in hand beside one of the resort's wild dogs
- **WHEN** they give it the fish
- **THEN** the fish is drawn going to the dog's mouth, and the player's hands hold nothing out

#### Scenario: Let go and offered again
- **GIVEN** a client who holds something out to a friend, lets go and holds it out again within a tenth of a second
- **WHEN** a fifth of a second has gone by
- **THEN** every other peer draws the client with it held out
