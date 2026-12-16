## ADDED Requirements

### Requirement: Burying a companion
A living player who can act, on land and not captive, SHALL be able to hold interact at a companion's open grave for 2.5 s to dig a spadeful: one by hand, four with a tool that digs in hand (the shovel-oar), which loses one use. Each spadeful costs the digger 1.5 energy. The work SHALL stay in the ground between holds and add up whoever digs; at 12 the host SHALL lay the body in and close the grave: every living player within 5 tiles of it gains 15 Ánimo (never past their ceiling); a cross with an epitaph from the luto's epitaph pool stands on it with the cross aura, and reading it writes the cross's visit line as any cross does; the closed grave stays as a mound; a body that lay ashore is gone; the run gets the flag `set_piece:the_funeral:<companion id>_enterrado`; and every player on the island reads «<name> ya descansa bajo la arena.». Solo: a lone player digs it all and is the one within 5 tiles.

#### Scenario: Solo, by hand
- **GIVEN** one offline player with 60 energy and morale 40 at Marisol's open grave, nothing in hand
- **WHEN** they hold interact twelve times
- **THEN** the grave is closed, a cross stands on it, their energy is 42, their morale is 55 and they read «Marisol ya descansa bajo la arena.»

#### Scenario: Solo, with the shovel
- **GIVEN** the same player with the shovel-oar in hand
- **WHEN** they hold interact three times
- **THEN** the grave is closed, their energy is 55.5 and the shovel has three uses fewer

#### Scenario: The work stays
- **GIVEN** a grave with 5 spadefuls dug
- **WHEN** the digger walks away and comes back an hour later
- **THEN** it still holds 5, and seven more close it

#### Scenario: Standing by
- **GIVEN** two players 4 tiles from a grave as it closes and a third 7 tiles away
- **WHEN** the twelfth spadeful goes in
- **THEN** the two gain 15 Ánimo and the third does not

#### Scenario: A body ashore goes into its grave
- **GIVEN** Alfredo's body lying on the sand and his grave beside it
- **WHEN** the grave closes
- **THEN** his body is gone from the island

### Requirement: Leaving a companion unburied
An open grave SHALL cost the party 15 Ánimo once, whichever comes first. The gulls come 180 s of the island clock after the body came to the island, never at night (they wait for dawn): every living player on the island loses 15 and reads «Las gaviotas ya dan vueltas sobre <name>.», and they circle over the body until the grave is closed. A route that takes the last living players off the island while the grave is open and the gulls have not come costs every living player of the run 15, and each reads «<name> se quedó sin tumba allá atrás.». A capture that moves the party costs nothing. A grave closed after the gulls came still gives its 15. Solo: the one player carries it the same way.

#### Scenario: Solo, the gulls
- **GIVEN** one offline player with morale 50 and Marisol's body on the shore since 10:00, unburied
- **WHEN** the clock reaches 16:00
- **THEN** their morale is 35, the gulls circle over her and they read «Las gaviotas ya dan vueltas sobre Marisol.»

#### Scenario: Not at night
- **GIVEN** a body that came at 20:00 and is still unburied
- **WHEN** the clock reaches 02:00
- **THEN** no gulls came; at dawn they do

#### Scenario: Solo, sailing away
- **GIVEN** one offline player with morale 50 and an open grave whose gulls have not come
- **WHEN** they launch the raft and leave the island
- **THEN** their morale is 35 and they read «Marisol se quedó sin tumba allá atrás.»

#### Scenario: Once
- **GIVEN** a grave over which the gulls already circle
- **WHEN** the party sails away from it
- **THEN** nobody loses anything more
