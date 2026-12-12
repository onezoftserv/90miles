## ADDED Requirements

### Requirement: El norte
On an island at ramp stage 1 or later (island 3, the first reef, and every island after it), the sea SHALL build with the party's stay there: the seconds with a raft on the beach that la-vigilancia counts (`CreatureWorld.stay_s`; the time it takes to build a raft does not count, a raft beached on landing counts from the landing). The norte level is the number of thresholds in the data (`norte_tuning.tres` `after_s`, rising) the stay has reached, from 0 (calm) to the number of thresholds; islands before the first reef never build. The host writes the level on the sky (`WorldSky.norte`) whenever it changes, and the sky's state carries it to clients under the optional key `norte` (a host state without it reads 0; one whose value is not an integer is refused). A new island, a restarted one included, starts at 0. The level changes nothing ashore: no meter, creature, patrol or structure reads it. With exactly 1 player, offline, the same holds.

#### Scenario: Solo on a reef
- **GIVEN** one offline player on island 3 with a raft on the beach
- **WHEN** the stay reaches each threshold
- **THEN** the sky's norte level is 1, then 2, then 3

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

### Requirement: Telling the norte
When the norte level on the sky a peer holds rises, that peer's own player, if standing, SHALL say the new level's handwritten line (one per level, Spanish with English beside, in Cuban voice) in a bubble only that peer sees, in the session's language; a peer whose player cannot speak (downed, in a last stand, dead) reads the level's short hint on the notice row instead. A far rumble plays once per rise. A fall (a new island) says nothing. While a level holds and the weather is clear with no squall forecast, the HUD's weather window reads the level's hint ("Mar picado", "Norte", "Norte duro" / "Choppy sea", "Norte", "Hard norte"); a squall's name and the squall forecast's hint come first. Nothing is said while a screen covers the run. Telling is drawing and sound only. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

#### Scenario: Solo hears the sea build
- **GIVEN** one offline player whose island's norte level goes from 0 to 1
- **WHEN** the HUD reads the sky
- **THEN** the player says level 1's line once, the rumble plays once, the weather window reads "Mar picado" and no meter changed

#### Scenario: A downed player
- **GIVEN** a solo player who is downed
- **WHEN** the level rises
- **THEN** no bubble shows, the rumble plays and the notice row reads the level's hint
