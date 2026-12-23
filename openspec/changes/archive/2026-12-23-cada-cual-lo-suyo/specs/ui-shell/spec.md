## MODIFIED Requirements

### Requirement: Objective while building the raft
While the raft is not built, the objective row SHALL read the level's raft site and the local player's synced inventory. On a site with build stages it reads only what the stage being worked still needs (with every earlier stage's), the same items the site's prompt names; on a site without stages, the whole recipe. For the first such input, in recipe order, whose count in the site plus the inventory is below the need: "Arma la balsa: N/M <noun>" (N that sum, M the need, the noun the item's short name). Once all are covered: "Lleva to' pa' la balsa" until the site holds them, then "Dale a la balsa: P%", the build's progress. Solo, the counts are the player's own. In co-op this is the first player's row, and "The raft is everyone's" says what the others read.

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

### Requirement: The raft is everyone's
In co-op, the counts of "Objective while building the raft" SHALL also include what teammates carry who are standing, connected, free and on the same island (the hands). Each hand has a place, by peer id. The first place reads what the stage being worked lacks. Every other place, and the first once the stage lacks nothing it could bring, reads one input the whole build still lacks: the inputs are dealt to the places in the order the stages ask for them, then again to the ones with the most units for each player, and a place whose input is covered reads the next one short. A player who carries something the stage waits for, once all of it is in somebody's hands, reads "Lleva to' pa' la balsa". When nothing is short and they carry none of it, the row reads "Otros traen lo que falta" ("The others have the rest"). With exactly 1 player the counts are the player's own and the row follows the stage.

#### Scenario: Four friends on the sand
- **GIVEN** four players with empty bags and an empty raft site that asks for 2 tubes, 3 ropes and 6 pieces of wood
- **WHEN** each HUD is drawn
- **THEN** the rows read "Arma la balsa: 0/2 cámaras", "Arma la balsa: 0/3 sogas", and twice "Arma la balsa: 0/6 madera"

#### Scenario: A teammate has a tube
- **GIVEN** an empty raft site, Papo (second place) carrying 1 inner tube and Yuni nothing
- **WHEN** the HUDs are drawn
- **THEN** Yuni's row reads "Arma la balsa: 1/2 cámaras" and Papo's "Arma la balsa: 0/3 sogas"

#### Scenario: Somebody finishes their errand
- **WHEN** Yuni finds the last tube
- **THEN** Papo's row goes on asking for rope

#### Scenario: Nothing left to fetch
- **GIVEN** Papo carries all the build still needs and Yuni none of it
- **THEN** Yuni's row reads "Otros traen lo que falta" and Papo's "Lleva to' pa' la balsa"

#### Scenario: Papo goes down
- **WHEN** Papo is downed
- **THEN** what he carries no longer counts

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, carrying 1 inner tube
- **THEN** the row reads "Arma la balsa: 1/2 cámaras"

## ADDED Requirements

### Requirement: The crew list says who is after what
While a teammate's goal row names a thing to find, their block in the crew list SHALL show that thing's short name in grey in the state word's place. A state word ("Caído", "Descansa" and the rest) takes that place whenever there is one. Solo has no crew list.

#### Scenario: Two friends
- **GIVEN** Yuni and Papo beside an empty raft site
- **THEN** Yuni's list reads "sogas" by Papo, and Papo's "cámaras" by Yuni

#### Scenario: Papo falls
- **WHEN** Papo is downed
- **THEN** his block reads "Caído"
