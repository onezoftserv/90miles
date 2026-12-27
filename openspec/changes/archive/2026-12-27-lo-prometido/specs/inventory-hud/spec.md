## MODIFIED Requirements

### Requirement: The launch names who stays
A launch prompt SHALL add one line naming each friend (escape-routes "A launch that leaves a friend ashore") and then each companion who joined the party whom the launch would leave on the island. This covers a built raft's launch prompt and the prompt of a carrier ready to take riders. A companion stays when it stands beyond the route's boarding radius of the launch point, or when the vessel would have no room for it after the players who would ride and the companions before it (the boarding rule). The line comes from the HUD text file and fits one line of the prompt:
- one companion: "Papo se queda";
- two: "Papo y Dayana se quedan";
- more, or two whose names do not fit: "Se quedan 3 en tierra".

With nobody staying there is no line. Each peer works it out from the synced companion bodies and players. The line itself never refuses. With only companions staying the hold still launches; with a friend among them the first press only warns. Solo: only companions, and the hold launches.

#### Scenario: Solo, Papo far from the launch
- **GIVEN** one offline player at the wreck's mended launch, and Papo standing beyond its boarding radius
- **WHEN** the HUD is drawn
- **THEN** the launch prompt's lines include "Papo se queda"

#### Scenario: Solo, Papo beside the launch
- **GIVEN** one offline player and Papo, both at the mended launch
- **WHEN** the HUD is drawn
- **THEN** no stay line shows

#### Scenario: A client sees the warning
- **GIVEN** a host and a client, Papo following them far from the mended launch
- **WHEN** the client works out its launch prompt
- **THEN** it says "Papo se queda", as the host's does

### Requirement: Launch warning from a carried item
While the selected item's use starts a route, its line SHALL name who that launch would leave ashore: each friend on the island who would not ride (escape-routes "A launch that leaves a friend ashore"), however far they stand, then each companion the launch would leave, in the a-bordo stay line ("Papo se queda"). Nobody is named while whoever holds it could not leave themself (tired, bleeding). The line never refuses the use; with a friend among them the first press only warns. Solo, only companions can be named.

#### Scenario: A teammate without a board
- **GIVEN** a host holding a rigged board and a client beside them with none
- **WHEN** the host's item line is worked out
- **THEN** it names the client as staying

#### Scenario: Too tired to leave
- **GIVEN** a player at 99 energy with the binoculars in hand and a friend anywhere on the island
- **WHEN** the item line is worked out
- **THEN** it names nobody and says what the binoculars do
