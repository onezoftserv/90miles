# Spec Delta

## ADDED Requirements

### Requirement: The launch names who stays
A launch prompt SHALL add one line naming each companion who joined the party and whom the launch would leave on the island. This covers a built raft's launch prompt and the prompt of a carrier ready to take riders. A companion stays when it stands beyond the route's boarding radius of the launch point, or when the vessel would have no room for it after the players who would ride and the companions before it (the boarding rule). The line comes from the HUD text file and fits within 29 glyphs:
- one companion: "Papo se queda";
- two: "Papo y Dayana se quedan";
- more, or two whose names do not fit: "Se quedan 3 compañeros".

With nobody staying there is no line. Each peer works it out from the synced companion bodies and players. The line never refuses: the hold still launches. Solo the same.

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
