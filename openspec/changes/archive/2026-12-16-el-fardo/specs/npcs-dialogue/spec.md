## ADDED Requirements

### Requirement: The bale's owners come looking
A smugglers file that names a run flag to come for SHALL make its crew turn up only in a run where that flag is set, instead of on the run's own roll at the file's chance, and never again once the run carries the file's met flag. The bale's owners (`lancheros_del_fardo`, "Los del fardo") come for `set_piece:the_bale:agarrado`: they SHALL stand on a beach of every island the party reaches after the bale was taken (any chain or drawn island; an island with no beach has no place for them), hidden by day and ashore by night as the smugglers are, until they have met the party. When they leave after meeting it (paid, done robbing, or at dawn after being seen) the host sets `set_piece:the_bale:cerrado`. A crew whose talk has an arrival notice tells every player on the island when its boat comes ashore: «Una lancha sin luces varó en la playa. Vienen por su fardo.»; the run's own smugglers have none. One offline player is looked for exactly as four are.

#### Scenario: Nobody comes without the bale
- **GIVEN** one offline player on a run that never took the bale
- **WHEN** any island's people are stood
- **THEN** the bale's owners stand nowhere

#### Scenario: Solo hides and they come again
- **GIVEN** one offline player who took the bale and stays hidden all night on the next island, where the owners stand
- **WHEN** dawn comes and the player reaches the island after it
- **THEN** the owners stood unseen and are stood again on that island

#### Scenario: Their arrival is told
- **GIVEN** one offline player on an island where the owners stand, at dusk
- **WHEN** night falls and their boat comes ashore
- **THEN** the player reads their arrival notice once

#### Scenario: Met once, never again
- **GIVEN** a run whose player met the owners, who left at dawn
- **WHEN** the next island's people are stood
- **THEN** the run carries `set_piece:the_bale:cerrado` and the owners stand nowhere

### Requirement: The bale's owners: rob or trade
The bale's owners SHALL decide the deal or the robbery by the smugglers' rule (npcs-dialogue "The smugglers": seen within 5 tiles, never a hidden player or one under water; the island's roll, half and half; a Músico in the party or El Chino along always gets the deal). On the deal their price SHALL be the file's price item, one bale: a player carrying it who talks to them hears the offer and is then offered "Dar el fardo"; their next talk hands over one bale and nothing else, sets the run's tow flag `fardo_tow` (the next crossing towed by the boatman's tow rule with the file's cut, 60%, once) and the dealt flag, and they shove off. A player without the bale hears that there is no deal without it and loses nothing. The robbery is the smugglers' (npcs-dialogue "The smugglers' robbery"), and takes the bale with everything else. Solo: one player can trade alone, and can hide or run as from the smugglers.

#### Scenario: Solo trades the bale for the tow
- **GIVEN** one offline player carrying the bale, 3 coconuts and a keepsake, who has heard the owners' offer on a deal night
- **WHEN** they talk to them again
- **THEN** the bale is gone, the coconuts and the keepsake stay, the tow flag `fardo_tow` is set and the owners leave

#### Scenario: No bale, no deal
- **GIVEN** one offline player who dropped the bale, talking to the owners on a deal night
- **WHEN** they talk twice
- **THEN** they hear that there is no deal without the bale, nothing is taken and no tow flag is set

#### Scenario: Robbed with the bale
- **GIVEN** one offline player carrying the bale and 2 ropes, 3 tiles from the owners on a robbery night
- **WHEN** the robbery time passes with the player still there
- **THEN** the bale and the ropes are gone, the player is alive and the owners leave
