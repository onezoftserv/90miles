# Spec Delta

## ADDED Requirements

### Requirement: A moonlit night at sea
In the dark phases each peer's player who rides a crossing under way SHALL have the sea's night instead of the island's: the screen darkened by `sea_darkness` (0.45) and clear within `sea_night_sight_tiles` (6) of the player. Through it these SHALL be clear: each rock, debris and floating piece on the crossing's sea, to half its width plus `glint_tiles` (0.75); the cutter's hull and the band its beam lays down the sea while it is on the sea; and the last crossing's shore lights the player sees (the true lights, and the false ones while they are believed). On an island, ashore waiting, or once the crossing has ended, the island's night applies. It is drawing only: nothing is sent, the host never asks what a player could see, a glint is not a light for any rule, and the lookout's early call is unchanged. Of the lights clear of the dark, the screen SHALL keep the player's own sight, the fires and the lamps before any glint, and only those whose pool reaches the screen count toward its limit. A lone rider's screen follows the same rule.

#### Scenario: Solo, a rock at night
- **GIVEN** one offline player at night, riding a raft, a rock coming down a lane 4 tiles east of the deck
- **WHEN** the rock enters the sea at its north edge
- **THEN** the screen is at the sea's darkness, the rock is clear of it with its margin, and the player's clear circle is 6 tiles

#### Scenario: A taken piece glints no more
- **GIVEN** a floating piece glinting on the sea at night
- **WHEN** a rider takes it
- **THEN** it no longer glints

#### Scenario: The cutter's sweep at night
- **GIVEN** a lone rider at night and the cutter in its sweep
- **WHEN** the screen is drawn
- **THEN** the cutter's hull and points down its beam's band are clear of the dark

#### Scenario: Back on an island
- **GIVEN** a player who has landed at night
- **WHEN** the crossing has ended
- **THEN** the screen fades to the island's darkness and 2.5-tile sight

#### Scenario: A lamp is never crowded out
- **GIVEN** a rider at night with a lit lamp and more glints on the sea than the screen can hold
- **WHEN** the screen is drawn
- **THEN** the lamp's pool is clear and the glints past the limit are the ones left out
