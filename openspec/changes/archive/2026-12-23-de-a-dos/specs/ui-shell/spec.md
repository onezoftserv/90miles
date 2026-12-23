## MODIFIED Requirements

### Requirement: The raft is everyone's
In co-op, the counts of "Objective while building the raft" SHALL also include what teammates carry who are standing, connected, free and on the same island (the hands). Each hand has a place. The host deals the places once an island, when the party has landed, so that together they walk the least to what lies near where each one stands (a step in the water counts as 4 ashore), and tells every peer; the deal stays as people walk. Whoever was not in it, and any deal in which no order is shorter, goes by peer id. The first place reads what the stage being worked lacks. Every other place, and the first once the stage lacks nothing it could bring, reads one input the whole build still lacks: the inputs are dealt to the places in the order the stages ask for them, then again to the ones with the most units for each player, and a place whose input is covered reads the next one short. A player who carries something the stage waits for, once all of it is in somebody's hands, reads "Lleva to' pa' la balsa". When nothing is short and they carry none of it, the row reads "Otros traen lo que falta" ("The others have the rest"), or with one other hand "<name> trae lo que falta" with that friend's name. With exactly 1 player the counts are the player's own and the row follows the stage.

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
- **THEN** Yuni's row names Papo as the one who has the rest, and Papo's "Lleva to' pa' la balsa"

#### Scenario: Papo goes down
- **WHEN** Papo is downed
- **THEN** what he carries no longer counts

#### Scenario: Whoever lands beside the tubes
- **GIVEN** two friends landing far apart, the second beside the two tubes and the first beside the rope
- **WHEN** their goals are drawn
- **THEN** the second is asked for tubes and the first for rope, on both screens

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, carrying 1 inner tube
- **THEN** the row reads "Arma la balsa: 1/2 cámaras"

### Requirement: The HUD while watching
While a player watches a teammate, the HUD's bottom band SHALL read "Mirando a: <name>" with the keys that switch while there is somebody else to watch. The meters panel shows the watched teammate's meters. The inventory strip and the interact prompt are hidden, and quick chat still works. The notices SHALL still show, over the ánima's keys and never on them; what the item in the player's own hand would do SHALL not. When watching ends, the HUD shows the player's own meters again. The line's text is HUD text data. A dead player SHALL also read, above the ánima keys, whether they come back at the next landing or no more this run; 5 s after a teammate dies who can still come back, the living SHALL read that they do if the party reaches the next island; and at that landing everyone SHALL read who is back. Solo never shows any of these lines.

#### Scenario: The line and the meters
- **GIVEN** Yuni is dead and watches Papo, whose thirst is 30
- **WHEN** Yuni looks at the HUD
- **THEN** the bottom band reads "Mirando a: Papo" with the switch keys, the thirst bar reads 30, and Yuni's inventory strip is hidden

#### Scenario: Only one friend alive
- **GIVEN** a run of two in which Yuni is dead
- **THEN** the line reads "Mirando a: Papo" without the switch keys

#### Scenario: Quick chat from the dead
- **GIVEN** Yuni is dead and watches Papo
- **WHEN** Yuni picks a quick-chat phrase
- **THEN** the phrase is said, as it is for a living player

#### Scenario: Back to the own HUD
- **GIVEN** a 2-player run where Yuni waits on the shore and watches Papo
- **WHEN** the party lands on the next island
- **THEN** Yuni's meters panel shows Yuni's meters, the strip shows again and the "Mirando a:" line hides

#### Scenario: Whether you come back
- **GIVEN** Yuni is dead, has not come back this run, and the island leads to another
- **WHEN** Yuni looks at the HUD
- **THEN** it reads "Vuelves en la próxima isla.", and after a second death or on the last island "Ya no vuelves en este viaje."

#### Scenario: What the party is told
- **GIVEN** Yuni is dead and watches Papo
- **WHEN** the crabs are on their way and Papo reads "¡Ahí vienen los cangrejos!"
- **THEN** Yuni reads it too, above the window with the ánima's keys

#### Scenario: One player offline
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** that player leaves the island
- **THEN** the notices go with the inventory strip, as they always did

## ADDED Requirements

### Requirement: The goal while a friend is on the ground
While a friend lies downed on the same island, the objective row of the one who is to go SHALL read "Dale agua a <name> · N s" when something in their bag would stand the friend up, and "Búscale agua a <name> · N s" when nothing would, N the seconds the friend has left, in the color of a warning. One player goes for each fallen friend: somebody with such a drink before somebody without, then the nearest. The others keep their own goal. A hurricane's own goal comes first. With exactly 1 player nobody else can fall, and the row while they are down themselves is unchanged.

#### Scenario: Two friends and no drink
- **GIVEN** a run of two, Mari with an empty bag
- **WHEN** Yuni goes down with 87 s left
- **THEN** Mari's row reads "Búscale agua a Yuni · 87 s"

#### Scenario: A cup in hand
- **WHEN** Mari picks up a cup of clean water
- **THEN** her row reads "Dale agua a Yuni" with the seconds left, and once Yuni is up it goes back to the raft

#### Scenario: One of three goes
- **GIVEN** three friends, one down, the farther of the other two with a cup
- **THEN** the one with the cup reads that goal and the other goes on with the raft

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **THEN** the row never names a friend
