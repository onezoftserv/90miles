## ADDED Requirements

### Requirement: Two companions talk
Every pair of companions SHALL have one exchange: a state `con_<other>` in the talk of one of the two, with a line of its own and the other's answer, in Spanish and English, each fitting a call window. Ashore, when no companion has news to tell ("Word gets round"), the host SHALL let two companions who stand within 8 tiles of each other, one of them within 7 tiles of a player who has not heard their exchange in an earlier run, have it: the opening line over the opener's head and, once it can be read (15 characters a second, at least 2.5 s), the answer over the other's. Among pairs who can, the companion who has spoken least this run opens. It shares the gap between two words of "Word gets round" (100 s).

An exchange SHALL be told at most once a run, and what was told SHALL come back with a saved run. No exchange SHALL start while the hurricane blows, nor on an island where a player or a companion was lost, or was lost on the way to it, until the next landing; a companion who is frightened, hiding, in the water or gone SHALL neither open nor answer. The lines a player hears count as heard ("Nobody starts over"). It chooses words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two companions together
- **GIVEN** a lone player ashore with Papo and El Chino beside them, no news to tell and no runs behind them
- **WHEN** ten seconds go by
- **THEN** El Chino asks Papo to fix his phone, over his own head, and a few seconds later Papo answers over his

#### Scenario: Solo, once
- **GIVEN** that exchange already told this run, or in an earlier run this player's profile still remembers
- **WHEN** the same two stand together near the player
- **THEN** they do not repeat it

#### Scenario: News comes first
- **GIVEN** a lone player with two companions just after a capture
- **WHEN** ten seconds go by
- **THEN** one of them speaks of the capture, and the exchange waits its turn

#### Scenario: Not over a loss
- **GIVEN** a party that has just lost a companion on this island
- **WHEN** the two who are left stand together
- **THEN** they have no exchange before the next island

## MODIFIED Requirements

### Requirement: Word gets round
A person's `DialogueData` MAY hold a state `noticias`: lines whose `slot` names a topic and whose conditions say when it holds. The ten companions SHALL each have a line for a player who lies dead, a companion dead, a player who came back, a squall, fog, a heat wave, a raft broken in the crossing just ended, a companion left behind, a capture, the hurricane gone and the hurricane coming, the mangrove, the lighthouse key while its lamp is out, the rocky key, the shipwreck key and the last island; the people who stand on an island have a line for what they could know. The host SHALL keep the run flags `alguien_murio` (a player lies dead), `alguien_volvio` (one who died has come back), `murio_un_companero`, `se_quedo_un_companero` and `se_partio_la_balsa` (until the next landing).

Each person SHALL tell each player a topic at most once a run, the first in file order that holds and was not told, and what was told SHALL come back with a saved run. In a talk it SHALL take the place of an unconditioned `chat` line, go before a price or warning of the person's own trade, or follow the greeting of somebody the person knows from another run. It SHALL never be put in a stranger's introduction, a favour's offer or thanks, or a `chat` line with conditions of its own.

Ashore, the host SHALL let one companion at a time say its news over its head in a call window, the one who has spoken least this run first, when a player it has that news for is within 7 tiles. Everybody on the island reads the window, so everybody on the island has then been told. The first comes no sooner than 10 s after landing, then no sooner than 100 s apart, and no sooner than 60 s after a player or a companion is lost: each loss counts, a second one or somebody who came back and died again like the first, and one on the crossing counts from the landing. A companion who is frightened, hiding, in the water or dead SHALL say nothing, and nobody SHALL speak up while the hurricane blows.

No line SHALL say how anybody died or laugh at a death ("Reírse de to'"). It chooses words only: no meter, price, route or creature changes. Solo: the same with exactly 1 player, offline; the topics of a dead or returned player hold only in a party.

#### Scenario: Solo, after a capture
- **GIVEN** a 1-player offline run in which the coast guard has written the player up and let them go on, and Mirta already met
- **WHEN** the player talks to her twice
- **THEN** the first talk brings up the planilla in the place of the small talk, and the second is small talk again

#### Scenario: Solo, a stranger
- **GIVEN** a lone player with a capture behind them who has never met Mirta in any run
- **WHEN** they talk to her
- **THEN** she introduces herself and offers her trade, with no news in it

#### Scenario: Solo, nobody pressed a button
- **GIVEN** a lone player ashore with El Chino beside them while a squall falls
- **WHEN** ten seconds have gone by
- **THEN** he says his line about the rain over his head, and does not say it again when the player talks to him

#### Scenario: Quiet when it counts
- **GIVEN** a lone player with two companions while the hurricane blows, or half a minute after one of three was lost
- **WHEN** time goes by
- **THEN** no companion speaks up

#### Scenario: A friend died
- **GIVEN** two players with Papo along, one of whom has died on this island
- **WHEN** a minute has gone by and the living player stands near Papo
- **THEN** Papo says he kept the friend's drink for them, once

#### Scenario: Solo, somebody drowned on the way
- **GIVEN** a lone player who lands without one of their companions, whom the sea took, and with another who has news
- **WHEN** ten seconds have gone by
- **THEN** nobody has said a word; a minute after the landing the other speaks of who is missing, and no two companions joke on that island

#### Scenario: Two players, one telling
- **GIVEN** two players on the island, one beside Papo and one far off, while Papo has news of the coast guard
- **WHEN** he says it over his head and then the second player walks up to him
- **THEN** he does not say it again
