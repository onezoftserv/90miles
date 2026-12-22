## MODIFIED Requirements

### Requirement: Release at the next island
When the check passes, the party SHALL land on the next island its current island leads to, on the landing cells within 5 tiles of each other, keeping every item and meter, with no vessel beached. Downed players taken along stand at 30 health. That island counts as reached. When no island follows the current one (the journey's last island), the party SHALL instead be set down on the current island's landing cells, keeping every item and meter, with the island's patrol standing off as after any capture, and the run goes on; a second capture on that visit is el-acta's. In a daily, and in a daily played again (endings-progression "A run knows its kind"), a release SHALL never carry the party on: it is set down the same way on the island where it was caught or, when the cutter caught it at sea, on the island it had left, loaded anew, with nothing beached, the furthest mile kept and nobody who died brought back. The same holds for every outcome that releases the party (Marisol's, the letter's). With the last island's, it is the one exception to "Capture outcome" and to npcs-dialogue "The captain softens toward Marisol", which say the next island. Whenever the party is set down so, Rodríguez SHALL say where and why, in place of naming the next cay (the table). With 1 player, they land alone on the first landing cell.

| Who is let go | In place of | He says |
| --- | --- | --- |
| One player, by a plea | `captura_release_singular` | «Pero te bajo en este cayo de aquí al lao, que el petróleo 'tá contao. Y yo no te vi.» / "But you get off at this cay right here: the fuel's rationed. And I never saw you." |
| Two or more, by a plea | `captura_release_plural` | «Pero los bajo en este cayo de aquí al lao, que el petróleo 'tá contao. Y yo no los vi.» / "But you all get off at this cay right here: the fuel's rationed. And I never saw any of you." |
| One player, by the letter | `captura_trato_singular` | «Guárdala, que esa carta tiene que llegar. Yo no te vi, pero te bajo en este cayo de aquí al lao, que el petróleo 'tá contao. Esto es una vez, por la maestra: la próxima, ni ella te salva.» / "Keep it; that letter has to get there. I never saw you, but you get off at this cay right here: the fuel's rationed. Just this once, for the teacher: next time not even she can save you." |
| Two or more, by the letter | `captura_trato_plural` | «Guárdenla, que esa carta tiene que llegar. Yo no los vi, pero los bajo en este cayo de aquí al lao, que el petróleo 'tá contao. Esto es una vez, por la maestra: la próxima, ni ella los salva.» / "Keep it; that letter has to get there. I never saw any of you, but you all get off at this cay right here: the fuel's rationed. Just this once, for the teacher: next time not even she can save you." |
| By Marisol | `captura_marisol_release` | «Yo tengo una hija de cinco años. Yo no vi na'. Los bajo en este cayo de aquí al lao, que el petróleo 'tá contao, y no me vuelvan a enseñar la cara, ni la barriga.» / "I've got a five-year-old daughter. I didn't see a thing. You get off at this cay right here, the fuel's rationed, and don't show me your faces again, or the belly." |

#### Scenario: A solo player released from the sandbar
- **GIVEN** a solo Médico with morale 65 captured on the sandbar, holding a lighter and 3 rope
- **WHEN** the check passes
- **THEN** they stand on the coast cay's first landing cell holding the lighter and the 3 rope, and the raft build site is empty

#### Scenario: Released from the last island
- **GIVEN** a solo Médico with morale 65 captured on the coast cay, the last island of a two-island journey, holding a lighter
- **WHEN** the check passes
- **THEN** they stand on the coast cay's first landing cell still holding the lighter, the run goes on with no run summary, and the coast cay's patrol is in port

#### Scenario: The letter on the last island
- **GIVEN** a solo player with no background carrying Caridad's letter, captured on the last island of the journey
- **WHEN** Rodríguez lets the party go
- **THEN** the player stands on that island's first landing cell with the letter, and the run goes on

#### Scenario: Solo, a daily's Médico on land
- **GIVEN** one offline player in a daily, a Médico with morale 65, caught on island 3 holding a lighter
- **WHEN** the check passes
- **THEN** they stand on island 3's first landing cell with the lighter, island 3 is as they left it, Rodríguez has said the fuel is rationed, and the day's furthest mile is what it was

#### Scenario: Solo, a daily's Médico at sea
- **GIVEN** the same player, rammed by the cutter at mile 27 on the way out of island 3
- **WHEN** the check passes
- **THEN** they stand on island 3 with everything they held and no raft, a new raft can be built and launched there, and the furthest mile is 27

#### Scenario: A party in a daily
- **GIVEN** a host and a client in a daily, rammed at sea, with Caridad's letter in the client's bag
- **WHEN** Rodríguez lets the party go for the letter
- **THEN** both stand on the island they had left, on the same cells on both screens, and nobody is held

#### Scenario: One drowned, one caught ashore
- **GIVEN** two players in a daily, one of whom sailed alone from island 2 and drowned, while the other, a Médico, went on building a raft ashore
- **WHEN** the one ashore is caught and the check passes
- **THEN** they stand on island 2 with the island and the half-built raft as they were

#### Scenario: Solo, any other run
- **GIVEN** one offline Médico with morale 65 in a normal run, caught on island 3
- **WHEN** the check passes
- **THEN** they land on island 4, as before
