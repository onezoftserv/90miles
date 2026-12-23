## ADDED Requirements

### Requirement: What a heading says of the island
`avioneta` and `visita` speak of the island a heading leads to, and not of the sea. In a run whose forks have a small print, the island behind a heading with `avioneta` SHALL have the patrol plane ("The patrol plane" of `island-generation`), and the one behind a heading with `visita` both somebody else's fire and the patrol's dinghy ("Someone else's signal fire", "The patrol dinghy"): for certain, whatever the three pieces' own dice say there, and however the party gets to it, also swimming or with the pod. Each then does what it always does, by its own rules and at its own time, and the patrol is given nothing that those rules do not give it. In a run that sells one of these three on any heading, that piece SHALL stand on no other island, the one behind the other heading of the same fork included: what was sold is never spent before one gets to it. In every other run their own dice hold as they always have, and also for a piece that is not on sale in this one.

A run SHALL sell each of the two on one heading at most. `visita` SHALL be only on a heading that leads to a mangrove, a reef or a rocky key, where a patrol lands, and never on one to the island where the number deals something for the raft ("Somebody has your raft" of `escape-routes`).

What has come once in a run does not come again. When the plane that was sold has flown, or the fire that was sold has been lit, and the party is sent back to an island before it, that heading SHALL read, wherever a print is read, that what was going to happen there already did, and the plane or the fire SHALL not come a second time. A print promises what will be there and not what one does about it: putting the fire out before anybody sees it, staying under a roof, landing at night or leaving early take nothing back from what was said. With exactly 1 player, offline, the same.

#### Scenario: Solo, the plane that was sold
- **GIVEN** one offline player who takes a heading with `avioneta` out of island 2, on a number whose own dice have no plane on island 3
- **WHEN** they land by day and stay in the open
- **THEN** the plane comes at its moment, sees them and drops its box, and the American cutter is on their next crossing

#### Scenario: Solo, landing at night
- **GIVEN** the same heading and a landing at night
- **WHEN** the player waits until it is day
- **THEN** the plane comes then, and if they leave before, it does not come on any other island of the run

#### Scenario: Solo, the fire and the boat
- **GIVEN** one offline player who lands on a reef by a heading with `visita`
- **WHEN** they do not touch the fire
- **THEN** it is lit on the far point between 30 and 90 s after the landing, the guard comes to look at it, and once every soldier is more than 10 tiles from the dinghy it can be taken

#### Scenario: Solo, the other road
- **GIVEN** a fork whose first heading has `avioneta` and whose second has `novedad`
- **WHEN** one offline player takes the second and goes on to island 6
- **THEN** no plane comes on any island of that run

#### Scenario: Solo, on what island each stands
- **GIVEN** 2,000 run numbers with a small print, and the islands behind both headings of each fork
- **WHEN** each is asked which of the three pieces it has
- **THEN** a piece on sale stands behind the heading that sells it and behind no other, no run sells one of the two twice, and a piece that a run does not sell stands where its own dice put it

#### Scenario: Solo, taken and brought back
- **GIVEN** one offline player who came to island 3 by `visita`, saw the fire lit, and was caught there
- **WHEN** they read the arrow on island 2 again
- **THEN** that heading reads "El cayo del arrecife, y allá ya pasó lo que iba a pasar.", and nothing is lit when they land there again

#### Scenario: Solo, by swimming
- **GIVEN** one offline player who swims to the island of a heading with `visita`
- **WHEN** they have been ashore for 90 s
- **THEN** the fire has been lit, as for whoever came by raft

## MODIFIED Requirements

### Requirement: The small print of a heading
In one run of two (data), by the run's number alone and never at number 0, the forks SHALL have a small print. In those runs each of the two islands offered at the forks of islands 2, 3 and 4 SHALL carry one of eleven: `veril`, `bajo`, `lancha`, `crucero`, `vecina`, `corriente`, `neblina`, `turbonada`, `novedad`, and two that speak of the island ahead, `avioneta` and `visita` ("What a heading says of the island"). Which SHALL come from the run's number, the stop and the offer alone, by the highest of one roll each, so everybody who plays that number reads the same and nothing is sent; the two of one fork are never alike. Leaving island 2, where the cutter already keeps watch and a neighbour may be due, only `bajo`, `crucero`, `corriente`, `novedad`, `avioneta` and `visita` SHALL be dealt; leaving islands 3 and 4, all but `corriente`. The headings SHALL be dealt in the order of the stops, and at each the first offer and then the second, so that one of the two about the island that an earlier heading of the run has is left out. The secret cay, the needle and a stop with one offer have none.

A print SHALL hold for every crossing that leaves that island for that island on a raft, a boat or the car, whatever its seats and its fittings; a swim, the pod, a board and the turtle have none, but for `avioneta` and `visita`, which hold however one gets there. What each does at sea is "The price of a heading" (`crossing`). It stays the same after a capture, a restart of an island and a run put down, but for the words of the two about the island once what they say has come.

Nobody SHALL pay one unread. On every peer whose player is on the island, the notice row SHALL show both prints on a page of its own after the fork's line, also to whoever joins or comes back while the fork is ahead; the arrow post's prompt SHALL have the print of the heading now; a turn SHALL be told with the print of the new one, for 6 s, and the pages not read yet SHALL go on after it; and as a crossing with a print opens, its riders' row SHALL say once where it goes and by which print. A player who has left the island SHALL read none of its pages at sea. The words are in `lines.md`. With exactly 1 player, offline, the same.

#### Scenario: Solo, one run of two
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** 49 to 51 of 100 have small print, at all three forks, and number 0 has none; no fork has two alike; in the runs that have it, of 100 headings leaving island 2 `bajo`, `crucero`, `corriente`, `novedad` and `avioneta` are each on 16 to 19 and `visita` on 10 to 12; and of 100 leaving islands 3 and 4 `visita` is on 2 to 5, `avioneta` on 5 to 8 and each of the other eight on 10 to 13

#### Scenario: Solo, landing on island 3
- **GIVEN** one offline player who lands on island 3 of a run whose fork ahead has `crucero` on the lighthouse and `veril` on the reef
- **WHEN** the fork's line has had its time
- **THEN** the row says "Letra chiquita, en balsa o bote: el cayo del faro, detrás del crucero. Más que recoger y más que esquivar. El cayo del arrecife, por el veril. Mucho más corto, dos tiburones más."

#### Scenario: Solo, turning the arrow
- **GIVEN** the same player at the post, the arrow on the lighthouse
- **WHEN** they look at it and hold it
- **THEN** its prompt read "(ahora: El cayo del faro, detrás del crucero. Más que recoger y más que esquivar.)", and the row says "Rumbo: El cayo del arrecife, por el veril. Mucho más corto, dos tiburones más."

#### Scenario: Solo, gone before the page
- **GIVEN** one offline player who launches the raft 4 s after landing, while the fork's line is on the row
- **WHEN** the crossing opens and runs
- **THEN** the row says once the heading they took with its print, and no page of the island is shown at sea

#### Scenario: Solo, after a capture
- **GIVEN** one offline player caught on the crossing out of island 3, who begins island 2 again
- **WHEN** they read its arrow, and the arrow of island 3 when they come back to it
- **THEN** all four prints are the ones they had

#### Scenario: Somebody comes in late
- **GIVEN** a party on island 3 whose fork has small print, two minutes ashore
- **WHEN** a player joins, or comes back after losing the connection
- **THEN** their row shows the fork's line and then both prints, as to somebody who has just landed
