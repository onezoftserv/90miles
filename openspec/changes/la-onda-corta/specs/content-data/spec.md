## ADDED Requirements

### Requirement: Radio data
A POI MAY name a radio (`radio` on its data): the battery item that powers it and how far from the radio the island lays one (0 lays none), how near a battery powers it, the seconds of holding to tune it, the seconds it only hisses after a broadcast, how near a player hears it, the Ánimo of the first hearing, the one-shot sound it plays, and its broadcasts, each a found text's entry (an id, the station in Spanish and English, the words in Spanish and English, a soft version where they swear). The content check SHALL report a radio whose battery is not a heavy find, a power reach, hold, hiss or hearing that is not positive, a sound the sound bank does not hold, no broadcasts, two broadcasts with one id, and a broadcast with no id, no station or no words in either language. Adding a radio to another POI is a data change.

#### Scenario: The cave's radio loads
- **GIVEN** the content catalog
- **WHEN** it loads `pois/cueva_de_la_radio.tres`
- **THEN** its radio is powered by `wreck_battery` laid 2 tiles away, reached within 1.5 tiles, tuned in 3 s, hisses 30 s, is heard within 8 tiles, gives 10 Ánimo, plays `radio_sintonia`, holds four broadcasts, and the content check reports no errors

#### Scenario: A broadcast with no words
- **GIVEN** a radio with a broadcast whose English words are empty
- **WHEN** the content check runs
- **THEN** it reports that broadcast
