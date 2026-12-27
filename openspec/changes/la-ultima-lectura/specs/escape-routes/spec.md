## ADDED Requirements

### Requirement: A way out is taught once
A found route's hint whose pages have all been on show for as long as it takes to read them SHALL NOT show again in the run, a cay the guard sends the party back to and a run kept for another day included; the libreta keeps it. To a player who has read that same hint whole in two earlier runs, one line SHALL name the way off in place of its pages: «Otra salida que ya conoces: %s. Lo que lleva 'tá en la libreta.» / "Another way off you already know: %s. What it takes is in the libreta." A hint a climb found (a lighthouse, a mast) follows the same two rules. Nor SHALL it show in the run once somebody has told it ("A way out waits its turn"), which is no reading of it. The same hint is the same route in the same words: four cays that tell of the dolphins alike count as one, and a hint that is reworded is new. What was read is kept with the lines this install's player was told (`Perfil.heard_lines`), nowhere else. Each peer's own screen; the same with exactly 1 player, offline.

#### Scenario: Solo, back on the same cay
- **GIVEN** exactly one offline player who has read the whole hint of the fisherman's boat and is caught by the guard
- **WHEN** they are back on that cay and the boat passes again
- **THEN** the notice row does not teach it again, and the libreta still has it

#### Scenario: Solo, covered before it was read
- **GIVEN** exactly one offline player whose hint left the row before its last page was read
- **WHEN** the same way off is found again
- **THEN** its hint shows whole

#### Scenario: Solo, from the tower
- **GIVEN** exactly one offline player who has read one way off's hint on the lighthouse's cay
- **WHEN** they climb the tower, which shows that one and another
- **THEN** the row says what lies ahead and tells of the other alone

#### Scenario: Solo, the third run
- **GIVEN** exactly one offline player who read the dolphins' hint whole in two earlier runs
- **WHEN** they find the pod
- **THEN** the row shows the one line with the route's name and none of the pages

### Requirement: A way out waits its turn
A route's hint SHALL NOT show while somebody is talking to the player: a page on show leaves the row as the talk opens, and a hint not yet read whole starts again after it. When whoever is talking is the one that way off is about (the row's carrier, `starter_npc_id`, or who tells of it, `told_by_npc_id`), the hint SHALL be dropped for the run, and the libreta keeps it. It SHALL be dropped too when its boat has gone, and with the island: once the player is away from it, or on another, what was left is not said and what is on show leaves the row. On the storm key every hint of something to gather or to wait for (the sail, the stranded launch, the almendrón, the board) SHALL wait until the hurricane has passed. The same with exactly 1 player, offline.

#### Scenario: Solo, Ramón tells it himself
- **GIVEN** exactly one offline player whose row begins to tell of La Esperanza II as they walk up to Ramón
- **WHEN** Ramón's talk opens
- **THEN** the hint leaves the row and does not come back, and the libreta has it

#### Scenario: Solo, somebody else is talking
- **GIVEN** exactly one offline player with a hint of two pages on show
- **WHEN** Papo talks to them
- **THEN** no page shows while he talks, and the hint is told whole once he is done

#### Scenario: Solo, putting to sea
- **GIVEN** exactly one offline player whose row shows the hint of the sail
- **WHEN** their raft leaves
- **THEN** the hint leaves the row, and the crossing's own lines have it

#### Scenario: Solo, the launch before the hurricane
- **GIVEN** exactly one offline player who finds the stranded launch on the storm key with the hurricane on its way
- **WHEN** the hurricane has passed
- **THEN** only then does the row speak of its parts

### Requirement: A hint says what to do, and names nobody unknown
A route's hint SHALL say what the way off asks for, and speak of the hour it shows as well as of the others: the dolphins' says that whoever has the strength to swim goes with them, and the fishing boat's says at noon what it takes at noon. It SHALL name nobody the player may not have met: the family's boat's says that a boat is loose off the house and to ask about it, and the deal is Rosita's to tell. Solo the same.

#### Scenario: Solo, the pod in sight
- **GIVEN** exactly one offline player who finds the pod as it passes
- **WHEN** they read its hint
- **THEN** it says that they can go with them, and what for

#### Scenario: Solo, the fisherman at noon
- **GIVEN** exactly one offline player on the sandbar with the fisherman's boat passing at noon
- **WHEN** the hint shows
- **THEN** its first page says that at noon he looks at nobody without a mirror, and its second what brings him at night

#### Scenario: Solo, landing on the storm key
- **GIVEN** exactly one offline player who has not met Rosita
- **WHEN** they find the family's boat
- **THEN** the notice names nobody and tells them to ask about the boat before the hurricane

## MODIFIED Requirements

### Requirement: Tying the family's boat down
A carrier whose route is tied against the hurricane (`RouteData.storm_tie`: the family's boat) SHALL take its care only while the island's hurricane is warned and more than 2 s from coming in, the same window as the raft's tie. A player beside it holds "Amarrar el bote" for 8 s, with nothing in hand needed and nothing spent, and it is tied: ready to ride, and the run flag `bote_familia_amarrado` (the route's id and `_amarrado`) is set, whose line every peer reads ("El bote de la familia 'tá amarrao. Cuando pase el ciclón, el dueño te saca de aquí."). Outside that window no tie is offered, and a hold that ends outside it on the host ties nothing. When the hurricane comes in, a carrier not tied SHALL be lost: gone for every peer, carrying nobody, and the run flag `bote_familia_perdido` is set, whose line every peer reads ("Llegó el ciclón, y lo primero que cogió fue el bote de la familia."); a tied one holds. The tie and the loss are the host's, and every client and a late joiner see them. With exactly 1 player, offline, the lone player ties it alone.

#### Scenario: Solo ties the boat down
- **GIVEN** exactly one offline player beside the family's boat, 30 s after landing on the storm key, with an empty bag
- **WHEN** they hold "Amarrar el bote" for 8 s
- **THEN** the boat is tied, their bag is as it was, `bote_familia_amarrado` is set and its line shows; when the hurricane comes in the boat is still there, and after it passes it takes riders

#### Scenario: An untied boat is lost
- **GIVEN** exactly one offline player on the storm key who never tied the boat
- **WHEN** the hurricane comes in
- **THEN** the boat is gone, `bote_familia_perdido` is set and its line shows, and after the storm its route carries nobody

#### Scenario: No tie once the storm is on it
- **GIVEN** the boat untied on a storm key whose hurricane comes in within 2 s
- **WHEN** a player holds at it
- **THEN** no tie is offered and nothing changes; after the hurricane has passed no tie is offered either

#### Scenario: A client ties the boat
- **GIVEN** a host and a client on the storm key, the hurricane warned
- **WHEN** the client's player holds "Amarrar el bote" for 8 s at the boat
- **THEN** the boat is tied on the host and the client, both read the flag's line, and a client that joins later sees it tied
