# Spec Delta

## ADDED Requirements

### Requirement: Mojao
The host SHALL keep a wetness from 0 to the soak tuning's most on every player. It rises while the player is in the water (swimming, diving or wading; a rider on a crossing's deck is not in the water) and while rain falls with no roof, tarp or canopy over the player; otherwise it falls: at the tuning's drying rate, multiplied in direct sun during the midday hours, by a smaller factor in direct sun at other hours and by a factor below 1 at night, plus a fixed rate within the tuning's distance of a lit fire. While the wetness is above 0 the player has the `SOAKED` status; at 0 the status ends. The status and the wetness are host state that every peer receives like the other meters; a client never sets either. Every number is in `soak_tuning.tres`. The rules are the same with exactly 1 player.

#### Scenario: A swim soaks
- **GIVEN** one offline player, dry
- **WHEN** they are in the water for 2 s
- **THEN** they are soaked and their wetness is at its most

#### Scenario: A roof keeps the rain off
- **GIVEN** a squall falling
- **WHEN** one player stands under cover for 10 s and then in the open for 2 s
- **THEN** they are dry under cover and soaked in the open

#### Scenario: A rider on the deck
- **GIVEN** a rider aboard a raft at sea in calm weather
- **WHEN** time passes
- **THEN** the sea under the deck does not soak them

#### Scenario: Noon dries faster than night
- **GIVEN** a fully soaked player out of the water
- **WHEN** they dry in direct noon sun, in shade by day, and at night alone
- **THEN** the noon sun takes the least time and the night the most

#### Scenario: A fire dries
- **GIVEN** a fully soaked player at night
- **WHEN** they stand within the tuning's distance of a lit fire
- **THEN** they are dry in less than a third of the time it takes alone

### Requirement: Soaked heat
While a player is soaked, a rise in Calor SHALL be the soak tuning's factor of what it would have been. A fall in Calor is unchanged.

#### Scenario: Slower rise
- **GIVEN** one soaked player in direct midday sun
- **WHEN** 1 s passes
- **THEN** Calor rises by the dry rise times the factor

#### Scenario: Same fall
- **GIVEN** one soaked player in shade by day at Calor 50
- **WHEN** 1 s passes
- **THEN** Calor falls by the ordinary rate

### Requirement: Mojao on the HUD
While the shown player is soaked the meters window SHALL show a "Mojao" row under the bars: a drop, the word and a bar filled to the wetness over its most, on the host and on clients. A soaked player out of the water SHALL be drawn with small drips beside the figure on every peer; with "Reducir destellos" on the drips hold still. Drying is shown as any status ending. Drawing only.

#### Scenario: The row
- **GIVEN** one offline player at half wetness
- **WHEN** the HUD is drawn
- **THEN** the "Mojao" row shows with its bar half full, and it is gone once they are dry

#### Scenario: The drips
- **GIVEN** one offline player who waded in and walked out
- **WHEN** the marks are drawn
- **THEN** the figure has the tuning's number of drips, and none once dry
