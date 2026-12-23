## ADDED Requirements

### Requirement: Somebody ordered it
In a run whose number deals Felo, the same number SHALL say who ordered his thing: El Loco, Mirta, Tito, Caridad or the tourist, on island 3, 4 or 5, or nobody. It SHALL be somebody who stands on one of the two roads of that island by the rules that place them, in the look that island has in this run, whatever roads were taken before; never on the island where the number sends somebody for the raft ("The raft's turn" of `endings-progression`); the island picked first and then the person, each as likely among those there are. Every peer works it out from the number and nothing is sent; a joiner and a kept run have the same answer. A run dealt no Felo has nobody, and so does number 0. With exactly 1 player, offline, the same.

#### Scenario: Solo, who it is
- **GIVEN** 20,000 run numbers that deal Felo
- **WHEN** each is asked who ordered the thing
- **THEN** 1 to 3 in 100 say nobody, each of the five comes in at least 8 of 100, none in more than 35, the same number always gives the same answer, and whoever is named stands there when that road is walked

#### Scenario: Solo, the companions do not change it
- **GIVEN** one offline player with three companions who met this run, and a run where Mirta ordered it on island 4
- **WHEN** they take the road to her
- **THEN** she is there

### Requirement: Whoever would take it
While Felo's thing lies on their island, El Loco, Mirta, Tito, Caridad, the tourist and the other balseros (`otros_balseros`, never `los_del_motor`) SHALL each want it, and say so as the last word of a player's talk with them, whoever chose the rest of it:
- **It lies within 3 tiles of them and nobody has it in their hands:** what they give for it, and two choices ("Choices in a talk"), to give it or "Ni loco".
- **It is almost there** (more than 2 tiles from the raft and within 10 of them, and either farther than 3 or in somebody's hands): that it has to come a little closer and be let go. In every talk.
- **It is anywhere else and nobody has it in their hands:** that they would like it brought, with other words if they ordered it. Each of them says it once a run to each player.

Whoever ordered it gives more; each gives always the same (`design.md`, D10; data). Given, the thing is gone from every peer at once; the goods go to the player who gave it, what does not fit lies at the buyer's feet, and food served there feeds every living player within 8 tiles of whoever gave it. The prices of one who trades come down as with a favour done ("Traders"), and their trade panel opens after, as always. After "Ni loco", or a closed panel, that person makes that player no offer until the thing has been lifted and let go again. If the thing is gone when the choice reaches the host, nothing is paid and they say so; if somebody has it in their hands, nothing is paid and they answer as to "Ni loco".

There is no such last word when the talk's own last line opens choices, from balseros who were robbed, nor from anybody once the thing is sold. Caridad's offer goes before her lesson of the stars, which waits for the next talk as it does behind one of her favours; when the lesson does begin, it is the end of that talk. Where somebody has the party's raft they buy as anywhere: they speak only when spoken to. While a player who does not have it in their hands stands where a press could be for the thing or for somebody with an offer for them, it SHALL be for the person. While every living player on the island has the thing in their hands, the party's stay there SHALL not grow, as while a boat would see the launch. If at high tide no dry way joins the raft site with where one of them stands, that one SHALL take it from wherever it lies on the island. A run that is put down keeps it as everything given to a person. With exactly 1 player, offline, that player drags it, lets go of it and talks.

#### Scenario: Solo, brought to who ordered it
- **GIVEN** one offline player in a run where Mirta ordered it, with the chair on the beach of her reef
- **WHEN** they talk to her, drag it to 2 tiles from her, let go, talk to her again and pick "Dárselo: comida caliente, 2 pescaos salaos y 1 neopreno"
- **THEN** the first talk ended with "Eso que dejaste en la playa es mi encargo. Felo dijo «ya casi» hace tres negocios. Tráelo.", the chair is gone, they have the two fish, the wetsuit scrap and 45 less hunger, her prices are lower, and her trade panel opens

#### Scenario: Solo, to somebody who did not order it
- **GIVEN** the same run, and the party on the rocky cay of island 3 with nobody there for the raft
- **WHEN** the one player brings the chair to El Loco and talks to him
- **THEN** he offers a rum and a rope, and not the flare

#### Scenario: Solo, not a chance
- **GIVEN** the same player with his choices open
- **WHEN** they pick "Ni loco"
- **THEN** he says "Te entiendo. Yo tampoco vendo el radio, y eso que no tiene pilas.", the chair is where it was, a press beside both takes hold of whichever is nearer, he speaks of something else in the next talk, and he offers again once the chair has been moved

#### Scenario: Solo, four tiles short
- **GIVEN** one offline player who let go of the bust 4 tiles from Caridad
- **WHEN** they talk to her
- **THEN** she ends with "Un poco más cerca y lo suelta, por favor. Por la mitad no se aprueba.", and opens no choice

#### Scenario: Solo, the press is hers
- **GIVEN** one offline player standing between the toilet and Caridad, each a tile away
- **WHEN** they press interact
- **THEN** they talk to her and the toilet stays where it is

#### Scenario: Solo, by night with the lesson due
- **GIVEN** one offline player who already knows Caridad, on a clear night, with the bust let go beside her
- **WHEN** they talk to her, pick "Ni loco", and talk to her again
- **THEN** the first talk ends with her offer and the second begins the lesson

#### Scenario: Solo, the drag is not a wait
- **GIVEN** one offline player who lands on island 3 on the raft, with the mattress beside it
- **WHEN** they drag it for 40 s and then stand still for 10
- **THEN** the party's stay has grown by the 10 and not by the 40

#### Scenario: Solo, no dry way
- **GIVEN** a mangrove where at high tide no dry way joins the raft and the tourist
- **WHEN** one offline player swims to him with the bike beside the raft and talks to him
- **THEN** he makes his offer, and given, the bike is gone from beside the raft

#### Scenario: Solo, where somebody has the raft
- **GIVEN** a run whose number sends the clerk to island 4, and Mirta on it
- **WHEN** one offline player brings her the chair while the raft is held
- **THEN** she offers hot food and two salted fish, given, she pays them, and the raft is still held

#### Scenario: Two at once
- **GIVEN** a host and a client who both have Tito's choices open over the same mattress
- **WHEN** the client gives it and then the host picks the same
- **THEN** only the client is paid, and the host reads "Campeón, me 'tás vendiendo el hueco. Ese negocio lo inventé yo."

#### Scenario: Four at the table
- **GIVEN** four players within 8 tiles of Mirta
- **WHEN** one of them gives her the thing
- **THEN** the four have eaten, and one has the two fish

#### Scenario: Four, a friend is bringing it
- **GIVEN** a client who drags the chair 20 tiles from Tito, and the host, who has not talked to him in this run
- **WHEN** the host talks to him, and again once the client has it 6 tiles from him
- **THEN** the first talk says nothing of the chair, and the second ends with "¡Casi, campeón! Dos pasitos más, y suéltalo aquí al lao mío."

### Requirement: What the rest say of the big thing
While Felo's thing lies on the island where they are, El Chino, Tomás and Garrido SHALL have a line of news about it ("Word gets round", topic `tareco`; `lines.md`), told as every other: once a run to each player, never in a stranger's introduction, and over the head of a companion who walks with the party. El Chino and Tomás, standing ashore, tell it only after greeting somebody they already know. None of them takes it or asks for it. It chooses words and nothing else. With exactly 1 player, offline, the same.

#### Scenario: Solo, El Chino aboard
- **GIVEN** one offline player with El Chino in the party who lands on island 3 with the mattress beside the raft and no other news
- **WHEN** ten seconds have gone by near him
- **THEN** he says over his head "Con ese tareco en la playa, socio, a mí ya no me mira nadie. Qué descanso."

#### Scenario: Solo, the inspector
- **GIVEN** one offline player who knows Garrido from another run, on his reef with the toilet on the beach
- **WHEN** they talk to him
- **THEN** after his greeting he says "¿Factura? Todo artículo sin factura se presume desviado. Con factura, también.", and takes nothing for it

## MODIFIED Requirements

### Requirement: Felo and his business
In one run of two (data), by the run's number alone and never at number 0, Felo SHALL stand under the fourth palm of island 1, in either of its drawings, with a painted sign to one side of him and, two tiles to his other side, the one big thing his business left: the barber's chair, the bike with no wheels, the mattress, the toilet, the yacht backdrop or the bust, each as likely. The highest of one roll a business decides it, so a business added later takes its share and moves nobody else. The sign SHALL be read as every sign is, off his own press, and says what the business was and that it is closed. His first talk with a player in a run SHALL greet them, say the three lines of his business (what he was, what came of it, and what the thing does on a raft), who ordered the thing and that whoever orders pays best, if anybody did ("Somebody ordered it"), and the two of the offer (leave it by the raft; tie it down). Later talks SHALL be his chat, one line at a time, another line once the thing is more than 3 tiles from where he laid it, and what he has to say of the weather when "Word gets round" gives him some. He gives nothing, asks for nothing, trades nothing and joins nobody. He SHALL remember a player from earlier runs as "NPC memory" says, in three ways that take turns. The words are in `lines.md`. With exactly 1 player, offline, the same man, sign and thing.

#### Scenario: Solo, one run of two
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** he is there in 49 to 51 of 100, each business in 7 to 10 of 100, the same number always gives the same answer, and number 0 gives nobody

#### Scenario: Solo, the barber
- **GIVEN** one offline player who never met him, on the sandbar of a run dealt the barber's chair
- **WHEN** they talk to him
- **THEN** he says "Felo, pa' servirte. El negocio se acabó, pero la atención sigue.", the three lines of the barber and the two of the offer, and the chair lies two tiles from him whether they talk or not

#### Scenario: Solo, with an order
- **GIVEN** one offline player who never met him, in a run where the tourist ordered the bike
- **WHEN** they talk to him
- **THEN** between the third line of the gym and the offer he says "Esto lo apartó un turista y se fue a ver el manglar un ratico. De eso hace once días." and "Y el que encarga paga más que nadie. Yo nunca he durao lo suficiente pa' cobrarlo.", and in later talks he says neither

#### Scenario: Solo, on the twin bars
- **GIVEN** a run dealt Felo whose sandbar is the twin bars
- **WHEN** the island is built
- **THEN** he stands on the raft's own bar, and there is a dry way from his thing to the raft site at high tide

#### Scenario: Solo, once it is gone
- **GIVEN** one offline player who dragged the chair 10 tiles away
- **WHEN** they talk to him again
- **THEN** he says "Eso, arrástralo. Así empezó mi negocio de mudanzas. Y así acabó."

#### Scenario: Solo, another run
- **GIVEN** one offline player who met him in two earlier runs
- **WHEN** they first talk to him in this one
- **THEN** he greets them with one of the other three greetings, and still says all of what this run's thing does and costs

#### Scenario: Two players
- **GIVEN** a host and a client who each talk to him for the first time
- **WHEN** both talks have ended
- **THEN** each has read the whole of it, and there is still one chair
