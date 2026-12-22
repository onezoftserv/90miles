## ADDED Requirements

### Requirement: Una persona es una persona
Solo is a first-class mode, so the game's Spanish SHALL speak to the player as one person: *tú*, and Caridad's *usted*. This covers what the people of the cays and the companions say, the HUD's notices, the crossing's lines and every description. A line SHALL say *ustedes* only in a variant for a party of two or more (`PLAYERS_AT_LEAST`), when it truly speaks to several (El Chino signing off to his listeners, a balsero shouting to his own people), or when it is official (a loudhailer, a radio station). In co-op each player reads or hears the line as said to them, so the same words serve one player and four. With exactly 1 player, offline, no line speaks to a crowd.

#### Scenario: Solo, what a lone player hears
- **GIVEN** every line of every talk, less those in a state or a line for a party of two or more
- **WHEN** they are read in Spanish, the clean variants included
- **THEN** none says *ustedes* or gives an order to several, except the lines that do speak to several

#### Scenario: Solo, the notices
- **GIVEN** one offline player who sees the drone, ties the family's boat and gets a reading from the GPS
- **WHEN** each notice shows
- **THEN** it asks "¿Lo saludas o te escondes?", says "el marido de Rosita te saca de aquí" and "ya sabes dónde 'tás"

#### Scenario: Caridad, one teacher to another
- **GIVEN** one offline player whose background is *Maestro*, alone, holding the two drums
- **WHEN** they hand them to Caridad
- **THEN** she gives the medal "de maestra a maestro", and speaks of nobody else's teacher

## MODIFIED Requirements

### Requirement: El Chino fears a fire at night
A companion that fears fire SHALL be afraid, decided by the host each step, while it is night and a lit fire burns within its fear range (El Chino: 6 tiles). The companion state contract SHALL carry `afraid` (a bool; an answer without it is not afraid; any other type is no companion), synced to every peer. While afraid it SHALL carry its fear aura (El Chino: −0.1 Ánimo a second within 6 tiles, no company) in place of its own, its badge SHALL say the fire must go out, and a talk SHALL play its fear lines. By day, or with no lit fire in range, it SHALL NOT be afraid.

#### Scenario: A fire by night
- **GIVEN** one offline player at night with El Chino a tile away
- **WHEN** a fire burns two tiles off
- **THEN** he is afraid, the player's Ánimo sinks near him and his badge says "Apaga esa candela"

#### Scenario: A fire by day
- **GIVEN** one offline player by day with El Chino beside a lit fire
- **WHEN** the host steps
- **THEN** he is not afraid

#### Scenario: The client sees the host's fear
- **GIVEN** a host and a client, and a fire lit on the host near El Chino at night
- **WHEN** the host steps
- **THEN** the client's badge shows his fear without the client deciding it

### Requirement: Rosita and the bed
Once the hurricane has passed, one of Rosita's chat lines SHALL offer her bed: "Si 'tás molío, acuéstate en mi cama. Duerme un día entero, que aquí nadie te apura. Mañana sales como nuevo." ("If you're worn out, lie down in my bed. Sleep a whole day, nobody's rushing you here. Tomorrow you'll leave good as new."). Once any player of the run has slept a whole day in the family's bed (the run flag `cama_familia_dormida`, set by the host and told to every peer), her talk SHALL say "¿Ves? Un día en mi cama y pareces otro. Quédate, mijo. Aquí no hay cola, ni libreta, ni CDR. Na' más el ciclón, y ese avisa." ("See? A day in my bed and you're like new. Stay, mijo. No lines here, no ration book, no CDR. Just the hurricane, and that one warns you first."). It SHALL then end on the chair: "Esa silla de afuera no es de nadie. El que se sienta, se queda: aquí se le acaba el viaje. Pero se sientan to's o no se sienta ninguno, que yo no parto familias." ("That chair outside is nobody's. Whoever sits, stays: the journey ends here. But everybody sits or nobody does. I don't split up families."). Her words SHALL change nothing in the run: only the chair does ("The chair on the family's porch"). Solo: the one player hears the offer and, after their day in the bed, the invitation.

#### Scenario: Solo, the offer and the invitation
- **GIVEN** one offline player on the storm key after the hurricane, who has met Rosita
- **WHEN** they talk to her until she has said each of her lines, then sleep a whole day in the bed and talk to her again
- **THEN** her lines before included the offer, and her talk after says the invitation and ends on the chair

#### Scenario: Before the storm passes
- **GIVEN** one offline player on the storm key while the hurricane is warned
- **WHEN** they talk to Rosita
- **THEN** none of her lines offers the bed
