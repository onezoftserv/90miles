# Spec Delta

## ADDED Requirements

### Requirement: Heavy loads
A heavy find (the 55-gallon drum, the truck battery, the outboard motor; the rows of `heavy_loads.tres`) SHALL never be in an inventory: it lies in the world and is carried in both hands. A standing player with free hands who presses interact on it takes hold and carries it for as long as interact stays held; letting go leaves it where it is. A lone carrier moves at the find's solo share of their own speed (drum 0.45, battery 0.35, motor 0.3) with the find trailing half a tile behind; when a second player takes hold, both move at the pair's share (1.0) of walking speed with the find between them; at most two carry one find, and a player carries one find at a time. A player carrying never runs and uses no item. A carrier who goes down, is captured, dies, leaves the island, steps into water or is more than 2 tiles from the find lets go, and the find never moves onto water. The host decides who carries and where the find is and tells every client; a client's own player is slowed on the client too, and a client's own change to its copy reaches no one. Solo alternative: one offline player moves every find alone at its solo share; nothing about a heavy find needs a second player.

#### Scenario: Solo rolls a drum
- **GIVEN** one offline player beside a drum, holding interact and run and walking east
- **WHEN** 2 s pass
- **THEN** they have moved 2 s of walking speed times 0.45, the drum is half a tile behind them, and using an item is refused; when they let go the drum stays and their hands and speed are free

#### Scenario: Two carry at walking speed
- **GIVEN** two players either side of a motor, both holding interact and walking east
- **WHEN** 2 s pass
- **THEN** both have moved 2 s of full walking speed with the motor between them; when one lets go, the other moves at 0.3

#### Scenario: Water drops it
- **GIVEN** one offline player rolling a drum toward the shallows
- **WHEN** they step into the water
- **THEN** they no longer carry it and the drum lies on land

### Requirement: Delivering a heavy find
A carried heavy find that comes within reach of an unfinished build site or raft job whose recipe still needs that item SHALL go into it as one unit, counted as its carrier's deposit, and be gone from the world on every peer. A raft job ended by a launch lays a heavy deposit back beside the raft instead of returning it to an inventory. The drum is the input of the raft fitting *Tanque de flote* (1 drum, 1 rope, 15 s), which adds 30 to the raft's maximum and integrity and rides with the raft. A heavy find left within 2 tiles of the built raft when a route starts rides with it, at most one per crossing, and lies beside the next island's raft site. Other systems ask the island's keeper for the finds near a point and use one up. One offline player does all of it alone.

#### Scenario: Solo lashes the drum under the raft
- **GIVEN** one offline player who opened the float drum's job on a built raft and put in the rope
- **WHEN** they roll a drum to the job and then work the job for 15 s
- **THEN** the drum went in when it came within reach, never through their inventory, and the raft's maximum is 130 with the fitting on it

#### Scenario: A launch lays it back
- **GIVEN** a float drum job holding a drum
- **WHEN** the job ends unfinished
- **THEN** a drum lies by the raft and nobody carries one in their inventory

#### Scenario: Cargo
- **GIVEN** a battery within 2 tiles of the built raft, a motor beside it and a drum far away, on island 3
- **WHEN** the route starts and the party lands on island 4
- **THEN** the battery alone is gone from island 3 and lies within a tile and a half of island 4's raft site
