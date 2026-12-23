## MODIFIED Requirements

### Requirement: The passenger at the arrow
The passenger the number deals to an island ("Somebody wants a lift" of `journey`) SHALL be there from the first moment, beside the arrow post: once El amarillo has his cell, on the first that is free and dry of the six that `docs/v2/art/hay-puesto.md` lists round the post, two or three from it, where he hides neither the board nor anybody, or else on the nearest; never on the post's own, never where something to pick up lies, and never where the post, the man, the raft or its work point would lose the press. He is placed after everybody else of the island, so nobody moves for him; the man with the pig has the pig on the same cell, as the courier has his stack and the inspector his briefcase, and he and the courier take first a place whose next cell out is free too; the exes take two such cells, the first of those places whose next cell out is free and that one, or else the nearest to the first, and sit with their backs to each other. He joins nobody, trades nothing, cannot be fought or hurt, and is neither a companion nor counted as one.

He SHALL sit on the ground while the arrow points anywhere but his island, the needle included, and stand while it points there; every peer reads that from the heading, with nothing sent. When the first player comes within 6 tiles he SHALL call out once. When the arrow is moved while the party is there, by a player's hold or by a vote ("A show of hands at the arrow" of `journey`), he SHALL say aloud what he thinks of it, 3 s later if El amarillo has just read the minutes: one line for his way and one for any other (of the exes, he says the first and she the second), each once an island at most, and none for a heading that was already there when somebody lands, joins or comes back. To a party that lost a player or a companion on the island before or on the way here he SHALL not call out nor speak at a turn, and his first talk begins with where he is going. The words are in `lines.md`.

He SHALL be gone as the first crossing that carries him leaves ("A passenger aboard" of `crossing`), wherever on the shore it leaves from; nobody waits for him to walk. If the party leaves some other way he stays, sitting, with nothing lost and nothing said. With exactly 1 player, offline, the same.

#### Scenario: Solo, he sits and he stands
- **GIVEN** one offline player on island 2, the arrow on the reef and the man with the pig bound for the mangrove
- **WHEN** they turn the arrow to the mangrove, back to the reef and to the mangrove again
- **THEN** he is on his feet, then sitting, then on his feet; he shouts "¡Ese es el rumbo! ¡Arriba, Treinta y Uno!" and "Na', nos sentamos. Él no tiene apuro: enero 'tá lejos." once each

#### Scenario: Solo, already his way
- **GIVEN** one offline player who lands on an island whose arrow points where the groom is going
- **WHEN** they come near without touching the arrow
- **THEN** he is standing, he calls "¡Psst! ¿Hay puesto? Sin fotos, por favor." once, and says nothing about the heading

#### Scenario: Two hands up
- **GIVEN** a party of two and El amarillo on island 3, the arrow away from the groom's island
- **WHEN** both vote for the groom's island and the minutes are read
- **THEN** 3 s later he is on his feet and shouts "¡Dale, antes de que me enfoquen!" once

#### Scenario: Solo, the press is still each one's own
- **GIVEN** one offline player who lands on 24 islands where a passenger waits
- **WHEN** they stand beside the post, El amarillo, the passenger, the raft and its work point
- **THEN** each has a place from which the press is its own

#### Scenario: Solo, left behind
- **GIVEN** one offline player on island 3 with the man who knows, who leaves by swimming
- **WHEN** they land on island 4
- **THEN** he is not there, nothing speaks of him in the libreta, and no meter moved because of it

#### Scenario: Somebody comes in late
- **GIVEN** a party on island 3 that turned the arrow to the passenger's island a minute ago
- **WHEN** a player joins
- **THEN** they see him standing, and no bubble of his about the turn

#### Scenario: Solo, back to back
- **GIVEN** one offline player who lands on an island where the exes wait, the arrow pointing the other way
- **WHEN** they come near and turn it to the exes' island
- **THEN** the two were sitting back to back, she called "¿Hay puesto? Dos. Y que no sean juntos.", and at the turn both stand up and he says "¡Por ahí! ¡Dile que recoja lo de ella!"

### Requirement: What a passenger says
The first talk of a player with a passenger SHALL be, in this order: his greeting, where he is going, what he needs or does, and his word on the arrow as it points now. The greeting is the one for whoever never carried him, both lines, or for a player whose book says that they landed with him in an earlier run ("A passenger's turn" of `endings-progression`) one of the two for them: the one that player has not read, or read longest ago; after a capture with him aboard each player's next talk is a first talk again, with the line about that in the place of the greeting, once. Any other talk SHALL be one line of his chat, in turns, and his word on the arrow. The groom has another greeting in a run in which the party has already been to the wedding on the beach. The courier and the inspector are the ones whom one may have met at sea ("What each neighbour asks and gives" of `crossing`): to a player whose book says so, in this run or in an earlier one, and who never carried them, the first of the two lines is the one about that. Talking to either of the exes is talking to both: each line is said by the one `lines.md` gives it to, under that one's name. With four companions riding with the party, or three for the exes, that there is no seat takes the place of his word on the arrow.

His talk SHALL name the island and not "this road", because the arrow may turn while somebody reads. Each peer fills in the island's name, in its own language, from the run's number. He never says how to tell a guess from a rock (`crossing`, "The man who knows calls the rocks"), nor what he will pay, and the inspector never says what is in the briefcase. The words are in `lines.md`. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first talk
- **GIVEN** one offline player who never carried the man with the pig, on island 2 with the arrow on the reef, where he is not going
- **WHEN** they talk to him
- **THEN** they read his two greetings, "Nos mudamos, en balsa o bote. En carro se marea. Casa nueva: el cayo del manglar.", what the pig needs, and "Pa'llá no vamos: ahí tengo familia, y la familia tiene caldero."

#### Scenario: Solo, no room
- **GIVEN** one offline player with four companions ashore
- **WHEN** they talk to the man who knows with the arrow on his island
- **THEN** he ends with "Llevas cuatro atrás. Eso no es una balsa: es la Ruta 90 a las cinco de la tarde."

#### Scenario: Two players, two pasts
- **GIVEN** a host who landed with the pig four trips ago and a client who never did
- **WHEN** both talk to his owner on island 3
- **THEN** the host reads "¡Llegó a otro diciembre!…" and the client "Se llama Treinta y Uno de Diciembre…", each in their own language

#### Scenario: Solo, the man in the tube, with a floor
- **GIVEN** one offline player who met the courier at sea on the first crossing of this run and never carried him
- **WHEN** they first talk to him on island 2
- **THEN** he begins with "¿Y esa balsa? Yo era el de la jaba en la cabeza. Ahora viajo en primera: con piso."

#### Scenario: Solo, two who take turns
- **GIVEN** one offline player who never carried the exes
- **WHEN** they talk to him
- **THEN** they read her first line under "La ex", his under "El ex", where the two are going, how a message is carried, and the word on the arrow

### Requirement: The passenger pays
On the island after a crossing he landed from, the passenger SHALL be on the nearest free dry cell to the first living player of those who rode with him, and 2.5 s after the landing, once the fade has gone, say aloud the line for how the trip went ("How the trip went" of `crossing`) and leave what he owes on the sand at that player's feet, where anybody may take it:

| | good | fair | poor |
| --- | --- | --- | --- |
| the man with the pig | a cup of well water and a mango | a mango | nothing |
| the man who knows | a compass and 2 coconuts | a coconut | nothing |
| the groom | 2 party boxes | a party box | nothing |
| the courier | 3 coconuts | a coconut | nothing |
| the exes | the empty cooler and 2 coconuts | 2 coconuts | nothing |
| the inspector | 2 mangoes and a lobster | a lobster, and a mango too if nobody looked | nothing |

A poor trip SHALL be worth 4 Ánimo to every living player within 8 tiles of him, and all the amounts are data. With the groom, his bride stands beside him and answers him. The exes stand on two cells side by side, and the second line, where there is one, is said 3 s after the first by the other. For the inspector a fair trip has two lines, by whether somebody looked; and on an island where the fisheries inspector stands and has not been bribed that day, the first thing he says to whoever talks to him after he has paid a lobster is the one about him. He pays once, asks for nothing, offers no choice and stays until the party goes on, or is caught there, with two lines to say in turns. A run put down on that island and gone on with SHALL find him there and what he owed laid once more, like the landing's own things. If a player or a companion of the run was lost on that crossing or on the island before it, he SHALL lay what he owes and say only his line for it (`lines.md`), which says that somebody is missing and laughs at himself and never at the death; the bride says nothing, each of the exes says their own, and to whoever talks to him after that he has the one line for it. If nobody who rode with him is left, while others of the party live, he sits on the ground by the nearest of them, says the same, and has nothing to lay. With exactly 1 player, offline, the same.

#### Scenario: Solo, not one squeal
- **GIVEN** one offline player who lands on island 3 with the pig, who never squealed
- **WHEN** 2.5 s have passed
- **THEN** his owner says "Ni un chillío en to' el viaje. Toma: es el agua y la merienda de él." and a cup of well water and a mango lie at the player's feet

#### Scenario: Solo, hoarse
- **GIVEN** the same player after a crossing in which the pig squealed twice
- **WHEN** they land
- **THEN** he says "Llegó ronco, pero llegó, y en diciembre eso vale. Mira: te 'tá dando la pata.", nothing is laid on the sand and their Ánimo rises by 4

#### Scenario: Solo, the bride
- **GIVEN** one offline player who lands with the groom
- **WHEN** he has said his line
- **THEN** she says "¿Tú aquí? ¡Pero si la que se escapó fui yo!"

#### Scenario: Solo, put down on that beach
- **GIVEN** one offline player who took the mango, ate it and closed the game on that same island
- **WHEN** they go on
- **THEN** the island begins from its landing: he is there, the mango lies on the sand, and the player is as hungry as they landed

#### Scenario: Somebody is missing
- **GIVEN** a party of two on two rafts, of whom the one who rode with the man who knows died on the way
- **WHEN** the other lands
- **THEN** he sits beside them, says "Ya sé quién falta. Ojalá no supiera. Siéntate, que hoy el que oye soy yo.", gives nothing, and when he is talked to says "Aquí 'toy. Cuéntame una de las suyas, aunque sea mentira."

#### Scenario: Solo, a companion was lost
- **GIVEN** one offline player who crossed with the groom and with Papo, and whose Papo drowned on the way
- **WHEN** they land with the raft untouched
- **THEN** two party boxes are laid, he says "Ya sé quién falta. Siéntate aquí. El traje es alquilao, pero el hombro es mío.", and the bride says nothing

#### Scenario: Solo, zero violations
- **GIVEN** one offline player who lands with the inspector, having let everything float by and never looked
- **WHEN** 2.5 s have passed
- **THEN** he says "Cero irregularidades. Decomiso a su favor dos mangos y un documento." and two mangoes and a lobster lie at the player's feet

#### Scenario: Solo, a colleague on duty
- **GIVEN** the same player, on a run in which the fisheries inspector stands on that reef
- **WHEN** they talk to the man in plain clothes, and then talk to him again
- **THEN** he says first "Cómase aquí el documento: en este cayo hay un colega que sí está trabajando.", and the second time one of his other two lines

#### Scenario: Solo, a hug from each side
- **GIVEN** one offline player who lands with the exes, who shouted twice
- **WHEN** 2.5 s have passed
- **THEN** she says "La culpa la partimos en tres. A ti te toca el pedazo grande.", 3 s later he says "Ven, que lleva abrazo. Uno de cada lao.", nothing is laid on the sand and the player's Ánimo has risen by 4
