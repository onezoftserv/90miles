## MODIFIED Requirements

### Requirement: Ramón's boat off the sandbar
The sandbar SHALL list one rolled row: `fishing_boat`, chance 0.3, carrier Ramón (`ramon`) (docs/ISLANDS.md: "signal the fishing boat (Ramón, 30%)"). When it rolls, the boat works as in "Signal a fishing boat", and the raft stays guaranteed. Solo alternative: none needed; one player lights the fire and hails alone. Its hint SHALL speak of every hour the boat shows, noon and its mirror too, though the first island holds none.

#### Scenario: About three runs in ten
- **GIVEN** 400 different island hashes for the sandbar
- **WHEN** each island's routes are listed
- **THEN** between 80 and 160 of them offer the fishing boat after the raft and binoculars-and-swim, and each lists the same routes when asked again

#### Scenario: Solo rides Ramón's boat to the coast cay
- **GIVEN** exactly one offline player in a run whose sandbar rolled the boat, beside its lamp in its hour with a lit fire one tile away, in an hour the boat stops
- **WHEN** the player hails it and the crossing runs
- **THEN** the route starts for that player alone, they land on the coast cay, and no boat is beached there

#### Scenario: Solo, Ramón at noon
- **GIVEN** exactly one offline player on a sandbar that rolled Ramón's boat, at 12:10, near the boat
- **WHEN** the boat shows
- **THEN** the route is found and its hint says that he passes at noon too and wants a mirror
