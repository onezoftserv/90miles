## ADDED Requirements

### Requirement: A passenger's turn
What a run number brings SHALL include the passengers it deals ("Somebody wants a lift" of `journey`), each as one thing on the island where they wait, whichever way the party comes to it: certain on island 2 and further on elsewhere. The book of what came out SHALL mark them as it marks who stands on an island that is walked, so that the choice of the host's next number brings one who has waited. The book SHALL keep apart, under a key of its own, the last trip in which its player landed with each of them, marked as that landing happens for each living player who rode; that key is no thing a number brings, gives no points, and serves only to choose the words of the next meeting ("What a passenger says" of `npcs-dialogue`), never a price, a gift or a rule.

Passengers SHALL have no first trips of their own to wait out: they come with El amarillo's. A number that was given (the daily, a clave) keeps them, whoever plays it. With exactly 1 player, offline, the same.

#### Scenario: Solo, seen and not carried
- **GIVEN** one offline player who walks island 2, where the groom waits, and leaves by the other heading
- **WHEN** the book is read, and the groom is met again in the next run
- **THEN** he is marked as seen on that trip, and he greets them as he greets a stranger

#### Scenario: Solo, carried
- **GIVEN** one offline player who landed with the man who knows on trip 9
- **WHEN** they talk to him on trip 14
- **THEN** he says "¡Contigo fue que llegué! Me echaste a perder el récord."

#### Scenario: Solo, the same run gone on with
- **GIVEN** one offline player who landed with the pig, closed the game and went on
- **WHEN** they talk to his owner on that beach
- **THEN** he speaks as at the first landing, and not as from an earlier run

### Requirement: The passenger on the last page
When a run lands, by any of the landing endings, and somebody was landed as a passenger in it, the ending's credits SHALL have the line of `lines.md` for the last of them, one at most, the same on every peer. A passenger SHALL have no fate, no place in the picture and no weight in which ending it is. A run that is sent home or that stays on the storm key says nothing of them. With exactly 1 player, offline, the same.

#### Scenario: Solo, January
- **GIVEN** one offline player who carried the pig to island 5
- **WHEN** they land and the ending plays
- **THEN** its credits say "Treinta y Uno de Diciembre llegó a enero. 'Tá a dieta, pero es idea de él." once

#### Scenario: Solo, nobody was carried
- **GIVEN** one offline player who left every passenger at the arrow
- **WHEN** the ending plays
- **THEN** no page speaks of any of them
