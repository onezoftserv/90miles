# Spec Delta

## MODIFIED Requirements

### Requirement: Tides
The tide SHALL be low or high as a pure reading of the day clock: it turns at the times of day listed in `tide_tuning.tres` (an even count, ascending, inside one day; four as shipped, so each day has two lows and two highs, the same every day). The host owns the clock and every client's follows it, so every peer reads the same tide and no message of its own is sent for it. On an island, low tide uncovers the tide band and dries the cave's inner chamber, and high tide floods both (`island-generation` "The tide band" and "The low-tide chamber"). A warning time before each turn, in steps, is part of the data. Tide pools that empty, the man o' war stranding, mangrove paths and beached boats floating are later work. With exactly 1 player offline the tide turns by the same clock.

#### Scenario: Two lows and two highs
- **GIVEN** the shipped turns (90, 270, 450 and 630 s since dawn, high at dawn)
- **WHEN** one day of 720 s is read second by second
- **THEN** a low begins twice and a high begins twice, and any time of day reads the same on day 2 as on day 1

#### Scenario: Tide turns low
- **GIVEN** high tide at 08:00 on an island, 1 player, offline
- **WHEN** the clock passes 09:00
- **THEN** the tide is low on that peer: the band reads as beach to the player, and the built layout's own terrain is unchanged

#### Scenario: A client reads the host's tide
- **GIVEN** a host and a client on one island with the clock at a low
- **WHEN** each peer's keeper reads its clock
- **THEN** both are at low tide with the same band, chamber and mark cells

#### Scenario: Bad turns are reported
- **GIVEN** a tuning with three turns, or turns out of order
- **WHEN** its problems are asked
- **THEN** one problem is listed
