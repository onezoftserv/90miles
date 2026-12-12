## ADDED Requirements

### Requirement: Raft fittings and the sail are drawn as themselves
Each fitting shown on a raft, beached or at sea, SHALL be drawn from its own frame of the raft fittings sheet (the toldo's tarp, the defensas' fenders, the clavazón's planks, the float drum and the stuffed tube), never from the icon of the item it is made from; a fender on the deck's right half is drawn mirrored. The tarp sail SHALL be drawn from a frame of the sail sheet for its state: set, furled or ripped, and nothing when the vessel has no sail or has sunk. Drawing never changes the raft, the crossing or the sail, and the same holds with exactly 1 player, offline.

#### Scenario: A raft fitted for the crossing
- **GIVEN** a beached raft with the toldo, the defensas, the clavazón, the drum and the stuffed tube
- **WHEN** it is drawn
- **THEN** it shows seven frames of the fittings sheet, the right fender mirrored, and no item icon

#### Scenario: The sail through a squall
- **GIVEN** a raft at sea with the tarp sail
- **WHEN** the sail is set, then furled, then ripped
- **THEN** the mast draws `set`, `furled` and `ripped` in turn

#### Scenario: A solo crossing under sail
- **GIVEN** a single offline player on a raft with the toldo, the defensas and the tarp sail
- **WHEN** the crossing is drawn and the sail is furled
- **THEN** the deck shows the tarp and two fenders, the mast draws the furled sail, and the sail, the integrity and the fittings are unchanged by drawing

### Requirement: The title screen shows a raft
The title screen SHALL show a raft silhouette under its sail on the sea, clear of the menu and the description panel and never taking a click, swapping between two frames of the raft on the swell. Swapping frames on one title screen never changes another's.

#### Scenario: The raft bobs
- **GIVEN** the title screen
- **WHEN** its raft shows frame 0 and then frame 1
- **THEN** its texture window moves from the first frame to the second and the image changes, while a second title screen still shows frame 0
