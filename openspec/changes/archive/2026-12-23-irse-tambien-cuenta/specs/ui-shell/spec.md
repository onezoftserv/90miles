## MODIFIED Requirements

### Requirement: Abandoning a run
"Abandonar viaje" SHALL ask "¿Abandonar el viaje?" with "Cancelar" focused beside "Abandonar", and a line for the player's role. Confirming ends this player's run. From the second island on, or with their own player dead, they SHALL see what it was worth to them before the title (endings-progression "A run that goes on without its player"), and the line SHALL say that it counts; before that a lone player is told that the run is lost, and it goes to the title with no summary. Solo ends offline. A host closes the game for everyone, and the line says so and, while the run can be left for later, names "Guardar y salir"; their clients show the host-lost screen. For a client the button reads "Salir de la partida", the question "¿Salir de la partida?" and the action "Salir", and the line says that the run goes on without them, that the body waits up to 90 s (30 once the others have crossed), that what is theirs then stays with the run, and that the host is who saves when everybody stops; one who is caught or down SHALL read that, if they still are when the wait ends, they come back without what is theirs, and the last one playing (whoever else is not dead has gone and only their body waits) that the run ends if they do not come back, or that it ends at once if they are down. A client leaves as a disconnect does (coop-networking "Disconnect handling"). "Cancelar", Esc and the gamepad back button return to the menu.

#### Scenario: Solo abandons
- **GIVEN** a solo run, offline, with exactly 1 player, on its first island
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the question said "Este viaje se pierde.", the title shows, no summary was shown, the game is offline, and the simulation is no longer frozen

#### Scenario: Solo abandons further on
- **GIVEN** a solo run, offline, with exactly 1 player, on its second island
- **WHEN** the player picks "Abandonar viaje" and then "Abandonar"
- **THEN** the question said "El viaje se acaba aquí. Te llevas lo que ganaste.", and the summary shows before the title

#### Scenario: Cancel keeps the run
- **GIVEN** a solo run with the confirm showing
- **WHEN** the player presses Enter at once
- **THEN** "Cancelar" was focused, so the menu shows again and the run is kept

#### Scenario: The host abandons
- **GIVEN** a host with a client in a run, on the first island
- **WHEN** the host confirms "Abandonar"
- **THEN** the question said that the run is lost for everyone, and how to go on with it another day where that can be done, the host shows the title and the client shows the host-lost screen

#### Scenario: A client abandons
- **GIVEN** a host with a client named Papo in a run, on the first island
- **WHEN** Papo picks "Salir de la partida" and confirms "Salir"
- **THEN** Papo's game shows the title, and the host's HUD lists Papo as "Desconectado" while his player waits

#### Scenario: A client abandons further on
- **GIVEN** that client on the second island
- **WHEN** Papo picks "Salir de la partida"
- **THEN** the line says that he takes what he won, that his body waits up to 90 s and that what is his then stays with the run, and "Salir" shows the summary with "El viaje sigue sin ti. Si te arrepientes, entra otra vez."

#### Scenario: A caught client abandons
- **GIVEN** that client on the second island, in the guard's hands
- **WHEN** Papo picks "Salir de la partida"
- **THEN** the line reads "Te llevas lo que ganaste. El viaje sigue sin ti. Tu cuerpo te espera hasta 90 s. Si para entonces sigue en el suelo o con la guardia, vuelves sin tus cosas."

#### Scenario: The last one alive abandons
- **GIVEN** a host who is dead and Papo, a client, alive on the second island
- **WHEN** Papo picks "Salir de la partida" and "Salir"
- **THEN** the line said "Te llevas lo que ganaste. No queda nadie más en pie. Tu cuerpo te espera 90 s; si no vuelves, el viaje se acaba.", and his summary says "Sin ti no queda nadie en pie. Si te arrepientes, apúrate."

#### Scenario: A dead client abandons
- **GIVEN** a client whose player is dead in a run that goes on
- **WHEN** they pick "Salir de la partida" and "Salir"
- **THEN** the confirm said that what they won so far counts, and the run summary shows with their end and "El viaje sigue sin ti. Si te arrepientes, entra otra vez."

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. The heat lines name a roof or the water, and never a palm as shade. The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step, and for a sunstroke and a sun burn, and at least three for each other wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. The nth time a player speaks from a set, the variant is (the set's start + the slot's distance + n) modulo the number of variants, a wound's set too, so the same line is never said twice running. The slot's distance is 0, a half, a quarter and three quarters of the number of variants, rounded down, for the look slots 0 to 3, so in a set of four variants or more friends who speak of the same thing at the same time, as many times each, do not say the same words; in a set of eight or more neither do they when one of them has spoken of it once more, which in a set of four to seven holds between the look slots 0 and 1 and between 2 and 3. In a set of fewer than four variants the distance is the look slot, and lines may meet. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

#### Scenario: A solo player gets thirsty
- **GIVEN** a solo run, offline, with exactly 1 player whose meters are full
- **WHEN** their thirst falls to 45
- **THEN** a bubble over their own head shows one of the `thirst_50` lines in Spanish, the one the set starts at, for the show time in the tuning

#### Scenario: Calor counts the other way
- **GIVEN** a host and a client, both on their feet
- **WHEN** the host raises the client's Calor to 60
- **THEN** the host and the client each show the same `heat_50` line over the client's player, and nothing over the host's

#### Scenario: Both steps at once
- **GIVEN** a player at full Salud
- **WHEN** one hit leaves them at 20
- **THEN** they say a `health_25` line and no `health_50` line

#### Scenario: Solo, thirst is what kills
- **GIVEN** one offline player whose thirst has just reached 0
- **WHEN** their Salud falls past 50 and past 25
- **THEN** they say `thirst_0` lines and no `health_50` or `health_25` line

#### Scenario: Solo, many ways to be thirsty
- **GIVEN** a solo player, offline
- **WHEN** their thirst falls below 50 eight times in one run
- **THEN** they say eight different lines, and each step of the other meters has as many

#### Scenario: Solo, the next run goes on
- **GIVEN** a solo player, offline, who said the first four `thirst_50` lines in their first run
- **WHEN** their thirst falls below 50 in the next run
- **THEN** they say the fifth, and the first four come back only once all the others were said

#### Scenario: Solo, a run given up
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines
- **WHEN** they give the run up on its first island, start another and get thirsty
- **THEN** they say the third, and the run given up is not counted

#### Scenario: A guest, alone the next day
- **GIVEN** a player whose profile holds the second to the fifth `heat_50` lines, read as a guest
- **WHEN** they start a run of their own and the sun gets to them
- **THEN** the set starts at the sixth line

#### Scenario: A late joiner
- **GIVEN** a host whose player was burnt twice before a client joined
- **WHEN** the sun burns them again
- **THEN** both screens show the third line of the set

#### Scenario: Solo, burnt twice
- **GIVEN** one offline player
- **WHEN** the sun burns them, aloe cures it, and it burns them again
- **THEN** the second `burnt` line is not the first one

#### Scenario: One friend has it for the second time
- **GIVEN** two friends, one of whom has had a sunstroke before in this run
- **WHEN** both get one now
- **THEN** they say it in different words, and both screens show the same words over the same friend
