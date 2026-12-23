## MODIFIED Requirements

### Requirement: El norte
On an island at ramp stage 1 or later (island 3, the first reef, and every island after it), the sea SHALL build with the party's stay there: the seconds with a raft on the beach that la-vigilancia counts (`CreatureWorld.stay_s`; the time it takes to build a raft does not count, a raft beached on landing counts from the landing; the waits the game itself asks for, for the dark and for the hurricane to pass, do not count). The norte level is the number of thresholds in the data (`norte_tuning.tres` `after_s`, rising: 120, 240 and 360 s) the stay has reached, from 0 (calm) to the number of thresholds; islands before the first reef never build. For a party of more than one, every threshold comes later by the data's `party_stretch` (0.5) of it for each player past the first, counted from the players alive when the island began (a death on the island does not bring the norte on sooner): four players' levels come at 300, 600 and 900 s. The host writes the level on the sky (`WorldSky.norte`) whenever it changes, and the sky's state carries it to clients under the optional key `norte` (a host state without it reads 0; one whose value is not an integer is refused). A new island, a restarted one included, starts at 0. Ashore only the grey sky reads it ("The norte's grey sky"): no meter, creature or patrol does. With exactly 1 player, offline, the same holds.

#### Scenario: Solo on a reef
- **GIVEN** one offline player on island 3 with a raft on the beach
- **WHEN** the stay reaches each threshold
- **THEN** the sky's norte level is 1, then 2, then 3

#### Scenario: Four players get longer
- **GIVEN** four players on island 4 with a raft on the beach
- **WHEN** the stay reaches 240 s, then 300 s, then 600 s
- **THEN** the norte level is 0 at 240 s, 1 at 300 s and 2 at 600 s

#### Scenario: Never on the coast
- **GIVEN** a solo player on the sandbar or the coast cay
- **WHEN** the stay passes every threshold
- **THEN** the norte level stays 0

#### Scenario: A client hears it
- **GIVEN** a host whose sky's norte level is 2
- **WHEN** a client applies the host's sky state
- **THEN** the client's sky reads level 2; a state without the key reads 0

#### Scenario: A new island is calm
- **GIVEN** a party that left island 4 at norte level 2
- **WHEN** island 5 begins
- **THEN** the level is 0

#### Scenario: Solo, after the hurricane
- **GIVEN** a solo player, offline, on the storm key with a tied raft
- **WHEN** the hurricane has passed and the trade wind comes in
- **THEN** the norte level is 0, the weather window reads "Brisa" and a raft launched now is rolled at the island's own stage
