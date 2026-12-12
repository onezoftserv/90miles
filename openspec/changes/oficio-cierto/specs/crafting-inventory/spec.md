## ADDED Requirements

### Requirement: A background's kit
Each background MAY name a kit in its data (`starting_items`: item id and count). When the run sets a player's background, the host SHALL put the kit into that player's inventory, unit by unit, as far as their bags and weight limit allow, and SHALL hand it once a run: a second choice, a rejoin and a resumed client hand nothing. The kits: Pescador 1 fishing line; Mecánico 1 pliers and 4 nails; Médico 2 aloe and 2 rags; Maestro 1 nautical charts; Músico 1 coconut maracas; Ex-militar 1 machete; El Recomendado nothing. Every kit item is one a player can also find or make, so no rule needs a kit. Solo: the offline host hands the one player their kit as the run starts. Co-op: each player's own kit, handed by the host, shows in that player's bag on their own peer.

#### Scenario: A solo Mecánico starts with his tools
- **GIVEN** one offline player whose install saved Mecánico
- **WHEN** the run starts
- **THEN** their bag holds 1 pliers and 4 nails and nothing else

#### Scenario: One kit a run
- **GIVEN** one offline Ex-militar who started with a machete
- **WHEN** they ask to be an Ex-militar again, then a Pescador
- **THEN** they still carry 1 machete, no fishing line, and are still an Ex-militar

#### Scenario: A client's kit
- **GIVEN** a host who is a Mecánico and a client who picked Médico in the lobby
- **WHEN** the run starts
- **THEN** the host holds 2 aloe and 2 rags in the client's bag, the client sees them in its own, and the host's bag holds the pliers and nails and no aloe

#### Scenario: A client that comes back
- **GIVEN** a client Ex-militar in a run who carries his machete
- **WHEN** the client drops and comes back on a new connection
- **THEN** it takes its body over and still carries exactly 1 machete
