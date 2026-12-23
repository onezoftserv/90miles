## ADDED Requirements

### Requirement: The booby and the three gulls
The tenant of "The raft with a tenant" (`escape-routes`) SHALL be a booby of her own (`boba`), told apart from the one that rides with a raft at sea: she sits in the middle of the deck, asleep when nobody is within 6 tiles and awake when somebody is, honks at a press on the raft, and nothing but that card moves her: no noise, no squall, no night, no fire. She has no press of her own, is no target for anybody or anything, and is counted in no album, prize or list of what was seen: it is the same bird. Her egg is part of her drawing.

Her three gulls SHALL sit apart from any other gull of the island, on cells every peer works out alike, and laugh by day and by night so that they are found by ear. They steal as gulls do while they stay. The press that shoos a gull tells one off: it flies away for good and counts once. One that a blow kills counts too; one that flies off with stolen food has not been told. Those left SHALL go when she leaves the raft or when the party leaves the island. A gull that came by itself, or one called by a colony, never counts. The tuft of the galleguito's feathers keeps them from stealing and not from being told. With exactly 1 player, offline, the same.

#### Scenario: Solo, one that does not count
- **GIVEN** one offline player at the lighthouse, with its two gulls and the three of the card
- **WHEN** they shoo one of the garden's
- **THEN** the raft's prompt still says 0 of 3, and that gull comes back as it always did

#### Scenario: Solo, told and gone
- **GIVEN** one offline player who told off one of the three
- **WHEN** 60 s pass
- **THEN** it has not come back, and the prompt says 1 of 3

#### Scenario: Solo, a thief is not told
- **GIVEN** one offline player with a coconut, and one of the three that swoops and takes it
- **WHEN** it flies off with it
- **THEN** the prompt still says 0 of 3, it comes back to its cell, and it can be told off there

#### Scenario: Solo, she sits through it
- **GIVEN** the booby on the raft
- **WHEN** a player blows the conch horn beside her, and a shark is killed in the shallows
- **THEN** she has not moved
