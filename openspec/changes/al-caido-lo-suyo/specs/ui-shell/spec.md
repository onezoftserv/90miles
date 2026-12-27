## MODIFIED Requirements

### Requirement: A player on the ground is told what gets them up
While the local player is downed or in a last stand the objective row SHALL say so before any other goal, in the session's language, with the whole seconds left (a second begun counts), in the kit's yellow: with a teammate standing who could come, "En el suelo: pide agua · 72 s" ("You're down: ask for water · 72 s"); with nobody who could come and something in the bag that would stand the player up now, "En el suelo: tómate algo · 9 s" ("You're down: drink something · 9 s"); with nobody and nothing, "En el suelo y sin na' que tomar · 9 s" ("Down, with nothing to drink · 9 s"); on a crossing, where nobody drinks, "Sin fuerzas: aguanta hasta tierra · 60 s" ("Out of strength: hold on till land · 60 s"); across already, while the others are still to land, "Llegaste, pero no te puedes parar" ("You made it, but you can't stand up"), with no seconds ("A friend down across the sea"). Something that would stand them up is an item whose reviving use the host would accept this moment, so a coconut counts only with a blade. The dead and captives read no such line. Every line fits the row. With exactly 1 player, offline, the lines are those of nobody who could come.

#### Scenario: Alone with water in the bag
- **GIVEN** a solo player, offline, on land on run 1 with driftwood and a rain cup in the bag
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo: tómate algo · 12 s" in yellow, and after they drink and stand it is the usual goal in its usual colour

#### Scenario: Alone with nothing
- **GIVEN** a solo player, offline, with only driftwood
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo y sin na' que tomar · 12 s"

#### Scenario: A coconut and no blade
- **GIVEN** a solo player in a last stand with a coconut and nothing that opens it
- **THEN** the row says there is nothing to drink; with a knife in the bag too, it says to drink

#### Scenario: A friend stands
- **GIVEN** two players on an island, the local one downed and the other standing
- **THEN** the row reads "En el suelo: pide agua · 90 s"

#### Scenario: Across on the ground
- **GIVEN** two friends, one of whom landed on the ground while the other is still to come
- **THEN** the first one's row reads "Llegaste, pero no te puedes parar", with no seconds, and once the other lands "En el suelo: pide agua" with the seconds that were left

## ADDED Requirements

### Requirement: What whoever died reads
A player who died and watches the others, wherever they fell, SHALL be given no errand, and what the bag they left holds counts for nobody. While the friend they watch lies on the ground, also when that is the last one alive, their goal row SHALL say so with the seconds left ("Papo 'tá en el suelo · 41 s"), in the color of a warning; while that friend is on a crossing, that land is yet to be reached ("Falta llegar a tierra"); with nobody to watch, as when everybody is across, nothing. Otherwise the row gives the party's news, and never as an order (data, `watcher_lines`): what the stage being worked lacks ("Pa' la balsa: 2/5 sogas"), who has the rest, how far the work is, that the raft is loose, that the dark or the end of the hurricane is waited for, or that the raft or another way off is ready. A companion's death SHALL reach them in words of their own, three ways of them, which ask them neither to eat nor to take anything along. A page of the libreta that was waiting when they died SHALL NOT open; it stays written. With exactly 1 player a death ends the run.

#### Scenario: The friend at sea
- **GIVEN** Maikel dead on the first island and Yuni alone on the raft
- **WHEN** he looks at the goal row
- **THEN** it reads "Falta llegar a tierra" and not what a new raft would take

#### Scenario: All of it in a friend's bag
- **GIVEN** Maikel dead, and Yuni carrying all the stage lacks while the build still lacks wood
- **THEN** his row reads "Yuni trae lo que falta"

#### Scenario: The raft is ready
- **GIVEN** Maikel dead, and Yuni on her feet beside the finished raft, with the patrol boat out by day and then at night
- **THEN** her row says to wait for the dark and then to set off, and his that the dark is waited for and then that the raft is ready

#### Scenario: The friend falls
- **WHEN** Yuni goes down with 41 s left
- **THEN** Maikel's row reads "Yuni 'tá en el suelo · 41 s"

#### Scenario: A page that waited
- **GIVEN** Yuni on the ground, with the landing's page waiting for her to be up
- **WHEN** she dies
- **THEN** no page opens, and the libreta has it

### Requirement: A friend down across the sea
On a crossing, while another player is downed and off the island, the goal row of a player on their feet out there SHALL name the one with the least time left, with their seconds, and say that they need water on landing ("Al llegar, agua pa' Papo · 60 s"), in the color of a warning. A player whose crossing ended with them on the ground SHALL read "Llegaste, pero no te puedes parar", with no seconds, since the count stands still until the others land; not one the patrol took. As that crossing ends, every living player still on the island SHALL read once that they made it and that something to drink is to be brought. On the final crossing nobody is told to bring water or to land with it: the run ends ashore. With exactly 1 player, offline, none of it is ever shown.

#### Scenario: Down on the same raft
- **GIVEN** Yuni on her feet and Papo down with 60 s left, on one raft
- **THEN** her row reads "Al llegar, agua pa' Papo · 60 s", and his that he is to hold on till land

#### Scenario: Yuni lands first
- **GIVEN** Maikel on the second island, and Yuni on the ground as her crossing ends
- **THEN** he reads "Yuni llegó a la otra orilla, pero no se puede parar: lleva algo de tomar.", and her row "Llegaste, pero no te puedes parar"

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, on a crossing
- **THEN** the row reads "Aguanta hasta tierra"

### Requirement: Who comes back and who does not
Five seconds after a teammate dies who comes back no more this run, the living SHALL read that they do not and that they are still watching; nothing of it is said of a friend whose game is disconnected, nor on the last island of a first death. Whoever is back, and the others, SHALL read that it happens once a run. Whoever lies on the ground as a friend comes back SHALL read that help is here, and not to lend a hand. On the ground, the notice of a low Ánimo SHALL name the state and not what would lift it. With exactly 1 player, offline, only that last sentence applies.

#### Scenario: The second death
- **GIVEN** Papo, who has come back once
- **WHEN** he dies again
- **THEN** Yuni reads "Papo ya no vuelve en este viaje, pero sigue mirando y opinando. Dale, que falta menos."

#### Scenario: Back just in time
- **GIVEN** Yuni on the ground as Maikel lands, back from the dead
- **THEN** she reads "Volvió Maikel, y justo a tiempo: sin na' en la bolsa, pero con piernas pa' buscarte agua."

#### Scenario: Alone on the ground
- **GIVEN** exactly 1 player, offline, in a last stand as their Ánimo falls
- **THEN** no notice tells them to light a fire

### Requirement: Heat in the guard's hands
What a player says of the heat, a sunstroke or a burn while the guard holds them SHALL name no roof, no water to go into and nothing in their bag, for their hands are tied: they complain of the sun and of the guard beside them, and of a burn they say what it will take once they are let go. Under a grey sky the heat goes unsaid. What they could make or have yet to learn of their body waits until they are free. Whoever speaks in slogans goes on with those. With exactly 1 player, offline, the same, for as long as the guard has them on the island.

#### Scenario: Maikel in the sun
- **GIVEN** Maikel sitting tied in the dinghy at noon, and Yuni far away
- **WHEN** his heat passes half
- **THEN** both screens read over his head a line of the guard's hands ("Si me desmayo, el informe lo llena el guardia. Y son cinco copias."), and none that sends him under a roof

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, held by the guard, with aloe in the bag
- **WHEN** the sun burns them
- **THEN** they speak of aloe for when they are let go

### Requirement: A death told to whoever can hear it
A companion's death SHALL wait to be told while its reader lies on the ground, as it does over a sleeper's eyes. With exactly 1 player, offline, the same.

#### Scenario: One second from dying
- **GIVEN** Maikel on the ground with nothing to drink as El Chino dies
- **THEN** he is told once he is up, or in the words for the dead if he is not
