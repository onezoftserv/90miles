## MODIFIED Requirements

### Requirement: Workbench
A workbench (a flat rock or a wreck table placed by the level) SHALL be a station and an interactable: a player within 1 tile can craft any known workbench recipe whose inputs and tools they carry, or, carrying any of its materials, place the site of any known build-site recipe whose output is a structure (inventory-hud "Choosing a recipe" refuses it at the list; the host lays any site it is asked for). Crafting sets the crafting state for the hunger drain while it runs, and stops if the player leaves the bench's reach.

#### Scenario: Solo workbench craft
- GIVEN one offline player at a workbench holding a workbench recipe's inputs
- WHEN they craft it and stay for its time
- THEN the output is in their inventory

#### Scenario: Solo places a fire site at the bench
- **GIVEN** one offline player within 1 tile of a workbench, carrying 1 driftwood, standing on a free land cell that is not the bench's
- **WHEN** they choose the fire recipe there
- **THEN** an empty fire site lies on the land cell under them, ready for deposits

#### Scenario: A station that is not a workbench
- **GIVEN** a client within 1 tile of the raft site
- **WHEN** it asks to place a fire site naming the raft site as the station
- **THEN** nothing is placed and nothing changes
