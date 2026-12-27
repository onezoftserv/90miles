## ADDED Requirements

### Requirement: The month's page
The page of the day SHALL have a card with the month: one square a date, seven a row from day 1, each with its number, and stamped with how that date's trip went; a switch «Por mi cuenta» / "By myself" and «Con mi gente» / "With my people" SHALL say which of the two trips it and the line show, and start on the list with the newest date («Con mi gente» when both have it, «Por mi cuenta» when neither has any). Looking at a square, with the arrows, a gamepad, a mouse or a finger, SHALL say it in words under the card, by this table. The card SHALL go back as many months as there are trips kept and forward to the present one. Stamps SHALL differ by shape or words and not only by colour, and all text SHALL keep the contrast of "Readable HUD and menu text". The game SHALL count no days in a row and SHALL ask nobody to come back. With exactly 1 player, offline, it is all there.

| The date's trip | Its stamp | The words |
| --- | --- | --- |
| Ended at a mile | the mile, red | «13 de marzo. Milla 52, día 4, en 3 tandas. Músico.» / "March 13. Mile 52, day 4, in 3 sittings. Músico (musician)." |
| Given up, stayed or sent back | the mile, red | its row ("How a trip is said in a row"), the sittings when more than one, and the oficio: «13 de marzo. Abandonó en la milla 20. Músico.» / "March 13. Gave up at mile 20. Músico (musician)." |
| Landed | 90, blue, in a ring | «13 de marzo. Llegó, día 6, con 2 más. Médico.» / "March 13. Made it, day 6, with 2 in tow. Médico (doctor)." |
| Under way, its file here | three dots | «13 de marzo. A medias, en la isla 3.» / "March 13. Unfinished, on island 3." |
| Under way in somebody else's game | three dots | «13 de marzo. Se quedó en casa de quien hospedó: allá saben en qué anda.» / "March 13. It stayed at the host's place: they'd know how it's going." |
| No result | a dash | «13 de marzo. No viste cómo acabó, como cuando se va la luz en la novela.» / "March 13. You didn't see how it ended, like when the power goes out during the novela." |
| Went along on a repeated one | a dash | «13 de marzo. Fuiste por amor al arte.» / "March 13. You went for the love of it." |
| Not played | nothing | «12 de marzo. Ese día no saliste. El mar siguió ahí.» / "March 12. You didn't go out that day. The sea was still there."; when the other list has a trip that day, «12 de marzo. Ese día no saliste con tu gente. El mar siguió ahí.» / "March 12. You didn't go out with your people that day. The sea was still there.", or «12 de marzo. Ese día no saliste por tu cuenta. El mar siguió ahí.» / "March 12. You didn't go out by yourself that day. The sea was still there." |
| Today, not played | a ring round its number, which stays there once the trip has its stamp | «Hoy. Todavía 'tás a tiempo.» / "Today. There's still time." |
| To come | nothing, pale square | «20 de marzo. Todavía no toca.» / "March 20. Not its turn yet." |

A trip finished another day, finished on another series, or joined halfway, SHALL add «Terminado otro día.» / "Finished another day.", «Terminado en otra serie.» / "Finished on another series." or «Entraste a medio camino.» / "You came in halfway." The words SHALL take four rows at most: what an oficio's name means, in brackets in English, is left out where it would take a fifth.

#### Scenario: Solo, looking back
- **GIVEN** one offline player with trips on 11, 12 and 13 March, the last landed
- **WHEN** they move from today's square two to the left
- **THEN** the line under the card tells the trip of the 12th and then that of the 11th

#### Scenario: Solo, a day off
- **GIVEN** one offline player who did not play from 1 to 10 March
- **WHEN** they look at the 5th
- **THEN** it says that the sea was still there, and nothing on the page speaks of ten days missed

#### Scenario: Solo, February
- **GIVEN** one offline player in March 2028 with trips in February
- **WHEN** they go back a month
- **THEN** the card has 29 squares

### Requirement: Today's line
Over the month, in the same column, SHALL stand a list, of the kind the switch says. With a store's table that answers, it SHALL be headed «La cola de hoy» / "Today's line": the first five of the player's friends on the present day's trip and the player's own row wherever it stands, each with its place, its name and its result as a row, in the order of the count; then those who set out and have no result, in one row, «Papo, en camino» / "Papo, on the way", or «Papo y 3 más, en camino» / "Papo and 3 more, on the way"; and always, under it, «Aquí nadie revisa: se confía en tu palabra.» / "Nobody checks here: we take your word for it." Whoever is last SHALL read «El último eres tú. Por ahora.» / "You're last in line. For now."; with no friend gone, «Tu gente no ha salido todavía. Marca, que vas primero.» / "None of your people have gone out yet. Take your spot: you're first." and, if the table can tell, the rows around the player's own, in their order and without places, since a table counts there also those who only set out. With no table, or none that answers, it SHALL be headed «Tu propia cola» / "Your own line": the five furthest of the player's kept trips with their dates, and «Nadie delante y nadie detrás: la cola perfecta.» / "Nobody ahead, nobody behind: the perfect line."; with no trip yet, «Aquí van tus viajes. El primero no tiene que hacer cola.» / "Your runs go here. The first one doesn't have to wait in line." It SHALL name no island and no secret cay. With exactly 1 player, offline, it is one's own line.

#### Scenario: Solo, no store
- **GIVEN** one offline player with seven kept trips
- **WHEN** they open the page
- **THEN** the five furthest stand in order with their dates, and nothing says that something is missing

#### Scenario: Solo, among friends
- **GIVEN** one player in a store's copy, at mile 27, with eight friends who got further and Papo still out
- **WHEN** they open the page
- **THEN** they see the first five, then their own row with the place 9, "Papo, en camino", that they are last for now, and the sentence about one's word
