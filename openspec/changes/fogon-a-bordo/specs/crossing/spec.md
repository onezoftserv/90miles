# Spec Delta

## ADDED Requirements

### Requirement: The fogón goes to sea
A raft fitted with the fogón SHALL carry its stove onto the crossing's deck as it was on the beach when the route started: lit or cold, with its burn time left, and with the pot and its raw stew. A launch SHALL NOT spill the pot. A lit stove SHALL keep burning at sea until its burn time runs out. A broken raft SHALL take the stove and the pot down. The same holds with exactly 1 player.

#### Scenario: The burn keeps counting
- **GIVEN** a 1-player raft crossing whose stove came aboard with 3 s of burn left
- **WHEN** 3.5 s pass
- **THEN** the stove is out and the stew is still in the pot

#### Scenario: Only the fogón fitting brings a stove
- **GIVEN** a 1-player raft crossing with no fogón fitting
- **WHEN** it starts
- **THEN** its deck has no stove point

### Requirement: Eating from the pot at sea
A rider aboard and untied SHALL be able to hold interact at the stove's point to eat one portion from the pot. The first portion SHALL cook the stew into the dish the pot's table gives, and SHALL need the stove lit. The other portions SHALL stay in the pot for any rider aboard. A portion SHALL give the dish's food plus the tuning's morale (none for the bad dish). No inventory SHALL change: this is the one exception to "Items still cannot be used at sea" (docs/GAME_DESIGN.md §8).

#### Scenario: A lone player eats at sea
- **GIVEN** exactly one player, offline, on a raft crossing fitted with the fogón, its stove lit with 2 raw fish in the pot
- **WHEN** the player, aboard and untied, holds interact at the stove for 1 s
- **THEN** the stew is cooked into 2 portions, the player eats one (hunger and morale rise), one waits in the pot, and the player's inventory is unchanged

#### Scenario: A tied rider does not eat
- **GIVEN** a 1-player raft crossing with the stove lit and a stew, the rider tied down
- **WHEN** the rider's options are read
- **THEN** the stove offers them nothing

### Requirement: The squall douses the fogón
The squall's hit SHALL put the stove out. The pot SHALL keep its contents, and the stove SHALL NOT be relit at sea. The same holds with exactly 1 player.

#### Scenario: The squall douses the stove
- **GIVEN** a 1-player raft crossing with the stove lit and a raw stew in the pot
- **WHEN** the squall hits
- **THEN** the stove is out, the stew is still in the pot, and no portion can be eaten

### Requirement: The fogón at sea on every peer
Every peer SHALL see the stove lit or out, the pot's stew and the portions left. The host SHALL resolve a client's hold at the stove.

#### Scenario: A client eats from the host's pot
- **GIVEN** a host and a client on a raft crossing fitted with the fogón, its stove lit with a raw stew
- **WHEN** the client's rider holds interact at the stove
- **THEN** the host feeds that rider, and the client shows the stove, the portion left and the douse that follows

### Requirement: The fogón lands with the raft
On landing, the beached raft's stove SHALL take back what its crossing left: lit with its burn time left or cold, the pot with its raw stew, and the portions of a stew cooked at sea laid as the dish beside the stove. If no raft comes ashore, it SHALL be lost.

#### Scenario: A lone player lands with the stove burning
- **GIVEN** exactly one player, offline, who lights the sandbar raft's fogón, sets the pot with 2 raw fish, launches and eats one portion at sea
- **WHEN** the crossing ends intact at the coast cay
- **THEN** the beached raft's stove is still lit with less burn time left, the pot is on it, and the remaining portion lies by it

#### Scenario: A stew nobody ate lands raw
- **GIVEN** exactly one player, offline, launching with a lit fogón and 2 raw fish in its pot
- **WHEN** the crossing ends intact without anyone eating
- **THEN** the pot on the beached raft's stove holds the 2 raw fish and can be cooked there

## MODIFIED Requirements

### Requirement: Which job a press takes
When a rider's press could reach more than one crossing point, it SHALL go, in this order, to a fin to shoo, a swimmer to pull, flotsam to take, a leak to plug, the fogón's stove (fogon-a-bordo), then a paddle, the lashing or a climb point, and on a tie to the nearest. The stove SHALL yield to an open leak within reach. A perched creature's shoo stays below all of them. The same holds with exactly 1 player.

#### Scenario: Solo at the edge with the fin coming
- **GIVEN** a 1-player raft crossing whose player stands at the west edge, within reach of the west paddle and of a fin circling the west side
- **WHEN** the player holds interact for 1 s
- **THEN** the shark is shooed and the raft has not moved

#### Scenario: Solo plugs before paddling
- **GIVEN** a 1-player raft crossing whose player stands at the east edge, within reach of the east paddle and of an open leak
- **WHEN** the player holds interact for 2 s
- **THEN** the leak is plugged and the raft has not moved

#### Scenario: Solo plugs before eating
- **GIVEN** a 1-player raft crossing fitted with the fogón whose player stands at the lit stove with a stew, an open leak within reach
- **WHEN** the player presses interact
- **THEN** the press goes to the leak, and once it is plugged the press goes to the stove
