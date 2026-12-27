## ADDED Requirements

### Requirement: The party's half of the page
Under the lone player's trip, the page of the day SHALL say how the party's stands, by this table, with its own button; the focus stays on the lone player's button when the page opens.

| The party's trip | What it says | The button |
| --- | --- | --- |
| Not started | «Con tu gente son otras islas. De dos a cuatro balseros.» / "With your people, the islands are different. Two to four players." | «Ir con mi gente» / "Go with my people" |
| Left halfway by this host | «El del grupo 'tá a medias: isla 3, día 4, con Papo.» / "The party's is unfinished: island 3, day 4, with Papo." | «Seguir el del grupo» / "Continue the party's" |
| Repeated and left halfway by this host | what this table says of the day itself (under way in somebody else's game, ended, joined halfway or gone along), and «La repetición del grupo quedó a medias: isla 2, día 2.» / "The party's repeat is unfinished: island 2, day 2." | «Seguir la repetición» / "Continue the repeat"; beside it "Copiar resultado" if there is one |
| This host's, played in another window | «El del grupo 'tá abierto en otra ventana. Si se cerró solo, dale unos segundos.» / "The party's is open in another window. If it closed on its own, give it a few seconds." | none in this half, for today's or another day's; the page asks again every second, as for the lone player's |
| Under way in somebody else's game | «El del grupo se quedó en casa de quien hospedó: allá saben en qué anda.» / "The party's run stayed at the host's place: they'd know how it's going." | none |
| Ended | the row of the result, and «Quien no ha ido puede ir contigo por amor al arte, pero gasta su día.» / "Whoever hasn't gone can go with you for the love of it, but it uses up their day." | «Repetir con mi gente» / "Again with my people"; beside it "Copiar resultado" |
| Joined halfway | the same, with «Entraste a medio camino.» / "You came in halfway." | the same |
| Went along on a repeated one | «Fuiste por amor al arte: el día 'tá gastao y no se apuntó na'.» / "You went for the love of it: the day is spent and nothing went in the book." | «Repetir con mi gente» / "Again with my people" |
| The clock is wrong | nothing: the clock's line above says it | none |

A party's trip of another day in this host's file SHALL stand above, whatever today's own state, as the lone player's does: «El del grupo, del viernes 12 de marzo, sigue a medias: isla 3, día 4.» / "The party's from Friday, March 12 is still unfinished: island 3, day 4.", with «Seguir ese» / "Continue that one". Starting today's, from here or from the lobby, SHALL then ask first, as the lone player's does, and SHALL close the old one at its mile in the host's own days when today's trip starts and not before: a port that is taken, a lobby nobody comes to or "Quitar lo de hoy" leave it as it was. A repetition of another day SHALL stand there in the same way, «La repetición del grupo, del viernes 12 de marzo, sigue a medias: isla 3, día 4.» / "The party's repeat of Friday, March 12 is still unfinished: island 3, day 4.", with «Seguir esa» / "Continue that one"; starting today's SHALL ask with «La repetición del grupo del 12 de marzo se pierde.» / "The party's repeat of March 12 is lost.", and no result changes. A counted one of another day that has just ended or been given up SHALL stand there with its row and "Copiar resultado" until the page is left: «El del grupo, del viernes 12 de marzo, quedó así: Abandonaron en la milla 20.» / "The party's from Friday, March 12 turned out like this: Gave up at mile 20." A guest's day that has just been closed with no result SHALL be told there once: «No viste cómo acabó el del grupo del 12 de marzo, como cuando se va la luz en la novela.» / "You didn't see how the party's run of March 12 ended, like when the power goes out during the novela."

The button SHALL open the lobby with that trip in it. The result to share ("The result to share") SHALL say «grupo de 3» / "party of 3" where the lone player's says «solo» / "solo", and for whoever joined halfway its second line SHALL end with «entró a medio camino» / "came in halfway" as its mark, as `Llegaron 2 de 3, día 6 · Médico · entró a medio camino`. With exactly 1 player, offline, the half is there and says the same: friends come after.

#### Scenario: Solo, nobody to go with
- **GIVEN** one offline player on the page of the day
- **WHEN** it opens
- **THEN** the lone trip's button has the focus, and the party's half says that with friends it is other islands

#### Scenario: One player hosting, yesterday's in the way
- **GIVEN** exactly 1 player, who hosted yesterday's party trip and left it on island 3, its furthest mile 20
- **WHEN** they pick "Ir con mi gente" and confirm
- **THEN** the lobby opens with today's and yesterday's is still kept; when today's starts, with a friend aboard, their day of yesterday says they gave up at mile 20

#### Scenario: Everybody copies
- **GIVEN** three friends whose trip ended with two ashore, serie 3
- **WHEN** Papo, a Médico, copies the result
- **THEN** its first line is "90 MILLAS · Lo que toca hoy, 13 de marzo · grupo de 3 · serie 3" and its second "Llegaron 2 de 3, día 6 · Médico"

### Requirement: The day's trip in the lobby
The host's lobby SHALL have a button «Lo que toca hoy» / "Today's ration" beside "Tengo una clave", but not when it waits to go on with a kept trip nor while a clave is in it; with the day's trip in, it SHALL read «Quitar lo de hoy» / "Drop today's" and the clave's button SHALL not show. Every lobby SHALL say in place of the clave's line:

| When | The line |
| --- | --- |
| It counts | «Lo que toca hoy, 13 de marzo. Cuenta una sola vez. A ti te tocó Médico.» / "Today's ration, March 13. It only counts once. You got Médico (doctor)." |
| One has already been, for whoever has not | «Papo ya fue hoy: este va por amor al arte. No suma, y el día te lo gasta igual. A ti te tocó Médico.» / "Papo already went today, so this one's for the love of it. It doesn't count, and it still uses up your day. You got Médico (doctor)." |
| Several have, for whoever has not | «Ya fueron hoy: Papo, Dayana. Este va por amor al arte. No suma, y el día te lo gasta igual. A ti te tocó Médico.» / "Already went today: Papo, Dayana. This one's for the love of it. It doesn't count, and it still uses up your day. You got Médico (doctor)." |
| The same two, for whoever has been | «Ya fuiste hoy: este va por amor al arte, ni suma ni se apunta. A ti te tocó Médico.» / "You already went today, so this one's for the love of it: it doesn't count and nobody writes it down. You got Médico (doctor)." |
| It is being repeated | «Lo del 13 de marzo, por amor al arte. A ti te tocó Médico.» / "March 13's, for the love of it. You got Médico (doctor)."; for whoever has not been, «Lo del 13 de marzo, por amor al arte. No suma, y ese día te lo gasta igual. A ti te tocó Médico.» / "March 13's, for the love of it. It doesn't count, and it still uses up that day for you. You got Médico (doctor)." |
| It is gone on with | «Lo del 13 de marzo.» / "March 13's." (a repetition: «Lo del 13 de marzo, por amor al arte.» / "March 13's, for the love of it."), and under it the kept trip's own line, which does not hide («Sigue el viaje: isla 3, día 4.» / "The run goes on: island 3, day 4.", and for the host who is missing). Whoever is in its file is told no oficio, since they keep theirs; whoever is not also reads «A ti te tocó Médico.» / "You got Médico (doctor)." and, if they have not been on that day's, «Entras a medio camino, y ese día te lo gasta igual.» / "You're coming in halfway, and it still uses up that day for you." |
| The host is alone, in a new trip or a repetition, and nobody connected is still to be listed again | the line above that fits, and `Lo del grupo es de dos pa'rriba. Si vas por tu cuenta, el tuyo 'tá en el inicio, en «Lo que toca hoy».` / "The party's takes two or more. Going by yourself? Yours is under Today's ration, on the title." |
| The day turned | «Ya cambió el día: esto es lo nuevo.» / "The day changed: this is the new one.", then the line above that fits |
| The guest's clock says another day, in a new trip | the line above that fits, and «Quien hospeda va por el 14 de marzo y tu reloj por el 13 de marzo. Uno de los dos anda perdido.» / "The host is on March 14 and your clock's on March 13. One of you is lost." |

The host's button SHALL not be there until their profile holds a finished run, nor while their clock is wrong ("The day and its trip"). While today's party trip is left halfway on this computer it SHALL be off, with `El del grupo ya 'tá empezado: se sigue desde el inicio, en «Lo que toca hoy».` / "The party's is already under way. Pick it up from the title, under Today's ration." The row "Tu oficio" SHALL not show, since the day's are dealt; «Tu pinta» stays in a new trip's lobby, and a client's SHALL open with it selected (the one exception to "What a client's lobby has selected"). In a new trip's lobby, and in one being repeated from its start, with nobody else aboard "Empezar viaje" SHALL be off (the one exception to "Lobby", where a host can start alone); a trip gone on with SHALL start with whoever is there, the host alone included ("Coming back to the party's run"). A guest SHALL have no button for the day's trip.

#### Scenario: Somebody goes and somebody comes
- **GIVEN** a host, Papo and Dayana in the lobby of the day's trip, in that order, each told their oficio
- **WHEN** Papo leaves and Ñico, who sits after Dayana, joins
- **THEN** Dayana's lobby says the oficio Papo's said, and Ñico's the one hers did

#### Scenario: One player hosting
- **GIVEN** exactly 1 player in the lobby of the day's trip
- **WHEN** they read it
- **THEN** it says that it takes two, and "Quitar lo de hoy" leaves them an ordinary lobby that can start alone

### Requirement: The party's daily in its menus
In a party's counted trip of the day the run menu's questions SHALL say, in place of the lone player's ("The daily in its menus"), what they do to each:

| Who asks | Giving up | Leaving for later |
| --- | --- | --- |
| The host | «La partida se cierra para todos y queda apuntada la milla 20. El intento es como el pan: uno al día.» / "The game closes for everyone and mile 20 goes in the book. Tries are like the ration bread: one a day." | the host's line of any run, and «Y va una tanda más.» / "And it's one more sitting." |
| A guest | «El viaje sigue sin ti y tu intento ya se gastó. Tu balsero espera hasta 90 s; si no vuelves antes de que acabe, no sabrás en qué paró.» / "The run goes on without you, and your try is spent. Your balsero waits up to 90 s; if you're not back before it ends, you won't know how it turned out." | a guest has no such button, as in any run |

After giving up, the host SHALL see the page of the day with the result, once the summary is left in a run that counts; a guest who leaves goes where they go in any run, their summary first from the second island on. In a repeated trip, where nothing counts, the questions are those of a run on its first island, on every one (endings-progression "A trip that does not count says so"). On the summary of a counted trip a guest whom the host's count has not reached SHALL read only «Lo que toca hoy, 13 de marzo.» / "Today's ration, March 13." until it does. With exactly 1 player left aboard, the host, their questions are the host's.

#### Scenario: Papo has to go
- **GIVEN** Papo, a guest in a counted trip at mile 20
- **WHEN** he picks "Abandonar viaje"
- **THEN** the question says that the trip goes on without him and that his try is spent, and names no mile

#### Scenario: One player left aboard
- **GIVEN** a party's counted trip at mile 38 in which exactly 1 player, the host, is left
- **WHEN** they give up and confirm
- **THEN** the page of the day says that the party gave up at mile 38
