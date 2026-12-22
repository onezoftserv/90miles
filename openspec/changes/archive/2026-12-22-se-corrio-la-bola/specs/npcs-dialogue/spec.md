## ADDED Requirements

### Requirement: Word gets round
A person's `DialogueData` MAY hold a state `noticias`: lines whose `slot` names a topic and whose conditions say when it holds. The ten companions SHALL each have a line for a player who lies dead, a companion dead, a player who came back, a squall, fog, a heat wave, a raft broken in the crossing just ended, a companion left behind, a capture, the hurricane gone and the hurricane coming, the mangrove, the lighthouse key while its lamp is out, the rocky key, the shipwreck key and the last island; the people who stand on an island have a line for what they could know. The host SHALL keep the run flags `alguien_murio` (a player lies dead), `alguien_volvio` (one who died has come back), `murio_un_companero`, `se_quedo_un_companero` and `se_partio_la_balsa` (until the next landing).

Each person SHALL tell each player a topic at most once a run, the first in file order that holds and was not told, and what was told SHALL come back with a saved run. In a talk it SHALL take the place of an unconditioned `chat` line, go before a price or warning of the person's own trade, or follow the greeting of somebody the person knows from another run. It SHALL never be put in a stranger's introduction, a favour's offer or thanks, or a `chat` line with conditions of its own.

Ashore, the host SHALL let one companion at a time say its news over its head in a call window, the one who has spoken least this run first, to the players within 7 tiles, who have then been told: the first no sooner than 10 s after landing, then no sooner than 100 s apart, and no sooner than 60 s after a player or a companion is lost. A companion who is frightened, hiding, in the water or dead SHALL say nothing, and nobody SHALL speak up while the hurricane blows.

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

## MODIFIED Requirements

### Requirement: Talk order
Per player and per run, a standing NPC's talks SHALL play, from the NPC's `DialogueData`: on the first talk, every line of `greet` in order, then every line of `<quest>_offer` (or of `<quest>_met_after` when the party has already done the favour); on a later talk, one line of `chat` followed by one closing line, from `<quest>_active` while the favour is open and from `<quest>_after` once it is done. News the NPC has for the player takes the place of the `chat` line ("Word gets round"). A state whose pick is `CYCLE` gives each player its lines one per talk, in file order for a player who has heard none of them in an earlier run ("Nobody starts over"), and starts again after the last. Ramón's first talk SHALL be 5 to 7 lines that say who he is, that half the traps are his, that he asks about a blue raft with a boy who left three years ago, and that he expects no answer; his `chat` SHALL hold 6 or more lines. He SHALL never name a real person, a brand or a song, never name his son, and never say a year in digits; he may laugh at himself and at the sea while he asks, never at the boy ("Reírse de to'"). Of a talk, a run leaves only who was met ("NPC memory") and which lines were heard; favours, trust and answers start anew.

#### Scenario: Solo, first meeting then rotation
- **GIVEN** a 1-player offline run on island 3, the profile's first
- **WHEN** the player talks to Ramón nine times without driftwood
- **THEN** the first talk plays `greet` then `ramon_la_nasa_offer` (7 lines), talks 2 to 8 each play a different `chat` line and a closing line, and talk 9 plays the first `chat` line again

#### Scenario: Solo, a new run
- **GIVEN** a 1-player offline run in which Ramón was met and helped
- **WHEN** the player starts a new run and reaches island 3
- **THEN** he greets them as a face he knows and the favour is open again

#### Scenario: Two players rotate apart
- **GIVEN** two players who have both met Ramón in this run for the first time (with 1 player there is one rotation)
- **WHEN** the first talks twice and then the second talks once
- **THEN** the second hears the first `chat` line
