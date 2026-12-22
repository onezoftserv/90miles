## ADDED Requirements

### Requirement: Whose turn it is
When the host's run was chosen ("The host's next number") and holds, for certain, on island 1 or 2, something with a line in the tuning that this profile saw before and that has waited more than 10 trips ("The book of what came out"), the libreta SHALL show one page on the host's own screen after the promise, and after how to play in a run that shows it, headed "¿A quién le toca?" ("Whose turn is it?"), with that thing's line and the trips it waited. The thing and its number SHALL be fixed when the run's number is chosen, before this trip marks anything. With several, the one that waited longest SHALL be named, and on a tie the first in the tuning. Something never seen, something at a fork and the secret cay SHALL never be named. A guest SHALL get no page, nor a run that goes on, nor one whose number was given (the daily, a clave). The page is not written in the libreta. The lines SHALL be:

- the wedding: «Hoy le toca a la boda, que lleva %d viajes haciendo cola.» / "It's the wedding's turn today. It's been waiting in line for %d trips."
- the line at the village well: «En el pozo del caserío hay cola otra vez. Hacía %d viajes que no se formaba, y sigue sin saberse quién la organizó.» / "There's a line at the village well again, the first in %d trips. Nobody knows yet who organized it."
- the raft in the living room: «La balsa de la sala ya casi sale. Llevan %d viajes midiendo la puerta.» / "The raft in the living room is almost out. They've spent %d trips measuring the door."
- Marisol: «Marisol volvió a caer en este banco. Hacía %d viajes que no aparecía, y el polizón sigue sin salir a declarar.» / "Marisol has washed up on this sandbar again, the first time in %d trips. The stowaway still won't come out and testify."
- Tania: «Tania 'tá escondía en el cayo de al lao. Lleva %d viajes ahí, y ya no le queda pared pa' escribir.» / "Tania is hiding on the next cay. She's been there %d trips, and she's out of wall to write on."

#### Scenario: Solo, the wedding comes back
- **GIVEN** one offline player whose book is on trip 25 with the wedding marked 12, and a chosen run whose village holds it
- **WHEN** they stand on the sandbar and the promise's page has gone
- **THEN** the libreta's card shows "¿A quién le toca?" with «Hoy le toca a la boda, que lleva 14 viajes haciendo cola.»

#### Scenario: Solo, Marisol on the first sand
- **GIVEN** one offline player whose book is on trip 25 with Marisol marked 14, and a chosen run where she waits on island 1
- **WHEN** they stand on the sandbar and the promise's page has gone
- **THEN** the card names her with 12, and the book has her on trip 26

#### Scenario: Solo, a surprise stays one
- **GIVEN** one offline player who never saw the wedding, and a chosen run whose village holds it
- **WHEN** the run starts
- **THEN** no page speaks of it

#### Scenario: The guest's screen
- **GIVEN** a host and a client starting a run whose page names Tania
- **WHEN** both stand on the sandbar
- **THEN** the host's card shows the page and the client's does not

#### Scenario: A run that goes on
- **GIVEN** one offline player who left that run on island 1 and goes on with it
- **WHEN** they stand on the island again
- **THEN** no page speaks of a turn
