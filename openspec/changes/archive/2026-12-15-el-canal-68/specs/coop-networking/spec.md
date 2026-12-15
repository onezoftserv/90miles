## ADDED Requirements

### Requirement: A flag's line on every peer
When the host sets a run flag that has a line (content-data "Flag lines"), the host's player SHALL read it, and so SHALL every client that receives the flag as it is set (the run flag's own message; nothing more is sent). A joiner or a player back in the run who receives the run's whole set of flags SHALL read none of their lines. Solo: the one player reads it; nothing is sent.

#### Scenario: The client hears the radio
- **GIVEN** a host and a client, the client holding the VHF handset on island 5
- **WHEN** the client calls
- **THEN** both read the fisherman's answer once

#### Scenario: A joiner reads no old line
- **GIVEN** a run in which `pescador_radio` was set
- **WHEN** a client joins and receives the run's flags
- **THEN** it holds the flag and reads no line

### Requirement: The buoy's lamp and the fisherman on every peer
The buoy's lamp SHALL be the generator's fitting on every peer (coop-networking "The generator on every peer"): the host decides, every client in the run hears its state with the fuel left, and a joiner after its join state, with no line. The fisherman's beat SHALL reach every peer in the final crossing's plan, as every beat does, and each peer SHALL show his pages and the opening from the plan it holds. Solo: nothing is sent.

#### Scenario: A client lights the lamp
- **GIVEN** a host and a client on the buoy at night, the client holding a fuel jug in hand
- **WHEN** the client holds interact at the mast for 6 s
- **THEN** both see the lamp burning and its light, and the host has set `pescador_farol`

#### Scenario: The client's Strait has him
- **GIVEN** a host and a client on the final crossing of a run that met the fisherman
- **WHEN** the client receives the plan
- **THEN** the client's plan holds the fisherman's beat and no cutter beat
