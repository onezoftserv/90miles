## MODIFIED Requirements

### Requirement: Keepsakes
Keepsakes SHALL be KeepsakeData item files. They SHALL open on this install's lifetime record in `user://perfil.cfg` at a run's end (first run finished, a shark killed, three raft crossings finished alive, getting up after going down, a coast guard capture, a landing, the storm key reached, Yusnavy ashore on a landing, a landing as a Músico), be chosen on the Recuerdos page of the title screen (at most 2, opened ones only), and ride in the bag from the run's start. In co-op each player brings their own: the client sends its choice and the host keeps keepsake files only, at most 2, no repeats, once a run. Every unlock SHALL be earnable by exactly one player offline.

#### Scenario: Choosing keepsakes
- GIVEN a profile with three opened keepsakes
- WHEN the player presses a third one on the Recuerdos page after choosing two
- THEN it is not chosen and the page says to put one back first

#### Scenario: First run opens the photo
- GIVEN a new profile and exactly one player offline
- WHEN the run ends
- THEN Foto de la familia is opened and the summary names it

#### Scenario: Solo keepsakes ride along
- GIVEN exactly one player offline with Foto de la familia and Medalla de la Caridad chosen
- WHEN the run starts
- THEN both are in the bag, Ánimo falls 30% slower, and the first time health reaches 0 the player stands up instead

#### Scenario: What a landing opens
- **GIVEN** exactly one player offline, a Músico, whose run lands with Yusnavy aboard alive
- **WHEN** the run ends
- **THEN** *Pelota firmada* and *Casete de son* are opened and the summary names them; the same run lost at sea opens neither

#### Scenario: The storm key opens the piece of map
- **GIVEN** a profile without *Pedazo de mapa*
- **WHEN** a run that reached the storm key ends, however it ends
- **THEN** *Pedazo de mapa* is opened
