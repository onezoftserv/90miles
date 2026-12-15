# Spec Delta

## ADDED Requirements

### Requirement: A fire of the island left behind is no smoke
When the party travels, a fire that burned on the island left behind SHALL be no smoke for the next island's patrol boats and no firelight for its creatures, from the first frame the next island steps, even while the old island's structures are still being freed. A fire on the island the party stands on SHALL be seen as before. With exactly 1 player, offline, a fire lit and then freed with its island is no smoke source.

#### Scenario: A lone player's fire freed with its island
- **GIVEN** one offline player whose lit fire is a smoke source and lights the creatures' world
- **WHEN** the fire, or what it stands on, is queued for deletion with the island
- **THEN** it is neither a smoke source nor a lit fire

#### Scenario: The next island's launch at the landing
- **GIVEN** a party that called Ramón's boat at night with a fire on the sandbar's shore
- **WHEN** they land on the coast cay and its launch takes its first look for smoke
- **THEN** it sees none, lands no squad on smoke, and the landing grace holds
