## MODIFIED Requirements

### Requirement: Felo and his business
In one run of two (data), by the run's number alone and never at number 0, Felo SHALL stand under the fourth palm of island 1, in either of its drawings, with a painted sign to one side of him and, two tiles to his other side, the one big thing his business left: the barber's chair, the bike with no wheels, the mattress, the toilet, the yacht backdrop, the bust, the Russian fridge or the plaster cake, each as likely. The highest of one roll a business decides it, so a business added later takes its share and moves nobody else. The sign SHALL be read as every sign is, off his own press, and says what the business was and that it is closed. His first talk with a player in a run SHALL greet them, say the three lines of his business (what he was, what came of it, and what the thing does on a raft), who ordered the thing and that whoever orders pays best, if anybody did ("Somebody ordered it"), and the two of the offer (leave it by the raft; tie it down). Later talks SHALL be his chat, one line at a time, another line once the thing is more than 3 tiles from where he laid it, and what he has to say of the weather when "Word gets round" gives him some. He gives nothing, asks for nothing, trades nothing and joins nobody. He SHALL remember a player from earlier runs as "NPC memory" says, in three ways that take turns. The words are in `lines.md`. With exactly 1 player, offline, the same man, sign and thing.

#### Scenario: Solo, one run of two
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** he is there in 49 to 51 of 100, in the same numbers as with six businesses, each of the eight in 5 to 8 of 100, the same number always gives the same answer, and number 0 gives nobody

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
