## ADDED Requirements

### Requirement: Felo and his business
In one run of two (data), by the run's number alone and never at number 0, Felo SHALL stand under the fourth palm of island 1, in either of its drawings, with a painted sign to one side of him and, two tiles to his other side, the one big thing his business left: the barber's chair, the bike with no wheels, the mattress, the toilet, the yacht backdrop or the bust, each as likely. The highest of one roll a business decides it, so a business added later takes its share and moves nobody else. The sign SHALL be read as every sign is, off his own press, and says what the business was and that it is closed. His first talk with a player in a run SHALL greet them, say the three lines of his business (what he was, what came of it, and what the thing does on a raft) and the two of the offer (leave it by the raft; tie it down). Later talks SHALL be his chat, one line at a time, another line once the thing is more than 3 tiles from where he laid it, and what he has to say of the weather when "Word gets round" gives him some. He gives nothing, asks for nothing, trades nothing and joins nobody. He SHALL remember a player from earlier runs as "NPC memory" says, in three ways that take turns. The words are in `lines.md`. With exactly 1 player, offline, the same man, sign and thing.

#### Scenario: Solo, one run of two
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** he is there in 49 to 51 of 100, each business in 7 to 10 of 100, the same number always gives the same answer, and number 0 gives nobody

#### Scenario: Solo, the barber
- **GIVEN** one offline player who never met him, on the sandbar of a run dealt the barber's chair
- **WHEN** they talk to him
- **THEN** he says "Felo, pa' servirte. El negocio se acabó, pero la atención sigue.", the three lines of the barber and the two of the offer, and the chair lies two tiles from him whether they talk or not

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

### Requirement: Ramón wants the big thing
Wherever Ramón stands on an island (by his boat on the coast cay, on island 3, on the last bar), while Felo's thing lies there and nobody has it in their hands, the talk of a player with him SHALL end, after whatever he had to say, with his offer for it (the one line more than "Talk order" counts), whose price it names: one rope, two salts and his blessing (10 Ánimo for every living player on that island). It opens two choices ("Choices in a talk"): to give it to him, or "Ni loco". Given, the thing is gone at once from where it lies, wherever that is, the goods go to the player who gave it, what does not fit lies at their feet, and he says he will pick it up. A no changes nothing, and he asks again in the next talk. If the thing is no longer there, or somebody is carrying it, when the choice reaches the host, nothing is paid and he says he came too late. A talk whose own last line already opens choices SHALL not carry the offer. After it, answered or closed, his trade panel opens as always. He makes no offer when he walks with the party, nor in the talk in which he joins it. A swap is kept by a run that is put down as everything given to a person is ("Going on undoes nothing" of `core-services`). With exactly 1 player, offline, the same.

#### Scenario: Solo, on island 3
- **GIVEN** one offline player whose chair lies beside the raft, with Ramón on the same reef, who has met him
- **WHEN** they talk to him, and pick "Dárselo: 1 soga, 2 de sal y la bendición" when it opens
- **THEN** the chair is gone from beside the raft, they have a rope and two salts more and 10 Ánimo more, he says "Déjalo ahí, que yo lo recojo. Que Dios te lo pague, que yo ya te pagué.", and then his trade panel opens

#### Scenario: Solo, by his boat on island 2
- **GIVEN** one offline player with the toilet beside the raft, and Ramón by his moored boat on the coast cay
- **WHEN** they talk to him for the first time
- **THEN** he says what he says of the boat, and then the offer with its two choices

#### Scenario: Solo, not a chance
- **GIVEN** the same player
- **WHEN** they pick "Ni loco", close the trade panel and talk to him again
- **THEN** nothing changed hands, and he offers it again with his shorter line

#### Scenario: Somebody else has just given it
- **GIVEN** a host and a client who both have his choices open
- **WHEN** the client gives it to him and then the host picks the same
- **THEN** only the client is paid, and the host reads "¿Y dónde 'tá? Como siempre, llegué cuando se acabó."

#### Scenario: In a friend's hands
- **GIVEN** a host dragging the toilet along island 3 and a client who talks to Ramón
- **WHEN** the client's talk ends
- **THEN** he makes no offer, and the toilet is still in the host's hands

## MODIFIED Requirements

### Requirement: Choices in a talk
A dialogue state MAY end with one to three choices, each with words in Spanish and English, conditions, effects and the state whose lines follow. When a talk with a standing NPC runs to its last line on the peer of the player who talked, and the state that holds that line has choices whose conditions hold for that player, a choice panel SHALL open on that player's HUD at the NPC: the NPC's portrait and name, one row per choice, and the keys, in a window as wide as its words centred where the talk's card stood. Up and down move the highlight, interact asks the host for the highlighted choice, pause closes the panel and picks nothing; it also closes as the trade panel does (out of reach, downed, the HUD taken). The host SHALL accept the ask only from a player who can act, stands within 3 tiles of it (of the nearest of its people, for a camp), and whose last talk with that NPC ended on that line, for a choice of that line's state whose conditions hold for them; then it applies the choice's effects to that player and the NPC says the choice's next lines to them alone, and that offer is spent (the last of those lines is what a later choice may answer). Any other ask changes nothing. An NPC that trades opens its choices the same way, and its trade panel only once they are over: picked and answered, or closed. Solo: the ask is a local call and the one player picks. Co-op: only the player who talked picks; run flags the choice sets reach every peer.

#### Scenario: Solo, a pick
- **GIVEN** one offline player whose talk ended on a line whose state has two choices that hold for them
- **WHEN** they pick the second
- **THEN** its effects apply to them and its next lines play in their talk panel

#### Scenario: Closing picks nothing
- **GIVEN** that panel open
- **WHEN** the player presses pause
- **THEN** the panel closes and no effect applied

#### Scenario: A client's stale ask is refused
- **GIVEN** a host and a client whose player's last talk with the NPC ended on a line with no choices
- **WHEN** the client asks for a choice of an earlier talk's line
- **THEN** the host applies nothing and says nothing

#### Scenario: Out of reach, or a choice the line lacks
- **GIVEN** a player whose talk ended on a line with choices
- **WHEN** they ask from 4 tiles away, or ask for a choice that line does not have
- **THEN** the host applies nothing and the offer stands

#### Scenario: One pick per offer
- **GIVEN** a player who has picked a choice
- **WHEN** they ask for a choice of the same line again without a new talk
- **THEN** the host applies nothing

#### Scenario: Solo, a trader asks first
- **GIVEN** one offline player whose talk with a trader ended on a line with choices
- **WHEN** they close the choice panel, or pick and read what he answers
- **THEN** his trade panel opens, and it did not while the choices were up
