## MODIFIED Requirements

### Requirement: The raid is announced
Every player SHALL be warned before a raid crab can bite. While a wave stands at its nest, each peer's HUD notice row reads the tuning's warning line, in the way that peer's player has read least of at least four ("¡Ahí vienen los cangrejos!" the first), every one of which names the crabs; it is the same for the whole warning and returns after any refusal shown over it, and the tuning's sound plays once as the warning starts; when the wave leaves, the raid line, which says where to run, shows for 4 s to every living player, and the sound plays once more for all. The text carries all the information; the sound alone carries none. The warning is read from the raid crabs' synced state, so it needs no message of its own and a late joiner sees it. During the warning no raid crab moves or bites. With exactly 1 player, offline, the lone player's own HUD shows it.

#### Scenario: Solo warning precedes the wave by its lead
- **GIVEN** a 1-player island at ramp stage 1 whose warning has just started
- **WHEN** 20.8 s pass, and then 0.5 s more
- **THEN** the 4 raid crabs have not moved and the player is unhurt at the first moment, and they have left the nest at the second

#### Scenario: Solo warning line
- **GIVEN** a 1-player island whose wave stands at the nest, and a profile that has read no warning
- **WHEN** the player's HUD is read
- **THEN** the notice row reads "¡Ahí vienen los cangrejos!", and reads it again after a refusal shown over it ends

#### Scenario: Solo, the next night
- **GIVEN** the same player, on whose second night another wave gathers
- **WHEN** the notice row is read
- **THEN** it announces the crabs in other words

#### Scenario: A client sees the warning and the crabs
- **GIVEN** a host and one client on an island at ramp stage 1, standing together at night
- **WHEN** the host's warning starts, and later its wave leaves
- **THEN** the client has the nest and 6 gathered raid crabs, its notice row reads the warning line and the cue has played once; then its crabs are no longer gathered, the row reads the raid line and the cue has played twice

#### Scenario: A friend who died looks on
- **GIVEN** a player who died and watches a friend on an island whose wave stands at the nest
- **WHEN** the wave leaves
- **THEN** their row has read that the crabs come, says nothing of where to run, and the sound plays

#### Scenario: Looking away and back
- **GIVEN** that same player, while the wave still stands at its nest
- **WHEN** they look at a friend at sea and then at the first one again
- **THEN** the row has the same words as before, and the sound does not play again for them
