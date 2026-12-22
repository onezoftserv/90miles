## ADDED Requirements

### Requirement: The common news in two ways
In the state `noticias` ("Word gets round"), the topics that nearly every run has SHALL have at least two lines: for each of the ten companions the squall, the fog, the heat wave, the capture, the last island, the mangrove, the lighthouse key while its lamp is out, the rocky key and the shipwreck key; for everybody else, the ones among the squall, the fog, the heat wave and the capture that they speak of at all. The lines of one topic SHALL stand together in the file with conditions that hold at the same time, and the player SHALL hear the one they have not heard in an earlier run, or heard longest ago. A topic is still told once a run.

On the shipwreck key's yacht graveyard (`yates`) the ten companions SHALL speak of the yachts, and the lines about the freighter SHALL NOT be said there; both are the topic `naufragio`. It chooses words only. Solo: the same with exactly 1 player, offline.

The five traders SHALL each hold at least two lines for a gift, an offer worth too little, an offer they do not want and having nothing left, and at least three for a trade done, which take turns.

#### Scenario: Solo, fog in two runs
- **GIVEN** a 1-player offline profile that heard El Chino's line about the fog in its last run
- **WHEN** fog comes down in the next run and he speaks of it
- **THEN** he says his other line about the fog

#### Scenario: Solo, among the yachts
- **GIVEN** a lone player who has landed in the yacht graveyard with a companion
- **WHEN** the companion speaks of the place
- **THEN** it speaks of the yachts and never of a freighter

#### Scenario: Solo, two poor offers
- **GIVEN** one offline player who offers Fefa too little twice in a row
- **WHEN** she answers
- **THEN** each answer has other words, and both say that it is too little
