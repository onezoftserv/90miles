## MODIFIED Requirements

### Requirement: Ni muerto
Tomás SHALL ride only the boat, the turtle, the dolphins and the car; a raft, a board or a swim SHALL be refused with his refusal line, and a raft that leaves without him SHALL leave him behind. The one exception is the last island, which offers only rafts (La Esperanza II comes there only for whoever brings Ramón's four traps along): once somebody has insisted there ("He asks to stay"), he SHALL ride whatever vessel has room for him, and its launch prompt no longer names him.

#### Scenario: The raft
- **GIVEN** one offline player with Tomás beside them
- **WHEN** they launch the raft
- **THEN** the launch prompt named him, he calls out one of his two refusals, neither of which speaks of dying, and he is left behind

### Requirement: He asks to stay
A companion with a stay status SHALL take it on reaching the journey's last island, once a run, and ask to stay; while it holds it, it SHALL not walk or board and its badge SHALL say "Se quiere quedar". A talk SHALL insist: the status goes and every living player loses the companion's insist morale (Tomás: 20). What insisting buys is the trip: from then on the companion SHALL board the party's way off that island whatever vessel it is, within its seats, and his answer says so ("Voy, y hasta en balsa"). A route that takes the last living players off the island while it holds the status SHALL let it stay (STAYED, `companion_<id>_stayed`), with no morale cost.

#### Scenario: Insisting
- **GIVEN** one offline player with Tomás on the last island, asking to stay
- **WHEN** they talk to him
- **THEN** they lose 20 morale, he says that he will come "y hasta en balsa", the raft's launch prompt names nobody, and he boards the raft with them

#### Scenario: Letting him stay
- **GIVEN** one offline player with Tomás on the last island, asking to stay
- **WHEN** they leave without insisting
- **THEN** he waves them off and his fate is STAYED on every peer

### Requirement: What a companion needs
Each peer SHALL work out a companion's need from its state and the NPC's companion data, taking the first that holds:
- gone (not alive);
- fled into the water from a squad;
- asks to stay (an active status that keeps it on the island);
- cannot swim (an active status with `carried_on_crossings` and nothing that cures it): it needs a seat on a crossing, and the line says that, never that it cannot walk;
- a cure (an active status with cure items, named by the items' own names);
- a night's rest (an active status only a night's rest cures);
- water (it has meters and its thirst is at or under the tuning's line);
- food (it has meters and its hunger is at or under the tuning's hunger line);
- hurt (it has meters and its health is at or under the tuning's percentage of its cap);
- out of its daily pills;
- frightened by a fire at night;
- a dry flask (it carries a flask and the flask is empty);
- else nothing.

The lines and the thresholds SHALL be data in `companion_badge_tuning.tres`, in Spanish and English.

#### Scenario: Thirst before wounds
- **GIVEN** a companion both thirsty and hurt, with no status
- **WHEN** the need is worked out
- **THEN** it is water

#### Scenario: Hunger between thirst and wounds
- **GIVEN** a companion hungry and hurt, with full thirst and no status
- **WHEN** the need is worked out
- **THEN** it is food, and the line reads "Tiene hambre"

#### Scenario: A status an item cures
- **GIVEN** a companion with an active status cured by aloe
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe by its item name

#### Scenario: No meters
- **GIVEN** a companion whose data says it has no meters
- **WHEN** its thirst, hunger and health read 0
- **THEN** it needs nothing

#### Scenario: An ankle that aloe mends
- **GIVEN** one offline player with Dayana, whose broken ankle halves her walk and keeps her out of the water
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe and the rag; not "can't walk", which hid what mends her

### Requirement: Favours asked in turn
A favour after an NPC's first that has `<quest>_active` lines SHALL be asked in turn: the favour asked in turn is the first open favour after the first, in the NPC's list order, that has `<quest>_active` lines, and only once the first favour is done. A favour that one of the NPC's spawn rules lays for SHALL be asked in turn only on an island where the rule standing the NPC lays for it; elsewhere it is neither offered nor reminded of, and a player who carries what it asks still pays it. The talk that pays a favour SHALL play its `<quest>_done` lines and then, when a favour is now asked in turn that this player has not heard, that favour's `<quest>_offer`. A later talk of a player who has not heard the offer of the favour asked in turn SHALL play that offer in place of a chat line and closing line. Once a player has heard it, their talks SHALL play a chat line and then one line of its `<quest>_active` while it is open. Once no favour is asked in turn and the first favour is done, the closing line SHALL come from the `<quest>_after` of the last done favour in list order that has `_after` lines and that no rule lays for on another island only, else from the first favour's: those lines may point at what stands where the favour was done. A favour with no `_active` lines SHALL never be asked in turn and keeps the rules of "Later favours". Each player hears an offer once; whether anyone in the party heard it is kept for the run on the host. Solo: one player hears every offer and pays every favour alone. Co-op: any player may pay it, once, for the party, and each player hears the offer themselves.

#### Scenario: Solo, the traps are asked after the wood
- **GIVEN** one offline player who has met Ramón and holds 2 driftwood
- **WHEN** they hand him the wood
- **THEN** the talk plays `ramon_la_nasa_done` and then `ramon_las_nasas_offer`

#### Scenario: Solo, then the traps are open
- **GIVEN** that player after that talk, holding no traps
- **WHEN** they talk to him again
- **THEN** the talk is one `chat` line and one `ramon_las_nasas_active` line

#### Scenario: A teammate who was not there
- **GIVEN** a party in which one player paid *La nasa* and another player has met Ramón but not heard the traps
- **WHEN** the other player talks to him
- **THEN** their talk is `ramon_las_nasas_offer`, and their next talk ends with a `ramon_las_nasas_active` line

#### Scenario: Before the wood, nothing is asked
- **GIVEN** a player who has met Ramón with *La nasa* open
- **WHEN** they talk to him again
- **THEN** the talk is one `chat` line and one `ramon_la_nasa_active` line, as before

#### Scenario: A favour taken by hand is never asked
- **GIVEN** a player after *La nasa* and *Las nasas* are done, with *La foto* open
- **WHEN** they talk to Ramón on the first reef
- **THEN** no line of `ramon_la_foto_offer` plays and the closing line comes from `ramon_las_nasas_after`

#### Scenario: Solo, no traps on the last cay
- **GIVEN** one offline player who meets Ramón on the last cay
- **WHEN** they mend his trap and talk to him again
- **THEN** he thanks them, asks for no traps, and the later talk closes with a `ramon_la_nasa_after` line

#### Scenario: Asked on the reef, met again on the last cay
- **GIVEN** a player who heard *Las nasas* on the first reef and did not pull them
- **WHEN** they talk to Ramón on the last cay
- **THEN** he does not remind them, and four traps they carry would still pay the favour

#### Scenario: The traps done, met again on the last cay
- **GIVEN** one offline player who pulled the four traps on the first reef
- **WHEN** they talk to Ramón on the last cay
- **THEN** the talk closes with a `ramon_la_nasa_after` line, and none about a boat that waits by those traps

### Requirement: La señora del cayo
On half the runs she SHALL stand by a palm on island 1. Her talk SHALL end with the stories the party has not told her yet, whichever way she greets (a stranger, somebody she knows from another run, or with news to give), of three: the barrio, why they leave, who stays. Telling one gives the teller one cup of rain water and her answer, and hides it for the whole party for the run. With all three told she only chats. With exactly 1 player, offline, that player may tell all three.

#### Scenario: Solo, three stories
- **GIVEN** one offline player at her palm
- **WHEN** they tell the three stories
- **THEN** they hold three cups of rain water, none can be told again, and her next talk offers none

#### Scenario: Solo, an old acquaintance
- **GIVEN** one offline player whom she has met in another run
- **WHEN** she greets them as somebody she knows
- **THEN** the greeting ends with the three stories, each for a cup

### Requirement: The daily pill
A companion with a daily item SHALL carry a count of it (`doses` in the state contract: an int; absent means none), synced to every peer; Doctor Alfredo SHALL join with 3 `pastillas_vencidas` and hold at most 7. At each dawn ashore with the party the host SHALL take one, or with none take 20 health; while it has none it SHALL not heal by itself and its badge SHALL say "Sin pastillas". A player holding the item SHALL hand one over through its talk point; a "there is not one left" that the companion had still to say is then dropped. Mirta and Tito SHALL sell the pills.

#### Scenario: Out of pills
- **GIVEN** one offline player with the doctor and no pills left
- **WHEN** dawn comes
- **THEN** he loses 20 health, says so, and his badge asks for pills

#### Scenario: The client hands them over
- **GIVEN** a host and a client, and the client's player holding expired pills beside the doctor
- **WHEN** they talk to him
- **THEN** the host takes one and every peer sees his count rise

#### Scenario: Solo, handed over in time
- **GIVEN** one offline player with the doctor, who has just run out and has not said so yet
- **WHEN** they hand him a pill
- **THEN** he thanks them, and does not say afterwards that none is left

### Requirement: Rosita and the bed
Once the hurricane has passed, one of Rosita's chat lines SHALL offer her bed: "Si 'tás molío, acuéstate en mi cama. Duerme un día entero, que aquí nadie te apura. Mañana sales como nuevo." ("If you're worn out, lie down in my bed. Sleep a whole day, nobody's rushing you here. Tomorrow you'll leave good as new."). Once any player of the run has slept a whole day in the family's bed (the run flag `cama_familia_dormida`, set by the host and told to every peer), her talk SHALL say "¿Ves? Un día en mi cama y cualquiera sale como nuevo. Quédate, mijo. Aquí no hay cola, ni libreta, ni CDR. Na' más el ciclón, y ese avisa." ("See? A day in my bed and anybody's good as new. Stay, mijo. No lines here, no ration book, no block committee. Just the hurricane, and that one warns you first."). It SHALL then end on the chair: "Esa silla de afuera no es de nadie. El que se sienta, se queda: aquí se le acaba el viaje. Y si vienen varios, se sientan to's o ninguno, que yo no parto familias." ("That chair outside is nobody's. Whoever sits, stays: the journey ends here. And if there's more than one of you, everybody sits or nobody does: I don't split up families."). Any of the party may have slept there, so she speaks of the bed and not of the one who hears her. Her words SHALL change nothing in the run: only the chair does ("The chair on the family's porch"). Solo: the one player hears the offer and, after their day in the bed, the invitation.

#### Scenario: Solo, the offer and the invitation
- **GIVEN** one offline player on the storm key after the hurricane, who has met Rosita
- **WHEN** they talk to her until she has said each of her lines, then sleep a whole day in the bed and talk to her again
- **THEN** her lines before included the offer, and her talk after says the invitation and ends on the chair

#### Scenario: Before the storm passes
- **GIVEN** one offline player on the storm key while the hurricane is warned
- **WHEN** they talk to Rosita
- **THEN** none of her lines offers the bed

### Requirement: Out of the hurricane's sea
On an island where a hurricane comes, nobody SHALL be placed on ground its sea will cover: no standing NPC, nor a balseros camp's mates, pile or raft. From the warning until it passes, a camp that sees a player calls the storm out instead of its hail, *los otros balseros* and *los del motor* greet and chat about it (before, during and after), and no mate walks out while it blows. Other islands place their people as before. The same for one offline player as for four.

#### Scenario: Solo is warned by the camp
- **GIVEN** one offline player landing on the storm cay with a camp on it
- **WHEN** the camp first sees them
- **THEN** it calls "¡Eh, familia! ¡Hay ciclón! ¡Busca techo!", and everybody and everything of it stands above the third step of the sea

#### Scenario: Nobody goes for coconuts in it
- **GIVEN** the hurricane blowing by day
- **WHEN** a mate's next trip is due
- **THEN** nobody walks out until it has passed

### Requirement: Una persona es una persona
Solo is a first-class mode, so the game's Spanish SHALL speak to the player as one person: *tú*, and Caridad's *usted*. This covers what the people of the cays and the companions say, the HUD's notices, the crossing's lines and every description. A line SHALL say *ustedes* only in a variant for a party of two or more (`PLAYERS_AT_LEAST`), when it truly speaks to several (El Chino signing off to his listeners, a balsero shouting to his own people), or when it is official (a loudhailer, a radio station). In co-op each player reads or hears the line as said to them, so the same words serve one player and four. With exactly 1 player, offline, no line speaks to a crowd.

#### Scenario: Solo, what a lone player hears
- **GIVEN** every line of every talk, less those in a state or a line for a party of two or more
- **WHEN** they are read in Spanish, the clean variants included
- **THEN** none says *ustedes* or gives an order to several, except the lines that do speak to several

#### Scenario: Solo, the notices
- **GIVEN** one offline player who sees the drone, ties the family's boat and gets a reading from the GPS
- **WHEN** each notice shows
- **THEN** it asks "¿Lo saludas o te escondes?", says "el dueño te saca de aquí" and "ya sabes dónde 'tás"

#### Scenario: Caridad, one teacher to another
- **GIVEN** one offline player whose background is *Maestro*, alone, holding the two drums
- **WHEN** they hand them to Caridad
- **THEN** she gives the medal "de colega a colega", and speaks of nobody else's teacher

### Requirement: Caridad at the keeper's house
Caridad (`npcs/caridad.tres`) SHALL stand at the keeper's house (POI `keepers_house`) of the lighthouse key (chain `lighthouse_caridad`) every time the party lands there, at most once a run, on whichever island of the journey the key is. She is an important NPC with handwritten lines (`dialogue/caridad_talk.tres`): she greets, chats one line a talk after the first, offers *El queroseno* at the first meeting, and greets as a colleague a player who is a *Maestro* and whom she has never met. Her look is her own: an old woman in the naval academy's faded navy, grey-white hair in a bun. Her voice is formal and precise, never swears (so her lines need no clean variant), says "¡Mira que tú eres bruto!" with love, corrects how people speak, and quotes José Martí with his own words only, never invented ones. The first meeting writes one line about her in the player's libreta, picked from the run seed and the player's slot. Solo: one player meets her, hears every line and gets the libreta line.

#### Scenario: Solo, she is home
- **GIVEN** one offline player on a journey whose second island is the lighthouse key
- **WHEN** the party lands on that island
- **THEN** Caridad stands within 2 tiles of the keeper's house's cell, and talking to her plays her greeting and then `caridad_el_queroseno_offer`

#### Scenario: Not on another island
- **GIVEN** a journey with no lighthouse key
- **WHEN** the party lands on each of its islands
- **THEN** Caridad stands on none of them

#### Scenario: A colleague
- **GIVEN** one offline player whose background is *Maestro* and who has never met her in any run
- **WHEN** they meet her
- **THEN** her greeting is the Maestro's own greeting

## ADDED Requirements

### Requirement: Under his eye Ramón goes by the day all the same
While inspector Garrido watches Ramón, the words that replace Ramón's own SHALL be chosen by the same conditions as his own are: under a red tide the watched thanks for the mended trap SHALL say not to eat the lobster here, and not to eat it before the inspector looks. The same with exactly 1 player, offline.

#### Scenario: Solo, red tide and the inspector
- **GIVEN** one offline player on Ramón's reef under a red tide, with Garrido there and not bribed
- **WHEN** they hand Ramón the wood
- **THEN** he says, in a low voice, to keep the lobster for a cay with clean water

### Requirement: Caridad introduces herself once
Caridad's greeting for a *Maestro*, in which she says who she is, SHALL be for a player she has never met. A *Maestro* she knows from another run SHALL be greeted as anybody she knows is; the medal goes to any *Maestro* all the same, in words that do not count on that first greeting. The same with exactly 1 player, offline.

#### Scenario: Solo, a second run as a Maestro
- **GIVEN** one offline player, a *Maestro*, who met Caridad in an earlier run
- **WHEN** they talk to her for the first time in this one
- **THEN** she greets them as somebody she knows, and hands over the medal when the lamp is filled

### Requirement: Marisol refuses a swim as a swim
A swim that leaves without Marisol SHALL be refused in words about swimming that say what she waits for (a raft), and not in those for a vessel she will not climb on. The same with exactly 1 player, offline.

#### Scenario: Solo, the buoy lane
- **GIVEN** one offline player with Marisol beside them
- **WHEN** they leave by the swimmers' way
- **THEN** she calls out that seven months along she does not swim, and that she waits for the raft
