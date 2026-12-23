## ADDED Requirements

### Requirement: The man at the arrow
In a run the number deals to him ("The small print of a heading" of `journey`), El amarillo SHALL stand beside the arrow post of islands 2, 3 and 4, except the one where the number deals somebody for the raft ("Somebody has your raft" of `escape-routes`), whether that one comes or not. He stands on the free dry cell left or right of the post, first on a side whose next cell out is free and dry too, because he is drawn a little toward it, clear of the board; where neither side has that, beside the post and in the middle of his cell; and with neither cell free, on the nearest free one, the cell below the post the last of all, because from there he hides the paper. He is never on the post's own, never where something to pick up lies, and never where the post, the raft or its work point would lose the press. He is placed after everybody else of the island, so nobody moves for him, and he is on no other island, nor on the secret cay. He gives nothing, asks for nothing, trades nothing, joins nobody, and neither his being there nor a talk with him changes a print or a price.

What he says SHALL be (`lines.md`):
1. In a player's first talk with him of the run, the greeting: the stranger's two lines, or one of the three for whoever met him in an earlier run ("NPC memory"); then "La letra chiquita, que nadie la lee…"; then the prints and his word.
2. In that player's first talk on a later island, or the first after the whole party was caught, an opening; then the prints and his word. The opening is the first that is true: a player or a companion of this run was lost since that player's last talk with him; the whole party was caught since then; what he has for the print their last crossing had; they came by a way that has none; and if none is, how he got there first, in turns. `novedad` has none of its own.
3. In any further talk, the prints and his word, and then one line of his chat or of news ("Word gets round").

*The prints* are one line for each heading, the one the arrow points at first. *His word* is the one for that heading's print; on island 2, that the cutter is included. With the arrow on the needle he SHALL read the prints in the order they were dealt, and that the needle is not on his board takes the place of his word. Once a crossing has left the island he SHALL read only the print of the heading that holds, and say in the place of his word that somebody has already left; if it left after the needle, he says that and reads none.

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

### Requirement: Ramón knows the man in yellow
In a run in which a player has talked with El amarillo, Ramón SHALL have him among his news ("Word gets round"), with one line (`lines.md`). With exactly 1 player, offline, the same.

#### Scenario: Solo, green bananas
- **GIVEN** one offline player who talked to El amarillo on island 2 and has met Ramón
- **WHEN** they talk to Ramón again on island 3
- **THEN** he says "¿El de amarillo? Una vez me montó en un camión de plátanos verdes. Llegamos maduros.", and not a second time in that run
