## ADDED Requirements

### Requirement: What whoever died reads
A player who died and watches the others, wherever they fell, SHALL be given no errand, and what the bag they left holds counts for nobody. While the friend they watch lies on the ground, also when that is the last one alive, their goal row SHALL say so with the seconds left ("Papo 'tá en el suelo · 41 s"), in the color of a warning; while that friend is on a crossing, "Aguanta hasta tierra"; with nobody to watch, as when everybody is across, nothing. Otherwise the row gives the party's news: what the stage being worked lacks, or who has the rest. A companion's death SHALL reach them in words of their own, which ask them neither to eat nor to take anything along. A page of the libreta that was waiting when they died SHALL NOT open; it stays written. With exactly 1 player a death ends the run.

#### Scenario: The friend at sea
- **GIVEN** Maikel dead on the first island and Yuni alone on the raft
- **WHEN** he looks at the goal row
- **THEN** it reads "Aguanta hasta tierra" and not what a new raft would take

#### Scenario: All of it in a friend's bag
- **GIVEN** Maikel dead, and Yuni carrying all the stage lacks while the build still lacks wood
- **THEN** his row reads "Yuni trae lo que falta"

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
