## MODIFIED Requirements

### Requirement: The raft's prompt shows its state
A built raft's launch prompt SHALL add a line with its integrity and maximum as this peer has them ("Balsa 90/120"), then, when it has fittings, their Spanish names in fitted order, whole, on two lines at most; names that do not fit become a count ("+4"). The raft's list shows the same lines at its head. Below half its maximum it adds the raft's warning line, which never refuses a launch. Solo the same.

#### Scenario: Solo at a worn raft
- **GIVEN** a solo player beside the coast cay's beached raft at 48 of 100 with no fittings
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa", its lines read "Balsa 48/100" and the raft's warning line, and holding E for 1 s still launches the raft

#### Scenario: A fitted raft
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón and a toldo
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Toldo", and no warning line shows

#### Scenario: Four fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo and the tarp sail
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120", "Clavazón · Defensas · Toldo" and "Vela de lona"

#### Scenario: Nine fittings end on a count
- **GIVEN** the same raft with all nine fittings, the locker first
- **WHEN** the HUD is drawn or the raft's list opens
- **THEN** the fittings read "Cajón · Clavazón · Defensas" and "Farol · Fogón de lata · +4"

## ADDED Requirements

### Requirement: Rows stay put under the pointer
The crafting list and the raft's list SHALL leave room below their rows for the most detail lines any recipe they list has, whichever row is highlighted, so moving the highlight (by the pointer, the keys or the wheel) never moves a row that is on show; a highlight on a row out of the panel still scrolls it into view. Solo the same.

#### Scenario: Pointing at a longer recipe
- **GIVEN** a solo player at the hut's workbench, with one listed recipe that has five detail lines and the rest fewer
- **WHEN** the pointer moves onto each row on show, bottom first
- **THEN** each row it points at is highlighted and stays under the pointer, no row moves, and with the long recipe highlighted all five of its lines show
