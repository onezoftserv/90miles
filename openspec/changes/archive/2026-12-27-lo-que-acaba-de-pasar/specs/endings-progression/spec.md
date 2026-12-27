## ADDED Requirements

### Requirement: Level 0 after a landing, in other words
At level 0 the summary of a run that landed SHALL say its line in one of at least three ways, a landing after another, the first one first; none SHALL take whoever landed for a stranger. Solo the same.

#### Scenario: Solo, two landings running
- **GIVEN** exactly one player, offline, at level 0, whose run lands, and then the next one too
- **WHEN** each summary shows
- **THEN** the first reads "Nivel 0. El mar ya sabe quién tú eres: por eso no te regala na'." and the second says it in other words

## MODIFIED Requirements

### Requirement: An ending read before is told in other words
Each ending's scene SHALL have at least three tellings, in Spanish and in English. The first is the one other requirements quote. A telling SHALL have a page for every page of the first: the vessel the party landed in, the loss, what is always told and the epilogue lines. A page shows when the first telling's page would, under the same conditions and in the same place. The ending's name does not change.

What several endings tell alike (the epilogue lines of what the run did, the last pages of a landing, and whoever stayed behind and is told of) SHALL take its turn from how many endings of any kind the host's profile has read, so whoever read it in one ending reads other words in the next, whichever it is.

What each NPC's ending role adds to a scene SHALL be written in at least two ways, in Spanish and in English, each with as many pages. Whoever arrives says nearly the same in every ending, so a scene SHALL take their ways in turn by how many times the host's player had landed with them before this run, in whichever ending: the first way on the first landing, the second on the second, and round again (la-ultima-lectura). It SHALL take the ways of a companion who died or was left behind in turn with its tellings. Nobody SHALL say the same words on two landings running. The host's counts go with the run's state, so every peer, a late joiner included, reads the same words.

The profile SHALL count how many times its player has read each telling of each ending. The next telling of an ending SHALL be the first its player never read and, with all read, the one read the fewest times, the first before the others. An ending that a profile had read before tellings were counted SHALL count as its first telling read once. In co-op every peer, a late joiner included, SHALL read the telling the host's profile has next as the run starts ("Every peer reads the same ending"), and each peer's profile SHALL count the one it read. The ending a run gets does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the second landing
- **GIVEN** exactly one player, offline, whose profile has read "Solo" once
- **WHEN** they land alone again on the raft
- **THEN** the scene has the same name and as many pages, and every page after the name is in other words

#### Scenario: Solo, another ending
- **GIVEN** exactly one player, offline, whose profile has read "Solo" three times and never "Todos"
- **WHEN** they land with every companion they met
- **THEN** they read the first telling of "Todos"

#### Scenario: Solo, the same car in another ending
- **GIVEN** exactly one player, offline, whose profile has read "Solo" once, with the almendrón aboard
- **WHEN** they land with it again and get "Todos", which they never read
- **THEN** the scene is in its first telling and the car's line in its second

#### Scenario: Solo, landing again with the same companion
- **GIVEN** exactly one player, offline, whose profile has read "Todos" once
- **WHEN** they land with Papo again, in this ending or in another, and nobody was lost
- **THEN** Papo's page is his second way to step ashore

#### Scenario: Two players
- **GIVEN** a host whose profile has read this ending once and a friend on their first run
- **WHEN** they land together
- **THEN** both read its second telling, and the friend's profile counts that one as read and not the first

### Requirement: A nickname for each player
The run summary SHALL show under each player's fate one nickname with what it is for, unless they were removed from the run. The host counts what each player does, a lone player's meals, falls into the sea and the alerts in which guards saw them included, and tells every peer, those who join later included; a saved run keeps the counts, and going on with it tells every peer again. Each nickname names one deed and the least of it that is worth telling, and a deed may have several. Of the nicknames whose mark somebody reached, one the host's player had not read when the run began goes first, or, once all were read, the one read longest ago; among equals the one gone farthest past its mark, to whoever went farthest, unless that would leave without any a friend who reached a mark; and none goes to two players. Whoever starved SHALL not be named after how much they ate. A player past no mark gets one of those for nothing in particular, by the same rule from the one the run's seed picks on. Every player SHALL keep the nicknames their summary showed as read. The table is data (`nombretes.tres`), in Spanish and English. It gives no reward. With exactly 1 player it works the same, and nothing is sent.

#### Scenario: Two friends
- **GIVEN** a run in which Yuni threw 14 things that were caught and 4 more that landed on Papo's head, and a host who has read no nickname
- **WHEN** it ends
- **THEN** both screens read "Correo Aéreo: lanzó 14 cosas. Aduana investiga." for Yuni and a line that starts "Cabeza Dura: paró 4 cosas con la cabeza." for Papo

#### Scenario: Both did the same
- **GIVEN** one player who threw 30 things and another who threw 6 and gave away 6, and a host who has read no nickname
- **WHEN** the run ends
- **THEN** the first is "Correo Aéreo" and the second "Manos Llenas"

#### Scenario: Both past the same mark, one past another too
- **GIVEN** Yuni with 14 coconuts and 5 crafts, Papo with 5 coconuts, and a host who has read no nickname
- **WHEN** the run ends
- **THEN** Papo has the nickname for coconuts and Yuni the one for crafts

#### Scenario: A run left for later
- **GIVEN** a host with 20 coconuts and a friend with 9 crafts who leave the run for later and go on with it another day
- **WHEN** it ends
- **THEN** both screens have the same two nicknames, for coconuts and for crafts

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, who made 5 catches and has read no nickname
- **WHEN** the run ends
- **THEN** their row has a nickname for fishing with the 5

#### Scenario: Solo, the same run again and again
- **GIVEN** a 1-player offline profile whose every run brings down 22 coconuts, makes 9 things and takes 5 bites
- **WHEN** eight runs in a row end
- **THEN** each summary has another nickname, all of them for coconuts, crafts or bites

#### Scenario: Solo, seen by the guards
- **GIVEN** exactly 1 player, offline, whom the boat's light finds and two soldiers then chase
- **WHEN** they are caught
- **THEN** that is once they were seen

#### Scenario: Solo, a short run
- **GIVEN** exactly 1 player, offline, who dies on the third island with 6 coconuts and 4 crafts
- **WHEN** the summary shows
- **THEN** the nickname is for one of the two and not for nothing in particular

#### Scenario: An evening with the same friends
- **GIVEN** a host and a client who play three runs in a row and do nothing much
- **WHEN** each summary shows
- **THEN** both screens have the same two nicknames, none of them read in an earlier one
