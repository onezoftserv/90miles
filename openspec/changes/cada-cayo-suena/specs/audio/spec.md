# Spec delta: audio

## ADDED Requirements

### Requirement: Each island has its own bed
Beside the surf, the inland bed and the lagoon, a kind of ground MAY have a bed of its own, as rows of the ambience's data (`MonteTuning.beds`: the loop, the grounds, the near and far distances, the day and night levels). Each peer SHALL hear it by the distance from its own player to the nearest cell of those grounds, and not on a crossing, dead or gone. A row that is the sea on that ground SHALL also fall with the distance to the sea and be heard from the sea's side. The mangrove has one by day and its frogs at night (the hammock too); the cliff has the waves breaking on it. It SHALL work the same with one offline player.

#### Scenario: Solo in the mangrove, day and night
- **GIVEN** one offline player on a beach eight tiles from the mangrove
- **WHEN** they walk into it by day, and night comes
- **THEN** its bed goes from silent to full, and at night the frogs are heard and the bed falls

#### Scenario: A cliff with no sea
- **GIVEN** a cliff inland, and one with the sea at its foot to the east
- **WHEN** a solo player stands on each
- **THEN** the waves are heard only on the second, from the right

### Requirement: Places are heard
A set piece, a standing POI and the dominoes table MAY name a voice in their data (`PlaceVoice`): a sound of the bank, the phases it is heard in and its level. A loop SHALL be heard all the while, louder the nearer and from its side, within the placed cues' hearing; a one-shot SHALL come back after a gap drawn between the voice's least and most by each peer's own dice, never the simulation's. A set piece speaks while it is open, or for good when its voice says so; the table, while a game is on. The queue at the well murmurs, the wedding plays, the buoy rings its bell, the dominoes clack. Nothing of the game hears them: they are no noise on the host's bus. One offline player hears them the same. A voice whose sound the bank does not have, or whose gap does not rise from above 0, SHALL be a content error.

#### Scenario: Solo walks up to the queue
- **GIVEN** one offline player four tiles from the queue at the well
- **WHEN** they listen, walk out of earshot, come back, and the queue comes apart
- **THEN** the murmur is full, silent, heard again, and silent for good

#### Scenario: The bell
- **GIVEN** a voice with a gap of 2 to 3 seconds, to the east
- **WHEN** 20 seconds pass
- **THEN** it is heard 6 to 10 times, always from the right, and the game's dice have not moved
