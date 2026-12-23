## ADDED Requirements

### Requirement: The passenger at the arrow
The passenger the number deals to an island ("Somebody wants a lift" of `journey`) SHALL be there from the first moment, beside the arrow post: once El amarillo has his cell, on the first that is free and dry of the six that `docs/v2/art/hay-puesto.md` lists round the post, two or three from it, where he hides neither the board nor anybody, or else on the nearest; never on the post's own, never where something to pick up lies, and never where the post, the man, the raft or its work point would lose the press. He is placed after everybody else of the island, so nobody moves for him; the man with the pig has the pig on the same cell, and takes first a place whose next cell out is free too. He joins nobody, trades nothing, cannot be fought or hurt, and is neither a companion nor counted as one.

He SHALL sit on the ground while the arrow points anywhere but his island, the needle included, and stand while it points there; every peer reads that from the heading, with nothing sent. When the first player comes within 6 tiles he SHALL call out once. When the arrow is moved while the party is there, by a player's hold or by a vote ("A show of hands at the arrow" of `journey`), he SHALL say aloud what he thinks of it, 3 s later if El amarillo has just read the minutes: one line for his way and one for any other, each once an island at most, and none for a heading that was already there when somebody lands, joins or comes back. To a party that lost a player or a companion on the island before or on the way here he SHALL not call out nor speak at a turn, and his first talk begins with where he is going. The words are in `lines.md`.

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

### Requirement: What a passenger says
The first talk of a player with a passenger SHALL be, in this order: his greeting, where he is going, what he needs or does, and his word on the arrow as it points now. The greeting is the one for whoever never carried him, both lines, or for a player whose book says that they landed with him in an earlier run ("A passenger's turn" of `endings-progression`) one of the two for them: the one that player has not read, or read longest ago; after a capture with him aboard each player's next talk is a first talk again, with the line about that in the place of the greeting, once. Any other talk SHALL be one line of his chat, in turns, and his word on the arrow. The groom has another greeting in a run in which the party has already been to the wedding on the beach. With four companions riding with the party, that there is no seat takes the place of his word on the arrow.

His talk SHALL name the island and not "this road", because the arrow may turn while somebody reads. Each peer fills in the island's name, in its own language, from the run's number. He never says how to tell a guess from a rock (`crossing`, "The man who knows calls the rocks"), nor what he will pay. The words are in `lines.md`. With exactly 1 player, offline, the same.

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

### Requirement: The passenger pays
On the island after a crossing he landed from, the passenger SHALL be on the nearest free dry cell to the first living player of those who rode with him, and 2.5 s after the landing, once the fade has gone, say aloud the line for how the trip went ("How the trip went" of `crossing`) and leave what he owes on the sand at that player's feet, where anybody may take it:

| | good | fair | poor |
| --- | --- | --- | --- |
| the man with the pig | a cup of well water and a mango | a mango | nothing |
| the man who knows | a compass and 2 coconuts | a coconut | nothing |
| the groom | 2 party boxes | a party box | nothing |

A poor trip SHALL be worth 4 Ánimo to every living player within 8 tiles of him, and all the amounts are data. With the groom, his bride stands beside him and answers him. He pays once, asks for nothing, offers no choice and stays until the party goes on, or is caught there, with two lines to say in turns. A run put down on that island and gone on with SHALL find him there and what he owed laid once more, like the landing's own things. If a player or a companion of the run was lost on that crossing or on the island before it, he SHALL lay what he owes and say only his line for it (`lines.md`), which says that somebody is missing and laughs at himself and never at the death; the bride says nothing, and to whoever talks to him after that he has the one line for it. If nobody who rode with him is left, while others of the party live, he sits on the ground by the nearest of them, says the same, and has nothing to lay. With exactly 1 player, offline, the same.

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
- **THEN** he sits beside them, says "Ya sé quién falta. Ojalá no supiera. Siéntate, que hoy el que oye soy yo.", gives nothing, and when he is talked to says "Aquí 'toy. Cuéntame su peor costumbre: es la primera que se extraña."

#### Scenario: Solo, a companion was lost
- **GIVEN** one offline player who crossed with the groom and with Papo, and whose Papo drowned on the way
- **WHEN** they land with the raft untouched
- **THEN** two party boxes are laid, he says "Ya sé quién falta. Siéntate aquí. El traje es alquilao, pero el hombro es mío.", and the bride says nothing

## MODIFIED Requirements

### Requirement: The man at the arrow
In a run the number deals to him ("The small print of a heading" of `journey`), El amarillo SHALL stand beside the arrow post of islands 2, 3 and 4, except the one where the number deals somebody for the raft ("Somebody has your raft" of `escape-routes`), whether that one comes or not. He stands on the free dry cell left or right of the post, first on a side whose next cell out is free and dry too, because he is drawn a little toward it, clear of the board; where neither side has that, beside the post and in the middle of his cell; and with neither cell free, on the nearest free one, the cell below the post the last of all, because from there he hides the paper. He is never on the post's own, never where something to pick up lies, and never where the post, the raft or its work point would lose the press. He is placed after everybody else of the island but a passenger ("The passenger at the arrow"), so nobody moves for him, and he is on no other island, nor on the secret cay. He gives nothing, asks for nothing, trades nothing, joins nobody, and neither his being there nor a talk with him changes a print or a price.

What he says SHALL be (`lines.md`):
1. In a player's first talk with him of the run, the greeting: the stranger's two lines, or one of the three for whoever met him in an earlier run ("NPC memory"); then "La letra chiquita, que nadie la lee…"; then the prints and his word.
2. In that player's first talk on a later island, or the first after the whole party was caught, an opening; then the prints and his word. The opening is the first that is true: a player or a companion of this run was lost since that player's last talk with him; the whole party was caught since then; what he has for the print their last crossing had; they came by a way that has none; and if none is, how he got there first, in turns. `novedad` has none of its own.
3. In any further talk, the prints and his word, and then one line of his chat or of news ("Word gets round").

*The prints* are one line for each heading, the one the arrow points at first. *His word* is the one for that heading's print; on island 2, that the cutter is included; and in a player's first talk with him on an island where somebody waits for a lift ("Somebody wants a lift" of `journey`), the one about that passenger, in the place of his word on the print; on island 2 it comes before the line about the cutter, which is always said. With the arrow on the needle he SHALL read the prints in the order they were dealt, and that the needle is not on his board takes the place of his word, and of the one about a passenger, which then comes in that player's next talk. Once a crossing has left the island he SHALL read only the print of the heading that holds, and say in the place of his word that somebody has already left; if it left after the needle, he says that and reads none.

His talk SHALL never name a price that is not the one the crossing will have. The host sends which lines; each peer fills in the island and the print from the run's number, in its own language. With exactly 1 player, offline, the same.

#### Scenario: Solo, on island 2
- **GIVEN** one offline player who never met him, on the coast cay of a run dealt to him, the arrow on the mangrove with `bajo` and the reef having `crucero`
- **WHEN** they talk to him
- **THEN** they read his two greetings, the small print's line, "El cayo del manglar, por el bajo. Sin tiburones, largo y con yerba.", "El cayo del arrecife, detrás del crucero. Más que recoger y más que esquivar." and that the cutter is included, in that order

#### Scenario: Solo, he got there first
- **GIVEN** the same player, who came from island 3 to island 4 on the raft by the heading with `veril`, having talked to him on island 3
- **WHEN** they first talk to him there
- **THEN** he begins with "¿Viste los tiburones de más? Yo no los pongo. Yo na' más los apunto.", and then reads both prints of that fork and his word

#### Scenario: Solo, asked again after turning the arrow
- **GIVEN** the same player, after the talk
- **WHEN** they turn the arrow and talk to him again
- **THEN** he says the two prints with the new heading's first, his word on that one, and a line of his chat last

#### Scenario: Solo, taken and brought back
- **GIVEN** one offline player who talked to him on islands 2 and 3, and was caught on the crossing out of island 3
- **WHEN** they first talk to him on island 2 again
- **THEN** he begins with "Supe que te cogieron. Y mira, aquí estás. En transporte eso se llama transbordo.", reads the prints, and does not say it again for that capture

#### Scenario: Somebody is missing
- **GIVEN** a party of two that lost one of them on island 3, after both had talked to him on island 2
- **WHEN** the other first talks to him on island 3
- **THEN** he begins with "Ya me dijeron quién falta. Siéntate: hoy la letra chiquita te la leo bajito.", and says nothing of the crossing they came by

#### Scenario: Solo, the arrow on the needle
- **GIVEN** one offline player with both secret pieces, on island 3 beside him
- **WHEN** they talk to him with the arrow on the needle
- **THEN** he reads both prints in the order they were dealt and ends with "¿Seguir la aguja? Ese rumbo no 'tá en mi tablilla. Allá tú."

#### Scenario: Solo, somebody has your raft
- **GIVEN** a run dealt to him whose number deals the clerk to island 3
- **WHEN** its one player walks islands 2, 3 and 4
- **THEN** he stands on islands 2 and 4 and not on island 3, whose arrow has its paper and its two prints all the same

#### Scenario: Solo, a run that is not his
- **GIVEN** a run whose number does not deal him
- **WHEN** its one player walks islands 2, 3 and 4
- **THEN** he is nowhere, the arrow has no small print, and it turns as it always did

#### Scenario: Two players, two pasts
- **GIVEN** a host who met him in an earlier run and a client who never did
- **WHEN** both talk to him on island 2
- **THEN** the host is greeted as a known face and the client as a stranger, and both read the same two prints, each in their own language

#### Scenario: Somebody has already left
- **GIVEN** a party of two on island 4, one of whom has swum off
- **WHEN** the other talks to him
- **THEN** he reads one print, the one of the heading that holds, and says that somebody has already left

#### Scenario: Solo, a word about the pig
- **GIVEN** one offline player who lands on island 3, where the man with the pig waits
- **WHEN** they talk to El amarillo twice
- **THEN** the first talk ends with "El puerco paga pasaje de adulto. Es por el peso." after the two prints, and the second with his word on the print the arrow points at and a line of his chat
