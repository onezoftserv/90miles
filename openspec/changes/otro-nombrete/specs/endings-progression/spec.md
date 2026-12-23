## MODIFIED Requirements

### Requirement: A nickname for each player
The run summary SHALL show under each player's fate one nickname with what it is for, unless they were removed from the run. The host counts what each player does, a lone player's meals, falls into the sea and the alerts in which guards saw them included, and tells every peer, those who join later included; a saved run keeps the counts, and going on with it tells every peer again. Each nickname names one deed and the least of it that is worth telling, and a deed may have several. Of the nicknames whose mark somebody reached, one the host's player had not read when the run began goes first, or, once all were read, the one read longest ago; among equals the one gone farthest past its mark, to whoever went farthest, unless that would leave without any a friend who reached a mark; and none goes to two players. A player past no mark gets one of those for nothing in particular, by the same rule from the one the run's seed picks on. Every player SHALL keep the nicknames their summary showed as read. The table is data (`nombretes.tres`), in Spanish and English. It gives no reward. With exactly 1 player it works the same, and nothing is sent.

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
