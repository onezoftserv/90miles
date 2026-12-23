## ADDED Requirements

### Requirement: The goal follows another way off
While the raft is not built, or stands too worn to be let go, the goal row SHALL follow a carrier that somebody has begun to free, feed or mend, if it takes everybody alive still on the island, whoever is on the ground or held by the guard included: once ready, to leave on it (or to wait for the hurricane or the dark, as with the raft). Before that, and only while no raft is built, the raft site holds nothing and the party does not yet carry all that the raft's first stage takes, it reads what the carrier still takes, counting what the party carries, or, once that is in hand, to take it there for whoever carries some of it, and that the others have the rest for whoever carries none. The arrow leads to it.

#### Scenario: A lone player mends the launch
- **WHEN** a lone player has bailed out the stranded launch and has no nails
- **THEN** the row reads "La lancha: 0/4 clavos" and the arrow leads to the launch
- **AND** once it is mended the row reads "Vete en la lancha"

#### Scenario: The raft is already begun
- **WHEN** the raft site holds a tube and the launch is only bailed out
- **THEN** the goal is still the raft

#### Scenario: Not everybody fits
- **WHEN** three players are ashore, one of them on the ground, and La Vieja, who carries two, is cut loose
- **THEN** the goal is still the raft

#### Scenario: The raft's first stage is in the bag
- **WHEN** a lone player who carries 2 tubes and 1 rope cuts La Vieja loose
- **THEN** the row still reads "Lleva to' pa' la balsa"

#### Scenario: A friend has the nails
- **WHEN** two friends are ashore, the launch is bailed out, and one of them carries its four nails and the other nothing
- **THEN** the first reads "Lleva to' pa' la lancha" and the other that their friend brings the rest

#### Scenario: A raft too worn to leave
- **WHEN** a lone player's raft stands at 18/100 and the launch beside it is ready
- **THEN** the row reads "Vete en la lancha"; with the raft at 40/100 it still reads to mend the raft

### Requirement: What was said of the island stays there
When a player sets off, any hint about the island's ways off or the fork ahead SHALL leave the screen, with the pages still to come. It is each player's own: the others ashore keep theirs.

#### Scenario: Leaving while a hint is on show
- **WHEN** a lone player boards the launch while the notice row tells of the arrow beside the raft
- **THEN** the row is empty of it at sea

### Requirement: The sail and the breeze
With a sail fitted, on an island that has the crossing under sail, the raft's launch prompt SHALL say whether the breeze that shortens the crossing further is blowing; the sail pulls without it. It never refuses the launch.

#### Scenario: A calm morning
- **WHEN** a lone player stands at a raft with its sail up and no breeze blows
- **THEN** the prompt adds "Con brisa llegas más rápido."

## MODIFIED Requirements

### Requirement: Objective while building the raft
While the raft is not built, and no other way off is the goal ("The goal follows another way off"), the objective row SHALL read the level's raft site and the local player's synced inventory. On a site with build stages it reads only what the stage being worked still needs (with every earlier stage's), the same items the site's prompt names; on a site without stages, the whole recipe. For the first such input, in recipe order, whose count in the site plus the inventory is below the need: "Arma la balsa: N/M <noun>" (N that sum, M the need, the noun the item's short name). Once all are covered: "Lleva to' pa' la balsa" until the site holds them, then "Dale a la balsa: P%", the build's progress. Solo, the counts are the player's own. In co-op this is the first player's row, and "The raft is everyone's" says what the others read.

#### Scenario: The first stage first
- **GIVEN** a solo player, offline, on the sandbar with an empty raft site, carrying nothing
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras", the tubes the first stage lashes

#### Scenario: Counting what is carried and what is in
- **GIVEN** a solo player, offline, carrying 4 driftwood, with 2 driftwood, 0 inner tubes and 0 rope in the raft site
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras"

#### Scenario: The next stage
- **GIVEN** a solo player, offline, carrying 6 driftwood, whose raft site holds 2 tubes and 1 rope and is worked to the end of its first stage
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 1/2 sogas"

#### Scenario: Everything in hand
- **GIVEN** a solo player, offline, carrying 6 driftwood, 2 inner tubes and 3 rope, with an empty raft site
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Lleva to' pa' la balsa"

#### Scenario: Building
- **GIVEN** a solo player, offline, whose raft site holds every input and is 40% built
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Dale a la balsa: 40%"

#### Scenario: A client's row follows the host's site
- **GIVEN** a host and a client on the sandbar, the client carrying nothing
- **WHEN** the host deposits 1 rope in the raft site
- **THEN** the client's objective row goes from "Arma la balsa: 0/3 sogas" to "Arma la balsa: 1/3 sogas"

### Requirement: The objective keeps secrets
The objective row SHALL never name the island the party stands on, and never name, count or point at a secret item, the chest or the hidden cay (secret-cay "Secrecy"); it reads only the level's raft site, its raft and a carrier somebody has begun to free, feed or mend, never another build site. With exactly 1 player, offline, the same holds.

#### Scenario: Nothing secret
- **GIVEN** a solo player, offline, on the hidden cay carrying the map and the broken compass, with its raft site empty
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/6 madera" and names neither the cay, the chest, the map nor the compass

### Requirement: Raft-site arrow
While the current island's raft site or built raft has its centre outside the view, the local player's HUD SHALL draw one small arrow pointing at it, where the line from the view's centre to the site crosses the frame (8,96) to (632,300), which keeps it off the HUD's windows, the horizon band and the bottom band. It points at the level's site by its name, never at another build site or anything secret. While the objective row sends the player under a roof against the hurricane, the arrow points at that roof instead, by the same rules. While the goal is another way off, it points at that carrier instead, by the same rules. Solo, it points from the player's own view.

#### Scenario: A solo player walks off
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the player walks until the raft site is out of view to the west
- **THEN** an arrow on the frame's left edge points west at the site, and it goes away when the site comes back into view

#### Scenario: The arrow keeps off the windows
- **GIVEN** a solo player, offline, whose raft site lies far to the north-west, out of view
- **WHEN** the arrow is drawn
- **THEN** its rectangle lies inside (8,96) to (632,300) and overlaps none of the HUD's windows

#### Scenario: A client's arrow
- **GIVEN** a host and a client on the sandbar, the client's player standing where the raft site is out of view
- **WHEN** the client's HUD is drawn
- **THEN** the client's arrow points at the site from the client's own view, and the host's HUD shows no arrow while the site is in the host's view

#### Scenario: Solo, the hurricane is a minute away
- **GIVEN** a solo player, offline, in the open on the storm key, with the objective row reading "Busca techo al sureste" and the raft site out of view to the north
- **WHEN** the HUD is drawn
- **THEN** the arrow points at the roof in the south-east, and at the raft again once the hurricane has passed
