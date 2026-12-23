## ADDED Requirements

### Requirement: An ending read before is told in other words
Each ending's scene SHALL have at least three tellings, in Spanish and in English. The first is the one other requirements quote. A telling SHALL have a page for every page of the first: the vessel the party landed in, the loss, what is always told and the epilogue lines. A page shows when the first telling's page would, under the same conditions and in the same place. The ending's name does not change.

What each NPC's ending role adds to a scene SHALL be written in at least two ways, in Spanish and in English, each with as many pages. A scene SHALL take an NPC's ways in turn with its tellings: the first way in the first telling, the second in the second, and round again. Tellings read one after another SHALL never give the same NPC the same words on two landings running, also when the first telling comes round.

The profile SHALL count how many times its player has read each telling of each ending. The next telling of an ending SHALL be the first its player never read and, with all read, the one read the fewest times, the first before the others. An ending that a profile had read before tellings were counted SHALL count as its first telling read once. In co-op every peer, a late joiner included, SHALL read the telling the host's profile has next as the run starts ("Every peer reads the same ending"), and each peer's profile SHALL count the one it read. The ending a run gets does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the second landing
- **GIVEN** exactly one player, offline, whose profile has read "Solo" once
- **WHEN** they land alone again on the raft
- **THEN** the scene has the same name and as many pages, and every page after the name is in other words

#### Scenario: Solo, another ending
- **GIVEN** exactly one player, offline, whose profile has read "Solo" three times and never "Todos"
- **WHEN** they land with every companion they met
- **THEN** they read the first telling of "Todos"

#### Scenario: Solo, landing again with the same companion
- **GIVEN** exactly one player, offline, whose profile has read "Todos" once
- **WHEN** they land with Papo again and nobody was lost
- **THEN** Papo's page is his second way to step ashore, in the same place among the pages

#### Scenario: Two players
- **GIVEN** a host whose profile has read this ending once and a friend on their first run
- **WHEN** they land together
- **THEN** both read its second telling, and the friend's profile counts that one as read and not the first
