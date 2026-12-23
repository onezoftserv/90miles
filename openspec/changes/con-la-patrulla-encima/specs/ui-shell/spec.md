## MODIFIED Requirements

### Requirement: Leaving a run for later
"Guardar y salir" SHALL ask first, saying where the run goes on and what is lost, with "Cancelar" focused. Confirming keeps the run and shows the title. While anybody alive in the run is at sea, caught or fallen, the menu SHALL say why not and ask nothing. Caught comes first, also for whoever the patrol has already taken off the island, then at sea, then fallen; at sea it adds that on land it can be done ("En alta mar no hay dónde parar. En tierra sí."). When the file can't be written the run SHALL go on and a notice say so.

#### Scenario: Solo leaves
- **GIVEN** a solo run, offline, with exactly 1 player on an island
- **WHEN** they pick "Guardar y salir" twice
- **THEN** the title shows with "Seguir el viaje" focused

#### Scenario: At sea
- **GIVEN** a solo player crossing on a raft
- **WHEN** they pick "Guardar y salir"
- **THEN** the menu says there is nowhere to stop on the open sea, that on land there is, and stays open

#### Scenario: A teammate down
- **GIVEN** a host with a client whose player lies downed
- **WHEN** the host picks "Guardar y salir"
- **THEN** the menu says somebody is down and stays open

#### Scenario: Solo, rowed away
- **GIVEN** exactly 1 offline player whom the patrol has caught and taken off the island
- **WHEN** they pick "Guardar y salir" while the captain talks
- **THEN** the menu says it can't be done with the patrol there, and nothing about the open sea
