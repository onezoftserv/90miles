## MODIFIED Requirements

### Requirement: Title screen
The title screen SHALL show the logo over an animated sea, the buttons "Jugar a solas", "Hospedar partida", "Unirse", "Recuerdos", "Ajustes", "Controles", "Créditos" and "Salir", a panel describing the focused button, and the game version. The first button has focus on arrival, unless the first-launch name window is open over the menu. While a solo run waits (core-services "The solo run kept in a file") "Seguir el viaje" SHALL stand first, its line naming the island and the day. Once the profile holds a finished run, "Lo que toca hoy" ("The page of the day") SHALL stand after "Unirse"; until then it is not there and the rest stands as if it did not exist.

#### Scenario: Focus describes the option
- **GIVEN** the title screen
- **WHEN** the focus moves to "Hospedar partida"
- **THEN** the description panel explains hosting and that others join by IP on UDP port 7777

#### Scenario: Credits offered offline
- **GIVEN** a solo player on the title screen, offline, with no session
- **WHEN** the focus moves to "Créditos"
- **THEN** it sits between "Controles" and "Salir", the description panel says it lists who made the game's art and fonts and under which licences, and no network port is opened

#### Scenario: Controls offered offline
- **GIVEN** a solo player on the title screen, offline, with no session
- **WHEN** they pick "Controles"
- **THEN** the Controles card shows on paper, no network port is opened, and Esc returns to the title with "Controles" focused

#### Scenario: A run waits
- **GIVEN** a solo player who left a run on island 3, day 4
- **WHEN** the title shows
- **THEN** "Seguir el viaje" is first with the focus and its line says island 3, day 4

#### Scenario: A new run over the one that waits
- **GIVEN** a solo player with a run waiting
- **WHEN** they pick "Jugar a solas"
- **THEN** the game asks "¿Empezar otro viaje?", saying the other is lost, with "Cancelar" focused

#### Scenario: The daily after a first run
- **GIVEN** a solo player, offline, whose first run has just ended in a death
- **WHEN** the title shows
- **THEN** "Lo que toca hoy" stands between "Unirse" and "Recuerdos", the first button has the focus, and with "Seguir el viaje" showing too every button is inside the picture

## ADDED Requirements

### Requirement: The page of the day
"Lo que toca hoy" / "Today's ration" SHALL open a page that names the day and what is left of it («Sábado 13 de marzo · cambia en 3 h 12 min» / "Saturday, March 13 · changes in 3 h 12 min"; under an hour only the minutes), and what there is to do about it, by this table, with one main button that has the focus and "Volver".

| The day's trip | What it says | The main button |
| --- | --- | --- |
| Not started | «Hoy te tocó Músico.» / "You got Músico (musician) today." and «Las mismas islas pa' to' el mundo, y nadie lleva na' de otros viajes. Cuenta una sola vez.» / "Same islands for everybody, and nobody brings anything from other runs. It only counts once." | «Salir solo» / "Set out alone" |
| Under way | «Lo tienes a medias: isla 3, día 4. Si lo sigues, es otra tanda.» / "You left it unfinished: island 3, day 4. Pick it up and that's one more sitting."; when its series is not this copy's, also «El juego se actualizó: las islas que faltan ya son otras.» / "The game was updated: the islands still ahead are different ones now." | «Seguir el de hoy» / "Continue today's" |
| Ended | «Ya fuiste, y quedó así:» / "You already went, and here's how it turned out:", the row of the result («Milla 52, día 4» / "Mile 52, day 4") in a box of its own, and «Puedes repetirlo por amor al arte: ni suma ni se apunta.» / "You can do it again for the love of it: it doesn't count and nobody writes it down." | «Repetir por amor al arte» / "Again, for the love of it"; beside it «Copiar resultado» / "Copy the result" |
| Repeated and under way | the result, and «La repetición la tienes a medias: isla 2, día 2.» / "You left the repeat unfinished: island 2, day 2." | «Seguir la repetición» / "Continue the repeat"; beside it "Copiar resultado" |
| Played in another window | «El viaje 'tá abierto en otra ventana. Si se cerró solo, dale unos segundos.» / "The run is open in another window. If it closed on its own, give it a few seconds." | none |
| The clock is wrong | «Tu reloj dice que hoy es 1 de enero de 2019. Ponlo en hora, que con esa fecha no dan na'.» / "Your clock says it's January 1, 2019. Set it right: nobody's handing out anything on that date." | none |

A trip of another day still under way SHALL stand above, whatever the day's own state: «El del viernes 12 de marzo sigue a medias: isla 3, día 4.» / "The one from Friday, March 12 is still unfinished: island 3, day 4." with «Seguir ese» / "Continue that one". Starting today's then SHALL ask first, with "Cancelar" focused: «¿Empezar el de hoy?» / "Start today's?", «El del 12 de marzo se cierra y queda apuntado en la milla 20.» / "The one from March 12 ends there, and mile 20 goes in the book." A repetition of another day left halfway SHALL stand in the same place: «La repetición del viernes 12 de marzo sigue a medias: isla 3, día 4.» / "Your repeat of Friday, March 12 is still unfinished: island 3, day 4." with «Seguir esa» / "Continue that one"; starting today's SHALL then ask the same question, with «La repetición del 12 de marzo se pierde.» / "Your repeat of March 12 is lost.", and that day's result does not change. A trip of another day that has just ended or been closed SHALL stand there too, with its row, until the page is left: «El del viernes 12 de marzo quedó así: Abandonó en la milla 20.» / "The one from Friday, March 12 turned out like this: Gave up at mile 20.", with "Copiar resultado".

While it says that another window has it, the page SHALL ask again every second and take its new state by itself: after a crash the file still says for some seconds that somebody plays it. When the day turns with the page open, the page SHALL become the new day's; the button SHALL start the trip of the date it showed when it was pressed. On the title the button's description SHALL say how today's stands:

| Today's | The line |
| --- | --- |
| Not started | «Las mismas islas para todo el mundo y un solo intento que cuenta. Hoy todavía no has ido por tu cuenta.» / "Same islands for everybody, and one try that counts. You haven't gone by yourself yet today." |
| Under way | «El de hoy lo tienes a medias: isla 3, día 4.» / "You left today's unfinished: island 3, day 4." |
| Not started, and another day's under way | «El del 12 de marzo lo tienes a medias: isla 3, día 4.» / "You left March 12's unfinished: island 3, day 4." |
| Ended | «Ya fuiste hoy, y quedó así: Milla 52, día 4.» / "You already went today, and here's how it turned out: Mile 52, day 4." |

An invitation from a friend SHALL be taken from this page as it is from the title. It works with a keyboard, a mouse, a finger and a gamepad alone, with exactly 1 player, offline.

#### Scenario: Solo, first look
- **GIVEN** one offline player on a day whose card is the Músico
- **WHEN** they press "Lo que toca hoy" and Enter
- **THEN** no oficio is asked, and they stand on the sandbar as a Músico in the day's trip

#### Scenario: Solo, yesterday's in the way
- **GIVEN** one offline player with yesterday's trip on island 3, its furthest mile 20
- **WHEN** they pick "Salir solo" and confirm
- **THEN** yesterday says they gave up at mile 20, and today's trip begins

#### Scenario: Solo, the day turns on the page
- **GIVEN** one offline player looking at the page one minute before 07:00 UTC, with that day's trip already ended
- **WHEN** the minute goes by
- **THEN** the page names the new date and its oficio, and offers "Salir solo"

#### Scenario: Solo, after a crash
- **GIVEN** one offline player whose game died in the day's trip and who opens it again within 5 seconds
- **WHEN** they stay on the page
- **THEN** "Seguir el de hoy" comes by itself within 10 seconds

### Requirement: The daily in its menus
In a daily the run menu SHALL say which day's it is, «Lo que toca hoy · 13 de marzo» / "Today's ration · March 13" (a repeated one: «Lo del 13 de marzo, por amor al arte» / "March 13's, for the love of it"). In a counted one the two questions SHALL say what they do to the result: giving up, «Se acaba aquí y queda apuntada la milla 20. El intento es como el pan: uno al día.» / "It ends here and mile 20 goes in the book. Tries are like the ration bread: one a day."; leaving, today's line and one sentence more, «Cuando vuelvas, empiezas en la orilla de esta isla, sin lo que hiciste ni encontraste en ella. La salud y las cosas que perdiste no vuelven; la sed, el hambre y la energía quedan casi como cuando empezaste en ella, y lo dormido no se pierde. Y va una tanda más.» / "When you come back, you start on this island's shore, without what you did or found on it. The health and the things you lost stay lost; your thirst, hunger and energy are almost what you last started here with, and the sleep you got still counts. And it's one more sitting." After giving up, the page of the day SHALL show, with the result, above today's when the day has turned (the one exception to where "Abandoning a run" leaves a lone player), once the summary is left in a run that counts; after leaving, the title with "Lo que toca hoy" focused (the one exception to "Leaving a run for later"). The summary of a counted daily SHALL say «Lo que toca hoy, 13 de marzo. Milla 52, día 4. Queda apuntado.» / "Today's ration, March 13. Mile 52, day 4. It's in the book.", SHALL have "Copiar resultado" among its buttons, and SHALL not offer "Tu oficio", since the day's was dealt; where it has "Copiar la clave" too, because the day has turned, it SHALL leave "Tu pinta" out, for which its row has no room. «Queda apuntado.» / "It's in the book." SHALL stand only once the result has been saved. The same with exactly 1 player, offline.

#### Scenario: Solo, giving up
- **GIVEN** one offline player at mile 20 of a counted daily
- **WHEN** they pick "Abandonar viaje"
- **THEN** the question names mile 20, "Cancelar" has the focus, and confirming shows the summary and, on leaving it, the page of the day with the row "Abandonó en la milla 20"

#### Scenario: Solo, giving up a repetition
- **GIVEN** one offline player in a repeated daily
- **WHEN** they pick "Abandonar viaje" and confirm
- **THEN** the question said only that the trip is lost, and the day's result has not changed
