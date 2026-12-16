## ADDED Requirements

### Requirement: The guard busy at someone else's fire
While the squad of a boat that docked for someone else's signal fire (island-generation "Someone else's signal fire": the boat raised its alert for that fire's smoke) is out, from the dock to the moment the dinghy is back aboard (rowing in, searching, rowing out), the guard SHALL watch the point and not the sea: no boat of the island sees a launch at a point more than 12 tiles (data) from the fire, by day or by night, whatever "Launch in view" says. A launch within 12 tiles of the fire is seen as that rule says. It holds whether the fire still burns or not once the boat has docked for it, and ends with the squad back aboard; a squad out for any other cause (another fire, a spot, a launch, a sweep, a flare) opens no such window. The launch prompt's warning, the objective row and the stay clock read the same rule. Every player on the island reads when it starts («La guardia viene a registrar la candela. Mientras buscan allá, nadie mira el mar.») and when it ends («La guardia volvió a la lancha: ya miran el mar otra vez.»). The soldiers ashore are not blinded: they see, chase and capture by their own rules, and the boat's own light and water rule are as they were. A fire still burning when the squad has gone is smoke again on the boat's next lap, as any fire is, and a new dock for it opens a new window. Solo: the lone player launches alone in the window by the same rule.

#### Scenario: Solo launch while they search the point
- **GIVEN** a 1-player run, offline, on the coast cay at 14:00 in calm weather, a built raft 40 tiles from the signal fire, and a patrol boat docked for the fire with its squad ashore
- **WHEN** the player asks to launch the raft
- **THEN** the launch is not seen and the raft route starts

#### Scenario: Too near the fire
- **GIVEN** the same run with the raft 8 tiles from the fire
- **WHEN** the player asks to launch
- **THEN** the launch is seen as "Launch in view" says

#### Scenario: The squad back aboard
- **GIVEN** the same run after the squad's dinghy is back aboard the boat
- **WHEN** the player asks to launch at 14:00
- **THEN** the launch is seen, and the player has read that the guard watches the sea again

#### Scenario: Another cause opens nothing
- **GIVEN** the same island with the signal fire burning and a boat docked for the player's own fire by the raft
- **WHEN** the player asks to launch 40 tiles from the signal fire
- **THEN** the launch is seen
