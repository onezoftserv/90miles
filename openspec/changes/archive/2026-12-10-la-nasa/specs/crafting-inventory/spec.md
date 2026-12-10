# Spec Delta

## ADDED Requirements

### Requirement: Trap
The trap (`nasa.tres`) SHALL be a ground recipe: 2 driftwood and 1 rope, 8 s, on beach, dune, rock or shingle, offered while the rope is the item in the player's hand, with no bench. A player with a food item in hand SHALL bait an empty or robbed trap by interacting (1 s): one unit leaves the stack and lies in the trap as an ordinary food pick-up, which anything that steals food from the ground may take and which a lit fire's light protects as it does any food. A baited trap whose bait is gone SHALL become robbed at once. At the step from night to dawn, a trap whose bait lay in it for at least the tuning's 60 s of night SHALL lose the bait and hold the catch of the bait's row in the bait table (the row with no bait for a food without one): nothing by the row's odds, else a count between the row's two numbers, plus the tuning's extra when the bait was podrido. A player SHALL take the catch by interacting (2 s), what fits; a player may take the bait back before dawn. The host decides all of it; the trap's state, bait and catch SHALL reach every client. Solo: one offline player sets, baits and empties it alone.

#### Scenario: Solo sets and baits a trap on a reef
- **GIVEN** one offline player on a reef with no workbench, carrying 2 driftwood, with 1 rope in hand
- **WHEN** they hold interact 8 s on the beach, then interact with the trap with 2 raw fish in hand
- **THEN** a trap stands there, they carry 1 raw fish, no rope and no driftwood, and 1 raw fish lies in the trap as food on the ground

#### Scenario: Dawn brings the bait's catch
- **GIVEN** a trap baited with raw fish that lay there through 60 s of night
- **WHEN** dawn comes and the row's odds hold
- **THEN** the bait is gone and the trap holds 1 lobster, which the player takes with a 2 s hold

#### Scenario: A short night settles nothing
- **GIVEN** a trap baited 30 s before dawn
- **WHEN** dawn comes
- **THEN** the trap is still baited

#### Scenario: Thieves rob it
- **GIVEN** a baited trap at night
- **WHEN** a creature takes the bait from the ground
- **THEN** the trap is robbed, dawn brings nothing, and it can be baited again

#### Scenario: Rotten bait brings more
- **GIVEN** a trap baited with podrido raw fish through the night
- **WHEN** dawn comes and the row's odds hold
- **THEN** the trap holds 2 lobsters
