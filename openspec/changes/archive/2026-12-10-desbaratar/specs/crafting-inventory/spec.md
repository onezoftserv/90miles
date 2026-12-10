# Spec Delta

## ADDED Requirements

### Requirement: Taking a structure down
A recipe MAY name how its finished structure is taken down: `dismantle_s`, the seconds a player holds interact on it, and `dismantle_returns`, the items they get back. A structure whose recipe has no such time SHALL never be taken down. The hold is offered to any standing player in reach while the structure allows it, above the structure's own interaction; letting go early changes nothing. When it completes the host gives the returned items to that player, lays what does not fit on the structure's cell as pick-ups, and removes the structure on every peer; a client never removes it itself. The rain catcher is the first: 3 s, returning one packed kit (`rain_catcher_kit`), and only while it holds no water, so the water is taken first. No teammate is needed: one offline player takes it down alone.

#### Scenario: Solo takes an empty catcher down
- **GIVEN** one offline player beside an empty rain catcher
- **WHEN** they hold interact for 3 s
- **THEN** the catcher still stands at 2.9 s; at 3 s it is gone and they carry one packed kit and no loose tarp

#### Scenario: Water first
- **GIVEN** one offline player beside a rain catcher holding one cup
- **WHEN** they press interact
- **THEN** they take the cup and the catcher stands; a 3 s hold after that takes it down

#### Scenario: No room
- **GIVEN** one offline player carrying 28 of 30 weight beside an empty rain catcher
- **WHEN** they hold interact for 3 s
- **THEN** the catcher is gone and the kit lies on its cell as a pick-up

### Requirement: Packed kit
The packed rain catcher SHALL be one carried item. A player carrying it who holds interact for 1 s on ground the kit's recipe allows (beach, dune, rock, scrub or shingle; never water), with no build site, raft or other structure within 1.5 tiles, sets up a rain catcher there with no workbench, by the ground craft rule; the kit is spent. That catcher fills in rain and comes down again as a kit like any other. Used from the inventory ("Desarmar", 2 s), the kit is spent and gives 1 tarp and 2 driftwood. A solo player does all of it alone, on a reef as anywhere.

#### Scenario: Solo sets the kit up
- **GIVEN** one offline player carrying a packed kit on open beach
- **WHEN** they hold interact for 1 s
- **THEN** there is no catcher at 0.9 s; at 1 s a rain catcher stands on their cell, the kit is gone, and 30 s of squall put one cup in it

#### Scenario: Solo takes the kit apart
- **GIVEN** one offline player carrying only a packed kit
- **WHEN** they use it
- **THEN** they carry 1 tarp and 2 driftwood and no kit
