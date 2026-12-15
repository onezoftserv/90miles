## MODIFIED Requirements

### Requirement: The Miami fisherman on the Strait
When the run has met the Miami fisherman (any of the Strait's fisherman flags is set: `pescador_radio`, his answer on the VHF, `pescador_farol`, the buoy's lamp seen at night, `pescador_dron`, a wave the drone saw, or `pescador_concurso`, the radio contest won at El Loco's cave), the host SHALL build the final crossing's Strait with him in the last patrol's place (`docs/ISLANDS.md`, the final approach's threats: "one last patrol (or the Miami fisherman, if you met him)"):
- the cutter's last pass is not in the plan;
- a fisherman beat stands at the start of the last stretch, where the last pass would have been called;
- he tows the vessel over the first 20 s (data) of the 30 s last stretch: the reef line and the end come 20 s sooner, so the plan is 20 s shorter than the same Strait without him;
- the squall, the shark passes, the current and every other beat are those of the same Strait without him.

From the fisherman beat every peer's HUD SHALL show his pages in turn (his boat with no lights alongside, the line he throws; then that he lets go short of the reef, where closer in they would catch him, and that he asks nothing because his father came in '94), and the final crossing's opening SHALL name him instead of the last patrol. Every peer SHALL know him from the plan it holds; nothing more is sent. Without any of the flags the final crossing is as before, and no other crossing changes. Solo: the same with one player, whose flags are the one peer's.

#### Scenario: Solo, the fisherman takes the patrol's place
- **GIVEN** one offline player whose run set `pescador_radio`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s, holds a fisherman beat where the last stretch begins and no cutter beat, and its reef line comes last

#### Scenario: Without him, the Strait as before
- **GIVEN** the same rolled final crossing with none of the flags set
- **WHEN** the host builds the Strait
- **THEN** it lasts 150 s and holds the cutter's last pass, and no fisherman beat

#### Scenario: The drone's wave brings him
- **GIVEN** one offline player whose run set only `pescador_dron`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s and holds the fisherman's beat and no cutter beat

#### Scenario: The contest brings him
- **GIVEN** one offline player whose run set only `pescador_concurso`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s and holds the fisherman's beat and no cutter beat

#### Scenario: The rest of the Strait is the same
- **GIVEN** a rolled final crossing built as the Strait once with `pescador_farol` and once without
- **WHEN** the two plans are compared
- **THEN** they hold the same squall and shark passes at the same times before the last stretch

#### Scenario: His lines
- **GIVEN** a Strait with the fisherman's beat at 100 s
- **WHEN** the crossing has run 101 s, and then 105 s
- **THEN** the HUD shows his first page, and then his second

#### Scenario: The opening names him
- **GIVEN** the final crossing with the fisherman in its plan
- **WHEN** the crossing has run for the time of one and a half of its opening's pages
- **THEN** the opening's last page names the fisherman, not the last patrol

#### Scenario: Only the last crossing
- **GIVEN** `pescador_radio` set and a crossing that is not the run's last
- **WHEN** it is rolled
- **THEN** its plan holds no fisherman beat
