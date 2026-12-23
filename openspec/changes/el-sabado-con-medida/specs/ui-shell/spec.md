## ADDED Requirements

### Requirement: Saturday on the page of the day
On a Saturday whose trip has not started, "The page of the day" SHALL say, between what it says of the day's oficio and its main button, «Sábado de trabajo voluntario: hoy toca con medida. Ya te anotaron.» / "Volunteer Saturday: today's comes with a measure. They signed you up already." and under it a row with the medida's name and its plain line; under way or ended it SHALL have the row alone. The row SHALL be a button that opens the window «Las medidas» to read only ("Las medidas"), with that one alone; "Volver" comes back to the page with its main button in focus, and nothing is spent by reading. The button's description on the title SHALL be, while today's has not started and no other day's is under way, «Hoy es sábado y viene con medida: La venganza del cangrejo.» / "It's Saturday, and it comes with a measure: La venganza del cangrejo." The party's half of the page SHALL not repeat it, since it is the same; the lobby of the day's trip SHALL have the medida's row under the line of the trip. On other days nothing of this SHALL show, except of a Saturday's trip left halfway, which SHALL say its medida wherever it is offered («Con La venganza del cangrejo.»). With exactly 1 player, offline, the same.

#### Scenario: Solo, before the only try
- **GIVEN** one offline player on the page of a Saturday that has not started
- **WHEN** they read it
- **THEN** they know which medida it is, and one press on its row tells them what it changes and what to do about it, before pressing "Salir solo"

#### Scenario: Solo, on Sunday
- **GIVEN** one offline player who left Saturday's trip on island 3
- **WHEN** they open the page on Sunday
- **THEN** Sunday's trip has no medida, and the one left halfway says which it has

#### Scenario: Solo, the day turns
- **GIVEN** one offline player with the page open at 06:59 UTC on a Sunday, still Saturday's day
- **WHEN** the day turns
- **THEN** the page is Sunday's and says nothing of any medida
