# 90 Millas — Characters

Every NPC in the game, with backstory, where they appear, what they want, what they give, and how they talk. **AI** marks characters whose dialogue Haiku will generate from a profile in v3 (handwritten until then); **HW** marks handwritten lines.

Voice notes are for the Chatterbox clones and for the Haiku prompt. Satire targets the system and daily life; no invented quotes from real politicians.

A joke has one owner (`leido-en-frio`, 2026-12-23): before writing one, search the game for it. Who keeps which is in `docs/JOKES.md`.

---

## Important NPCs (AI dialogue)

### Ramón, el pescador — AI

**Age:** 61. **Found on:** island 3, the journey's last island and, on two runs in five, the coast cay's cove, docked with his boat *La Esperanza II*.

**In the build today (`first-voices`, 2026-12-08).** Of this entry only a first voice is built. Ramón stands, certain, on the first reef of the journey (island 3) beside the lobster traps, handwritten (v1), with no boat drawn. He has an introduction, lines that rotate, and one favour once a run, shared by the party: 2 driftwood to mend a trap, paid with 1 lobster and 2 rope. The first talk writes a line in the player's libreta. *Las nasas*, *La foto*, *El trato* and the boat came later, in changes of their own.

**Along with you (`vale-la-pena`, 2026-12-22).** On each island, and again every three minutes of a long stay (six at the most), he tosses you a pescado salao or a coconut, by turns.

**La foto (`la-foto`, 2026-12-13).** From island 4 the photo lies as a found page beside his son's blue raft (`balsa_del_hijo`, on an island that stands it) or, failing that, beside an empty raft, once a run. Ramón also waits on the journey's last island, a few cells from the landing. Handed the photo, he gives the fuel drum he was saving, opens the *Nudo del pescador* for every player of the party, and joins for the final crossing as a companion with his own flask and no skill (he never joins on a talk, and no companion lot rolls him). He then has lines in the endings: the beach of *Todos* and *El Niño*, the pier of *Los que llegamos*, his empty chair there (one line if he died, another if he was left on the last cay), and the cutter's deck in *Devuelto*. If the party rode his boat but never brought him the photo, *Los que llegamos* mentions him at the pier. In his lines the son is Rolandito, a made-up name. Since `first-voices`, the ride off the sandbar (`la-esperanza`) and La Esperanza II's cove on the coast cay (`la-caleta`) are built too.

**Las nasas (`las-nasas`, 2026-12-13).** Once his trap is mended, Ramón asks for his four red-buoy traps right after his thanks, and every player hears that ask once. The traps go down only when he asks: in the shallows along the reef within 14 tiles of him, four tiles apart, each hauled in 4 seconds, with a moray two tiles from two of them (no barracuda in v1). Four traps in the bag pay the favour: he takes them, gives 3 rope, and La Esperanza II lies moored on the shore water nearest him. She takes whoever boards and the two standing closest, Ramón sails with her, and the run remembers the trip (`rode_with_ramon`). While the inspector watches he asks and thanks in a whisper. A capture that sends the party back to the first reef lays the traps again while the favour is open, and once it is paid the boat waits there again. **On the mangrove (`ramon-manglar`, 2026-12-13).** When island 3 is the mangrove key instead of the reef, Ramón stands beside the hardwood hammock, the key's dry ground, and his traps go down in the channel shallows by the roots, with the same morays, pay and boat; his lines about the traps say "in the shallows close by" so they fit both islands.

**Backstory.** Ramón fished out of Cojímar for forty years, first for the state cooperative, then for himself when the cooperative had no fuel. In 1994 he watched half his neighborhood build rafts on the beach and he sold them rope. He never left; his wife Nereida was sick and would not go. She died in 2019. His son went in 2021 on a raft Ramón helped build and has not called since. Ramón now fishes the cays "for lobster", which is what he tells the patrols. He is really looking for his son, or for news, or for a reason to stop looking.

**What he wants.** Someone to help him pull his traps (his back is gone), and someone to listen. (Not built: that he recognizes a *Pescador*'s hands and softens faster. He talks to every trade alike.)

**Quests.**
- *Las nasas:* pull 4 lobster traps from the reef (a moray beside two of them). Reward: rope ×3 and a ride to the next island.
- *La foto:* find his son's raft (a wreck on a later island) and bring back the photo nailed inside. Reward: the *Nudo del pescador* keepsake unlock and the fuel he was saving.
- *El trato:* he will take you to the next island for a favor, but *La Esperanza II* holds four and he counts himself. Someone stays or finds another way.

**Changes the ending.** If you bring him the photo, he comes with you on the final crossing and appears in *Todos*. If you took his boat without him, *Los que llegamos* mentions him.

**Voice.** Slow, dry, swears softly and often. Says *mijo* and *compadre*. Every story starts "En el noventa y cuatro…". Hates the word *bloqueo* and will argue it with anyone. At *El pilote* (final sandbar) without Tomás: "Antes, con un pie ahí arriba ya eras americano." — "¿Y ahora?" — "Ahora eres un tipo parado en un pilote." (built, `pies-secos`, 2026-12-21: said from the bar to a player who read the board, in the party or not). Haiku profile: `backend/prompts/npcs/ramon.md`.

---

### La Vieja Caridad, la del faro — AI

**Age:** 78. **Found on:** the lighthouse key (only ever the journey's island 4, on the runs that offer it and go there).

**La farera (`la-farera`, 2026-12-13).** Caridad stands at the keeper's house every time the party lands on the lighthouse key, handwritten (v1). She speaks a teacher's standard Spanish without the spoken contractions (the joke is that she corrects everyone else's); the narrator and the party keep theirs. Her first talk asks *El queroseno*, and two drums go down at that moment in the shallows by deep water within 18 tiles of the house (any drum the party already carries counts; the drums keep every other use, so a party can still keep them for the almendrón). Paid, she lights the lamp (`caridad_lamp`), and if a *Maestro* is standing in the party she gives the *Medalla de la Caridad* too. *La carta* is asked right after: the sealed letter to Octavio Valdés in Hialeah, kept even when its carrier goes overboard. With Doctor Alfredo along (he now also stands at the keeper's house when the party gets there before meeting him anywhere else), his whisper says Octavio died in 2003 and a choice opens: tell her or say nothing, each with her own answer, and closing the choice asks again at the next talk. On the final crossing the lit lamp halves the Gulf Stream's push and her beam sweeps the sea from behind the raft, glinting at night. She has a line in the credits of every ending but *Los que se quedan* while the lamp is lit, met or not, and the letter's line follows in the landings (read at the grave if she was told, kept by a neighbour if not) and in *Devuelto* (it came back dry). Her look is the academy's faded navy with a grey bun.

**When she has died (`la-luz-de-caridad`, 2026-12-21).** On the dark lighthouse (about one in four) nobody is in the house. Her list, written in her own standard Spanish, and the letter to Octavio lie by it, and the party can light her lamp with a jug of its own. Alfredo, if he is there, found her in her bed with her glasses on and the red pencil in her hand. Rodríguez, shown the letter, asks whether she still corrects everybody's spelling; the carrier tells him the house was dark, and he takes off his cap. No line written for her alive is used on that run.

**La lección (`la-leccion`, 2026-12-13).** After the first meeting, a talk with her at night under a clear sky (clear weather, the norte not yet grey) ends with her asking the player to point at Polaris, and the sky opens on their screen when the talk ends: the real northern sky from the Straits (24° N), turning 15° an in-game hour round Polaris, the Dipper drowning under the sea at some hours, Cassiopeia's W opposite it, and the run's faint stars. The arrows walk a highlight from star to star and interact points. Polaris is not the brightest star, which is the test. Her first ask draws the Dipper, the W and a dotted line from the pointers; later asks draw the shapes only. "Three nights" became three finds two in-game hours apart (a run lasts about four days and the key is island 4, so three nights at her side could not be done): a wrong star holds the player an hour and her answer names the mistake (a guardian of the pole, one of the brightest, any other). The run's first find in front of her gives her charts (`cartas_de_caridad`): they chart like the plain charts and "Mirar el cielo" opens the same sky anywhere at night with nothing drawn, so the lesson finishes on later islands and a set passed hand to hand teaches the whole party. The third find lifts Navegación two levels at once and makes it one of that player's own skills for the run (cap five), so a player already at two from the crossings still gets the two levels. By day she says she will test them tonight (once), under clouds that there is no lesson, too soon that the sky must turn. The lesson is not in the endings; the lamp and the medal are.

**Backstory.** Caridad was a navigation teacher at the naval academy in Mariel, the only woman in her year. She taught cadets to read stars for twelve years (twenty would have had her teaching at twelve; she is seventy-eight), then was pushed out after her brother left in the Mariel boatlift in 1980 and she refused to denounce him. She came to the lighthouse "temporarily" in 1991. The lighthouse has not worked since the Special Period; she lights it by hand with a kerosene lamp on nights when she sees rafts. The patrols know she is there and leave her alone; one of them was her student.

**What she wants.** Kerosene, news, and someone who will learn properly. She tests you: she will not give the charts to someone who cannot find Polaris.

**Quests.**
- *La lección:* find Polaris three times, two in-game hours apart (she asks you to point; a mini-game; her charts carry it to later islands). Reward: Navigation skill +2, made the player's own, and the charts.
- *El queroseno:* bring 2 fuel jugs so she can light the lamp. Reward: on the final crossing the lighthouse beam shows you the way through the Straits.
- *La carta:* she asks you to carry a letter to her brother in Miami. He has been dead since 2003. Whether you tell her is a choice; both answers are written.

**Changes the ending.** If you lit the lamp, the final crossing shows her beam and she is in the credits of every ending but *Los que se quedan*. If a *Maestro* is in the party, she gives the *Medalla de la Caridad* keepsake.

**Voice.** Formal, precise, teacher's cadence. Corrects your grammar and then your knots. Never swears, but says *¡Mira que tú eres bruto!* with love. Quotes Martí and then says Martí would have left too. Haiku profile: `backend/prompts/npcs/caridad.md`.

---

### Yunior — AI

**Age:** 12. **Found on:** one island from 2 to 5, never the mangrove or the rocky key, alone, hiding.

**Backstory.** Yunior's mother put him on a raft with his uncle in Santa Cruz del Norte. The raft split in a squall on the first night; he swam to a cay and has been there eleven days eating sea grapes and crabs he cannot cook. His uncle is gone. He has a plastic bag with a passport-sized photo of his mother, a school pin, and a dead phone with a cracked screen that he keeps "charging" in the sun. He is not sad on the outside. He talks constantly, mostly about Messi and about how his uncle will come back.

**What he wants.** To not be left. He attaches to whoever feeds him first.

**Quests.**
- *El teléfono:* find a solar charger (wreck loot). He calls his mother on the final island. Whether the call connects depends on the ending.
- *Tío:* he asks you to look for his uncle. The uncle's body is on a later island. Players can lie or tell him.

**Mechanics.** He eats half rations, cannot swim far, and panics near sharks (morale −10 to everyone). He is small enough to ride the turtle with two adults. He fits anywhere. Small hands find things: on each island, and again every three minutes of a long stay (six at the most), with nothing wrong with him, he tosses you a stick, a coconut, nails, a rag, another coconut or a rope, by turns (`vale-la-pena`).

**Changes the ending.** If Yunior reaches land, the secret ending *El Niño* plays. If he dies, every ending is colder; his death does not select an ending (*Solo* plays only when exactly one person survives).

**Voice.** Fast, loud, Havana kid slang (*asere, qué volá, candela, tremendo*). Swears, then apologizes, then swears again. Explains the offside rule to sharks. Haiku profile: `backend/prompts/npcs/yunior.md`.

**In the build today (`yunior`, 2026-12-13).** Handwritten (v1). He rolls on his own, outside the companion lot: 4 runs in 10, on one island of 2 to 5, on scrub or dune, and he does not count toward the lot's three. A talk gets his greeting and an ask for food; he joins only when a player hands him food he will eat (not raw, rotten or an unknown plant) and follows that player while they are alive and ashore, the nearest player otherwise; whoever feeds him while his feeder is gone takes over. Found at hunger 15, he eats half rations, has 60 health and a 40 flask, takes no seat on any vessel (the full turtle carries him), and every swim crossing is longer than his 12 tiles. A reef shark or El Tigre within 6 tiles of him ashore costs every living player 10 morale, once a shark each landing, and he shouts. Left behind: −20 morale. Arrived, *El Niño* plays (its scene is the endings'); lost, his cracked phone lies on the empty chair in *Los que llegamos* and *Solo* ends on the goal he drew in the cay's sand. In his lines football is "el diez", never a real player. He is drawn from the shared people parts in a sky-blue shirt with a short spiky crop of his own, its bleached tips grown out over dark roots (`caras-propias`), on a boy's body of his own, shorter than the adults on the same feet in every pose (`el-chama`).

**His errands in the build (`los-encargos`, 2026-12-13).** While he travels with the party, a solar charger lies by the next reef's flotsam line (island 3 on) and his uncle's watch by an empty raft (island 4 on), once a run each, for him alone; what the run has not given out by the last cay lies in its wrack (`con-que-cumplir`), so a Yunior found on island 5 can still call home. *El teléfono:* hand him the charger and, on the last island, he gives his mother a missed call: one ring, no credit to talk, but one ring means he is alive. *Tío:* hold the watch out and he is told: it is his, and the one who told him loses 15 morale. Talk to him with it in the bag and you have lied: you keep the watch, he keeps waiting. The truth can come later; the lie cannot come after it. The endings remember: in *El Niño* his phone gets his mother's message, and he wears the watch or leaves word with the shore for a man in a blue cap: he went ahead, and bring the pizza; in *Devuelto* his mother's call reaches the cutter's deck; lost, the empty chair's phone has the charger plugged in. The ending's picture draws that chair (`el-celular`): his cracked phone dark, or lit beside its little solar panel once the charger was his. On the shipwreck reef the watch is on the uncle himself, El ahogado (`el-ahogado`, 2026-12-22), unless an empty raft gave it before.

---

### El Capitán Rodríguez — AI (as antagonist)

**Age:** 44. **Found on:** the guardacostas cutter *Tiburón 3*: on the crossing out of the coast cay, on the next one after a report by radio, and last on the Strait. Speaks through a loudhailer and, if you are captured, face to face.

**Backstory.** Rodríguez grew up in Baracoa, joined the coast guard because it fed his family, and believes about half of what he says over the loudhailer. He has pulled drowned children out of the water and has also pulled living ones back to shore to be processed. His own cousin left in 2022. He has Caridad's old navigation textbook on his bridge; he was her student. He is not a cartoon. He is tired, and he wants his shift to end without anyone dying.

**What he wants.** Quiet. Numbers that look good. To not have to decide.

**Encounters.**
- *El aviso:* the loudhailer is no warning: when it calls, the boat is already giving chase, searching or coming in to land its squad. Nobody goes back.
- *La captura:* when the whole party is caught (a solo player always is), he reads the interception act in formal Spanish ("Acta de interceptación número cuatrocientos doce…") and speaks Baracoa Spanish in person, to one player in the singular and to a party in the plural; a party caught before in the run hears "¿Otra vez? Miren, yo no 'toy pa' esto." One check decides: a captured, standing *Maestro* or *Médico* with morale 60 or more pleads for everyone ("Capitán, con esta corriente usted sabe dónde termina un bote sin rumbo…"), and he "loses" the party at the next cay with everything they carry, once a run and never in a run that stole the squad's dinghy ("El acta dice 'sector sin novedad'"). Otherwise the party is returned to the previous island (left on the same one if it is the first, or if they are caught again before leaving it) without its fire sources ("Las cifras son las cifras. Pa'trás, pa'l cayo de antes."). A party that crossed in the almendrón hears that the car was sunk. The lines are drafts for the voice pass; the scene is `game/resources/dialogue/beat_la_captura.tres`.
- *El trato del capitán:* on a later island, if Caridad's letter is in your inventory, he recognizes the handwriting and lets you pass once.

**El trato (`el-trato`, 2026-12-14).** It plays inside *La captura*: when a captured, standing player carries Caridad's letter, he stops at the envelope, reads "Sr. Octavio Valdés. Hialeah, Florida", and knows the hand from the margins of the navigation textbook on his bridge ("La maestra Caridad, la del faro. ¿Todavía le corrige la ortografía a to'l mundo?"). The carrier answers him, and he hands the letter back ("Guárdala, que esa carta tiene que llegar") and lets the party go on as a passed plea does, with everything it carries; the act says the correspondence was returned to its bearer. Once a run: Marisol's release still comes first, and a Maestro or Médico who would talk the party out pleads instead, so the favour waits for a capture where nobody can. Afterwards a party still carrying the letter hears "Una vez es una vez" and gets the usual outcome. Like every release, on the journey's last island it sets the party down where it was caught (there is no next cay; before, the run ended there with no ending). The final crossing is still *Devuelto*. The endings remember it: in the landings, that night he draws a little star in the margin of her book, like the ones she gave the students who learned; in *Devuelto*, nobody on that boat studied with her.

**Voice.** Official Spanish over the loudhailer, Baracoa Spanish in person. Slogans he does not believe, delivered flat. Haiku profile: `backend/prompts/npcs/rodriguez.md`.

### La teniente Delgado (handwritten, minor)

**Age:** 31. **Found on:** the white American cutter the patrol plane calls in (`la-avioneta`, 2026-12-22). From Hialeah, granddaughter of a balsera who was allowed to stay. She reads the regulations in English and apologizes in Cuban.

**What she wants.** Nobody to drown on her watch, and not to be asked about the rule.

**La captura americana** (`beat_captura_us.tres`): water and food first, then the rule, then the hand-over to Rodríguez, who signs for them and takes them to the island before. She cannot let anyone go and says so; nobody is offered a plea they would always fail. She takes nobody's matches. A party that came in the almendrón hears it was sunk.

---

### Rescued balseros (companions, AI)

Rescued balseros join the party as AI companions. Each one has a need, a skill, and a line in the ending. All of them eat (`la-jama`): hungry, they say so, and they take food from a player's hand, but not raw, rotten or unknown food. Eight exist; one to three appear per run, each on a chance of their own rolled from the run seed, so a run with Marisol and a run with Tomás play very differently.

Every companion is drawn with a head of their own and clothes no player slot or soldier wears (`caras-conocidas`, `caras-propias`): Papo's bald head and grey moustache in mechanic's navy, Dayana's high bun in scrubs teal, El Chino's backwards pink cap and dark glasses in a purple tracksuit, Yusnavy's navy ballplayer's cap over an orange shirt, Tania's curly puff and yellow band over charcoal, Marisol's orange headwrap over a pink dress, Alfredo's white hair and wire glasses over pale blue-grey, Tomás's wide straw hat over a dark green work shirt, and Yunior's spiky crop with bleached tips over sky blue. Yunior is drawn as a boy (`el-chama`): a body of his own, shorter than the adults on the same feet, in every pose. Marisol is drawn seven months pregnant (`la-panza`): in profile her belly stands out in front of her, an arm swung forward stays in front of it, it rests on her lap when she sits, and from the front her shirt's hem dips over it.

#### Dayana — AI

**Age:** 29. Nurse from Holguín, left because her salary bought eight eggs. Found on a reef island with a broken ankle, splinting it herself. **Skill:** heals the party (+health per night, and a little while you are up beside her). **Need:** cannot walk fast until healed with aloe + bandage; needs to be carried on crossings. **Ending:** in *Todos* she is the one who finds a phone and calls everyone's family. **Voice:** blunt, clinical, funny about blood; swears at wounds, not people. Calls everybody *mi amor*, in English too.

#### Papo — AI

**Age:** 52. Former mechanic for the state bus company; built three rafts for other people before building his own. Found alone on a wreck island, repairing the boat you need. **Skill:** builds and repairs twice as fast; aboard, he plugs leaks by himself and beaches the raft with less harm. **Need:** drinks; has a flask and a thirst meter that drains faster. Morale crashes if the flask is empty. **Ending:** in *Los que llegamos* he is the empty chair if lost. **Voice:** tells jokes about the Chevy he kept alive for 40 years; every object is "a thing of nothing, mijo, give me ten minutes."

#### El Chino — AI

**Age:** 34. Not Chinese; from Chinatown in Havana, nickname since school. Sold black-market internet cards (*las tarjetas*) and knows every slogan ironically. Found on a mangrove island hiding from a patrol (built by `el-escondite`: crouched in the roots beside his tarp; a run whose companion lot meets him earlier finds him crouched in the coast cay's brush instead). **Skill:** stealth; patrols take longer to spot the party. **Need:** paranoid; refuses fire at night, which fights the party's heat and morale needs. **Ending:** if saved, he narrates the *Todos* ending credits. **Voice:** fastest talker in the game, ironic slogans, calls everyone *socio*.

#### Marisol — AI

**Age:** 24. Seven months pregnant, from Cienfuegos; her husband was on the raft, and she has not seen him since it flipped: he must be looking for parking, she says. Found on a sandbar under a palm, rationing one coconut a day. **Skill:** none while pregnant, but Rodríguez softens toward a party with her (he releases it on the first capture, once); nobody else treats it differently. On each island, and again every five minutes of a long stay (six times at the most), she tosses you two coconuts she put by, one from her and one from *el polizón*. **Need:** thirst ×1.5, hunger ×1.25 (she eats for two), cannot swim at all, cannot climb; must ride a raft, boat or almendrón (never the board, which dumps its rider). Morale −15 to everyone if she is left behind. **Ending:** in *Todos* the credits say the baby's name. **Voice:** quiet, very funny when she decides to be, calls the baby *el polizón* (the stowaway).

#### Doctor Alfredo — AI

**Age:** 67. Left in 1994, lived in Hialeah for 25 years, came back in 2019 to bury his mother and could not get out again when the borders closed. Found on the lighthouse key arguing with Caridad about Martí. **Skill:** full Médico (identifies every plant, heals 2× Dayana's rate, asleep or up, reads expired medicine). **Need:** heart condition: cannot run or swim; needs a pill each day from the expired-medicine pool or health −20 per day. **Ending:** in *Los que llegamos* he is the one who speaks at the pier if he made it; if he died, his bag of pills is on the empty chair. **Voice:** Spanglish; says "en Hialeah" every third sentence; swears in English, prays in Spanish. Calls people *mijo*; "man" is seasoning, one line in eight at most (`leido-en-frio`, 2026-12-23).

#### Yusnavy — AI

**Age:** 31. Left-handed pitcher, had a tryout with a Dominican academy and never got the visa. Found on the rocky key throwing stones at gulls with frightening accuracy (built by `cada-cual-en-su-cayo`: by the bird colony whenever the run has not met him yet; on some runs he is on a reef cay instead). **Skill:** throws stones himself at a creature that is after somebody (within 6 tiles of him, one every 2.5 s, 3 damage; the party's own throws are no stronger); throws rope to a swimmer 10 tiles out; on each island, and again every three minutes of a long stay (six at the most), he brings down the coconut nobody climbs to and tosses it to you. **Need:** his arm: swimming more than 20 tiles injures it (−skill until rested a night). **Ending:** if he reaches land, the *Pelota firmada* keepsake unlocks for everyone in the party. **Voice:** counts everything in innings; describes sharks as batters.

#### Tania, la bloguera — AI

**Age:** 27. Wrote a blog about the queues (*las colas*) and the blackouts until someone knocked on her door. Found hiding in the observation post on the coast cay, writing on the walls. **Skill:** finds found texts at 2× rate; reads the patrol logbook and predicts the next loop. **Need:** she will not be captured: if a squad lands, she runs into the water (sharks). **Ending:** if she makes it, *El Chino* and Tania narrate the credits together. If she dies, her last wall text is the final screen. **Voice:** fast, precise, every sentence has a hashtag she says out loud.

#### El Viejo Tomás — AI

**Age:** 80. Was on a raft in 1994, was taken to the Guantánamo base and turned back from there for his mother; tried again in 2005 and was returned; this is the third time. Found on the shipwreck reef, sitting in the hull camp like it is his living room (built by `cada-cual-en-su-cayo`: beside the hull whenever the run has not met him yet; on some runs he is at a reef's empty raft instead). **Skill:** knows every chain: reveals all routes on arrival at any island he has been to (all of them). **Need:** walks at half speed; thirst ×1.3; hunger ×0.75 (an old man eats little); refuses rafts and boards (he has seen three break: "Ni muerto.") and will only cross by boat, almendrón, turtle, or dolphins. The car is different: "¿En almendrón? Eso es otra cosa: los carros americanos no se hunden, los hunden." **Ending:** he does not want to reach land: on the final approach he asks to stay on the sandbar. The party can insist (morale −20, he comes, and there even on a raft, because that cay offers nothing but rafts: `hasta-en-balsa`, 2026-12-27) or let him (he waves from the sandbar in every ending). **Voice:** the slowest speaker; every story starts with a year; swears like a sailor and apologizes to Marisol's belly. **The piling.** If the party reaches *El pilote* on the final sandbar, he remembers the old rule and has plans for it: "En el noventa y cinco era tocar tierra y ya. Pies secos." The player who read the board: "Abuelo, eso se acabó en el dos mil diecisiete." He: "¿Y entonces pa' qué me apuran? En ese pilote me cabe el sillón." It fits his wish to stay on the sandbar, and holds when they have already talked him into the trip. Built (`pies-secos`, 2026-12-21): he says it within 8 tiles of that player, once a run.


---

## Minor NPCs (handwritten)

| NPC | Where | What they do |
| --- | --- | --- |
| **Los otros balseros** (random group of 2–3) | Any beach | Compete for coconuts and driftwood. Can be traded with, helped (they join as extras in the ending), or robbed (morale −20, they remember you). Built (`los-otros-balseros`, 2026-12-21): from island 2 to island 5 on half the islands (always in the fishing village, at most twice a run, never on the last), one of them talks and one or two mates stand by a palm beside the pile of what they have (2 tubes, 2 coconuts, 2 driftwood). By day a mate walks out every 45 s for a coconut or the island's driftwood, at most three of each, never under a player's nose, never what a player put down and never while a player is beside that mate. Any of them can be talked to (`con-algo-en-la-mano`, 2026-12-23). Trade with them, bring 2 rope for a tube and 10 Ánimo (*La soga*; they thank you in the credits), or hold *Robarles* 2 s for the whole pile: every player on the island loses 20 Ánimo, and they never trade or talk with the party again. At sea (`la-balsa-de-al-lao`, 2026-12-22) their raft passes one crossing in seven from island 2 on, the same people aboard: *Saludar* from the rail gives everybody 8 Ánimo; helped, 15 and something tossed over; robbed, they row away (−5). Two of them may marry on the village's beach (`la-boda`): whoever attends has them in the credits, and whoever robbed the camp is not invited |
| **La señora del cayo** | Sandbar cay | Elderly woman who never left her first island; sells water for stories. Trades rain cups for a story about where you are from. Built (`la-gente-del-cayo`, 2026-12-22): on half the runs she stands by a palm; three stories (the barrio, why you leave, who stays), each told once by the party for one cup. |
| **El pescador de Miami** | Final chain, on a sport boat | Cuban-American who might pick you up for a fee, a favor, or free "porque mi papá vino en el 94". Built (`el-canal-68`, 2026-12-15): no portrait and no talk; his boat is drawn and its diesel heard on the Strait (`el-bote-del-68`, 2026-12-22). A run that called him on the VHF (channel 68, far chains only), lit the buoy's lamp or the freighter's (`el-farol-del-carguero`) at night, waved at the coast guard drone on a far island (`el-dron`, set piece 9) or won the Miami station's radio contest at El Loco's cave (`el-concurso`, set piece 11) meets him on the Strait in the last patrol's place: a boat with no lights comes alongside where the last stretch starts, tows the raft 20 s of its 30 and lets go short of the reef ("más cerca me cogen a mí"), and asks nothing ("¿Cobrarles? Na', mi papá vino en el 94"). The fee and the favor wait for a currency and a favor to ask. |
| **El loco de la radio** | Rocky key, in a cave | Keeps a shortwave radio alive; tells "news" that is half right, for free. Source of the *Radio fragments* texts. Built (`el-concurso`, 2026-12-15): some nights his radio catches a Miami station's contest (set piece 11), won by the first balsero who calls on the VHF. Built (`la-onda-corta`, 2026-12-15): his radio has had no batteries since the nineties; the truck battery lies in his cave, and dragged beside the radio it gives it power and him a quip («¡Corriente! ¿Ves? Loco no: sin batería.»); tuned, it plays the *Radio fragments*. |
| **Los cubanos de Bahamas** | Storm key | A family who gave up and settled; Rosita, the grandmother, warns you as you land of the hurricane that comes 150 s later, and once it has passed offers her bed, which costs a whole day. |
| **El ahogado** | Shipwreck reef | A body lashed to a raft frame, on the shore by the ship's bow. Carries letters (*Las cartas de la Yuma*) and Yunior's uncle's watch. Built (`el-ahogado`, 2026-12-22): his sister Oda called him Nano; cover him with stones or take the packet and go, and the credits remember which. |
| **Yamilé y Suset** | Mangrove cay, a tourist boat wreck | Two women who were on a sunk tourist excursion. Know the mangrove paths; will guide you for the tarp. Built (`la-gente-del-cayo`, 2026-12-22): Suset is a physics teacher. People on the cay assume they sell themselves to tourists, and the game never says it. For a tarp Yamilé shows the whole key: everyone's map is charted there and its hidden routes are found. |
| **El turista** | Mangrove cay | A sunburned Canadian from the same excursion. Useless, hilarious, has a satellite phone with one bar. Built (`la-gente-del-cayo`, 2026-12-22): Gary lends the phone a minute for a coconut, 12 Ánimo to every player, once a run. |

---

## Animal companions

### Vieja, the loggerhead turtle

Sixty years old, three fishing nets' worth of scars. Found tangled in a ghost net on some reef islands, at any hour. Cut her free (8 s by hand, 3 s with a blade) and feed her 3 raw fish; she then carries two across that one crossing and swims off. Frightened by squalls and shark attacks: she dives, dumping whoever is not tied down. Dig up her nest and she carries nobody on that island.

### The dolphin pod

Six spotted dolphins. Appear at dawn in clear weather; with a *Músico* in the party they take a swimmer from 10 tiles away instead of 6. Swimming inside the pod keeps sharks away for one crossing. Cannot be fed or kept.

---

## Found-text characters (voices in texts, not met)

| Text | Voice | Found | AI |
| --- | --- | --- | --- |
| *La libreta de Ramón* | Ramón's ration-book doodles turned into a log of rafts he sold rope to. Built (`los-papeles-que-faltan`, 2026-12-22): four pages, the last a blue raft with no price | Beside him on island 3 | AI: entries react to your run |
| *El diario del Período Especial* | A teacher in 1993 recording what the family ate each day. Built (`el-diario-y-el-sobre`, 2026-12-15): four handwritten days (the sixteen-hour blackout, milordo for the neighbour, the grapefruit steak, the Chinese bicycle), read one day a read from the inventory | The mangrove's old camp on its hardwood hammock (the camp ruin), once a run | AI: picks days that mirror your hunger (v3) |
| *Las cartas de la Yuma* | A sister in Hialeah writing to her brother, who never arrived. Built (`el-ahogado`, 2026-12-22): four letters from Oda (the hotel sheets, the soap and the sneakers, not even as a joke, tie yourself on) and the one Nano wrote on the back and never sent; read whole, in order | Shipwreck reef, El ahogado | AI: the letter you find references your route (v3) |
| *La lista* | Names scratched on the lighthouse wall by everyone who passed. Built (`los-papeles-que-faltan`, 2026-12-22): someone's copy of them, by the tower | Lighthouse | AI: adds a line about the previous run's dead |
| Bottle notes | Random: jokes, prayers, shopping lists, curses at the sea. Handwritten version built (`las-botellas`, 2026-12-16): one bottle of four papers, beside the first flotsam line | Any beach | AI |
| Wall slogans | Repurposed revolutionary slogans painted on wrecks, bunkers and village houses; invented, never real ones. Each has a reply scrawled underneath in pencil or charcoal ("AQUÍ VIVE UN TRABAJADOR DE AVANZADA" / "Vivía. Avanzó pa'l Norte en una cámara de camión.") | Everywhere | HW |
| Radio fragments | Half-heard broadcasts from Radio Martí, Radio Reloj and a Miami salsa station. The *onda corta* entries added by the lore research use generic stations only: "la emisora oficial", an unattributed 1994 rumor, "una emisora de Miami" (the existing real names are an open item, `docs/reviews/2026-11-05-repo-review.md`). Built (`la-onda-corta`, 2026-12-15), generic stations only: the official station's sports news and its two "abandonos" (`abandono`); a Miami call-in remembering the August 1994 rumor (`la_bola`, with a soft version); the Miami fishing report on the Stream (`el_parte_de_pesca`: "apunta más abajo, que ella te sube"); and a dedicatoria from Hialeah to an aunt in Regla that ends with everyone at sea (`la_dedicatoria`). The run seed picks the first; the rest follow in order | El loco de la radio | HW |
| *Se vende* note | A builder who changed his mind, selling a half-built raft ("Casi nueva, na' más le falta el valor") | The raft-for-sale POI | HW |
| *El sobre de tres generaciones* | A fictional family's papers across sixty years (a letter from 1965, 1980 and the base in 1994, a note from 2017, an unsent visa-lottery form); first names only. Built (`el-diario-y-el-sobre`, 2026-12-15): Carmen's brother Rafael too late for Camarioca, her son Julio landed from Mariel, her grandson Alexis at the base, his note to Daylin when wet foot, dry foot ended, and her form never sent; read whole, in order | Keeper's house, the mangrove's old camp (40% each, once a run) | HW |
| *El fallo del pilote* | A mock official ruling on whether a piling is land, signed by nobody | The piling off the final sandbar | HW |
| Bottle notes and the Special Period diary | Four new handwritten bottle notes (overshot to Carolina, a raft packing list, "ninety miles", a curse at the current) and four diary pages (apagón, milordo, grapefruit steak, the Chinese bicycle) serve as offline fallbacks for the AI versions | Any beach, camp ruin. Built: the four notes in `bottle_note` (`las-botellas`), the four pages in `diario_periodo_especial` (`el-diario-y-el-sobre`) | HW fallback |
