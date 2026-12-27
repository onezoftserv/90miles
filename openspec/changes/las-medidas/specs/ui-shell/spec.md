## ADDED Requirements

### Requirement: Las medidas
There SHALL be one window, headed «Las medidas» / "The measures", with a list at the left and words at the right, as the one where the oficio is picked. The list SHALL have one row for each medida, in the order of how hard they bite, the gentlest first and equals by their number: its picture, a box to tick and its name, and a mark on the ones whose stamp the player has. The words SHALL show the focused one: its name (with its gloss in English), the notice, the answer, what changes, how hard it bites, which it does not go with and its stamp: its word and its line once it is won, with the stamp itself in ink on the paper beside them, and until then that they do not have it yet, beside an empty place that is the same for all. A press SHALL tick or untick at once with a key, a mouse or a gamepad. With a finger the first touch of a row SHALL show its words, and a touch on its box or a second one on the row SHALL tick or untick it. As the second is ticked the foot SHALL say that two bite more than one and one: «Dos juntas no se suman: se multiplican, como las colas.» / "Two together don't add up. They multiply, like lines." A third one SHALL be refused with «Ya llevas dos. Con tres nadie te firma el viaje.» / "You've got two already. With three, nobody signs off on your run." A row that clashes with a ticked one SHALL look closed, still take the focus, and be refused by naming both. Refusals sound as they do in Recuerdos. "Volver", Esc and B SHALL close it and keep what is ticked. Nothing in it SHALL start a trip or name the secret cay. The same window SHALL open to read only, headed «Las medidas del viaje» / "This run's measures", with a trip's medidas alone, no box to tick and nothing at the foot but "Volver": from the run menu, in the look of the run's papers, and from the row of a medida in any lobby. In the look of the run's papers, which is dark, the stamp SHALL be told in words alone: no ink and no empty place. It SHALL work with a keyboard, a mouse, a finger and a gamepad alone, at 640×360 and at the phone's size, where the list scrolls and the words never have to.

#### Scenario: Solo, two and a third
- **GIVEN** one offline player with two ticked
- **WHEN** they press a third
- **THEN** nothing changes, the line at the foot says they have two already, and the sound is the one of a refusal

#### Scenario: Solo, two that do not go together
- **GIVEN** one offline player with one ticked and the focus on one that clashes with it
- **WHEN** they press it
- **THEN** it stays unticked, and the foot names both

#### Scenario: Solo, with a finger
- **GIVEN** one offline player on a phone with two ticked
- **WHEN** they touch a third row once
- **THEN** its words show, nothing is refused and nothing changes

#### Scenario: A guest reads
- **GIVEN** a guest on island 3 of a run with one medida, who has never opened the list
- **WHEN** they press «Las medidas» in the run menu
- **THEN** the window has that one alone, with its notice, its answer and what it changes, and nothing to tick

#### Scenario: Solo, the stamp on paper and in the dark
- **GIVEN** one offline player who has landed once with Operativo nacional and is on a run with it
- **WHEN** they press «Las medidas» in the run menu, and later open the window from "Jugar a solas"
- **THEN** in the run it says «Cuño: CIRCULE» and its line and draws nothing beside them, and in the other the stamp stands in ink at the right of those words

#### Scenario: With a gamepad
- **GIVEN** a player with a gamepad and no keyboard or mouse
- **WHEN** they open the window, move through the eight, tick one and press B
- **THEN** each says its words as the focus reaches it, and the trip will have the one they ticked

### Requirement: Medidas before setting out
The window that "Jugar a solas" opens to pick an oficio SHALL have, once the medidas are open for that player, a button «Las medidas» beside the others at its foot. Whenever the trip has any, ticked or brought by a friend's message, and whether or not the list is open, it SHALL have above the oficios one line with their names («Medidas: Operativo nacional y El encargo»); picking an oficio then starts the trip with them. The host's lobby SHALL have the same button, but not a lobby that waits to go on with a kept trip or that holds the day's trip, nor a guest's. The windows of oficios opened from Ajustes, a lobby or a summary SHALL not have it. A daily's own page SHALL not have it either, and a trip of the day, counted or repeated, SHALL have none of what was ticked, whichever way it is started: choosing it in a lobby drops the ticks, and a lobby that goes back to a normal trip has none. What is ticked SHALL last until the trip starts or the player goes back to the title, and SHALL not be kept in the settings: a trip from the title starts with none. "Otra vez", alone or with a party, SHALL start with the medidas of the run that ended, still to be unticked by the host in the lobby; it is the exception to "A fresh run starts clean". What the summary says the next run sets out with ("What the next run sets out with" of `endings-progression`) SHALL say it after the oficio and the bag, with how to be rid of them. A trip left for later SHALL say on the title which it has («Con Operativo nacional.»), and so SHALL its lobby.

#### Scenario: Solo, all the way
- **GIVEN** one offline player with the medidas open
- **WHEN** they press "Jugar a solas", "Las medidas", tick one, go back and pick Músico
- **THEN** the trip starts as a Músico with that medida

#### Scenario: Solo, once more
- **GIVEN** one offline player whose run with a medida has ended
- **WHEN** they press "Otra vez"
- **THEN** the summary had said that it comes along and that from the title there are none, and the new trip has another number and the same medida, which the notice row names

#### Scenario: From two ticks to the day's trip
- **GIVEN** a host in a lobby with two ticked, on a day that is not a Saturday
- **WHEN** they choose the day's trip for the party
- **THEN** the lobby has no medida, and the trip that starts has none

#### Scenario: Solo, from the title
- **GIVEN** the same player, back on the title
- **WHEN** they press "Jugar a solas" and pick an oficio
- **THEN** the trip has none

### Requirement: Medidas at the end
The summary SHALL name the run's medidas on the row of its totals, however the run ended («Medidas: La venganza del cangrejo y Balsa de segunda mano.»), and take no other row for it; on a phone it shows the names alone. Each stamp SHALL be among what was won, with its small drawing, the one with no word: the first of its kind as «Te pusieron el cuño: CIRCULE.» over its line, a later one as «Otra vez el cuño: CIRCULE.» over how many times they have landed with it, and for a player who died before the shore «Al viaje le pusieron el cuño: CIRCULE.» over its line. The page "Lo visto" of Recuerdos SHALL have, once the medidas are open, one more list under the others, «Medidas: 2 de 8» / "Measures: 2 of 8": each with its picture and its name, looking closed while its stamp is not won, and at the right, once it is won, its word and its line first, and then its notice, its answer and how many times they have landed with it, with the stamp beside the picture. While it is not won, the picture is a dark shape, the stamp's place beside it is empty, and the words are the notice, the answer and that they have not made it across with this one yet. It has the order of the window. It SHALL be no part of the count of cays or of ways off one. The guest reads the summary from what their own copy kept of the run, also when the host is gone. With exactly 1 player, offline, the same.

#### Scenario: Solo, looked at from the title
- **GIVEN** one offline player with one stamp of the eight
- **WHEN** they open Recuerdos, "Lo visto"
- **THEN** below the people there are eight rows under "Medidas: 1 de 8", one of them open, with its stamp beside its picture, and seven that are dark shapes with an empty place

#### Scenario: A guest whose host left
- **GIVEN** a guest on the summary of a run with two medidas
- **WHEN** the host leaves or calls the next lobby
- **THEN** the guest's summary still names them
