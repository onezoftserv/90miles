## ADDED Requirements

### Requirement: Nails pried from the freighter
A standing POI whose data names what a tool pries out of it (the freighter's hull on the shipwreck reef: nails, two a pull, four pulls a stay, on the target kind `nail_plate`) SHALL have its plates stood on its cell as a fitting when the island is furnished, on every peer at the same path. With a tool in hand whose verb works that kind (the pliers' PRY_NAILS: a 4 s hold that wears the pliers one use), a player's completed hold gives them the pull's count of the item, or as much as fits in their bag, and the plates keep the rest. Once every pull's units are gone the plates are bare for the stay. With bare hands or any other tool the prompt says it takes pliers and a press does nothing. Bare, the prompt says no nails are left. The plates draw a rusted strip with nail heads by the share still in it; drawing never changes the simulation. The nails the galley lays are still laid. Solo: the one offline player pries the nails alone.

#### Scenario: Solo pries two nails
- **GIVEN** one offline player on the shipwreck reef beside the freighter's plates, pliers in hand
- **WHEN** they hold interact 4 s
- **THEN** two nails go into their bag, the pliers lose one use, six nails stay in the plates, and no message was sent

#### Scenario: Bare hands read what it takes
- **GIVEN** a player beside the plates with nothing in hand
- **WHEN** the prompt is shown and they press interact
- **THEN** the prompt reads that it takes pliers to pry the hull's plates, and nothing changes

#### Scenario: Four pulls strip it
- **GIVEN** a player with pliers in hand
- **WHEN** they complete four pulls and try a fifth
- **THEN** they hold eight nails, the prompt reads that no nails are left in the hull, and the fifth gives nothing
