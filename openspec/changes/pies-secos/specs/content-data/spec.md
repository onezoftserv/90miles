## ADDED Requirements

### Requirement: Who talks about a POI's sign
`PoiData` SHALL have `sign_talk_npcs`, an array of NPC ids in order of preference, empty by default; `el_pilote.tres` names `tomas` and `ramon`, and no other POI names any. The content check SHALL report a POI that names one but has no sign read effects (its reading is never told to the host), a named NPC that does not exist, one whose dialogue has no `call_sign_<poi id>` state with lines, and a line of that state without its Spanish or its English text or spoken by anyone but that NPC or the player.

#### Scenario: The piling's speakers in data
- **GIVEN** the content catalog
- **WHEN** it is validated
- **THEN** `el_pilote` names Tomás then Ramón, each has three lines in `call_sign_el_pilote`, the middle one the player's, and the check reports nothing

#### Scenario: A name with no lines
- **GIVEN** a POI with sign read effects that names an NPC whose dialogue has no such state
- **WHEN** the content check runs
- **THEN** it reports that POI and that NPC
