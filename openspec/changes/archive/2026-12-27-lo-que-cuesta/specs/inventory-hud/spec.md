## ADDED Requirements

### Requirement: A hold says its price
A prompt whose hold takes energy SHALL say how much before it is pressed, the way every effect is written: "Cavar (5 s, Energía -5)". It counts what the hold takes in this place and with what is in the hand: a dig bare-handed, a palm climbed, a nest kicked, a fire by friction (none with a lighter), and each stage of a raft ("Esta etapa: Energía -30, Sed -8", thirst included). A price under 5 is left out, but for a raft's stage, whose row says what is left of it from 1 point up. The craft list says the time and the price of what is picked in one line ("Toma 20 s · Energía -10"). Wet hands that slow a job say so in the same brackets ("18 s, manos mojás, Energía -10"). A player with less energy than the job asks reads what it will really take from them, and the seconds with the part they will work worn out. A player with no energy pays none of it and works slower: the prompt says that instead ("Sin fuerzas: come o descansa."), and keeps saying it while they work, under the stage's name or the key that lets go of the job; the thirst that the slower work takes is said all the same. Each peer reads it for its own player. With exactly 1 player, offline, the same.

#### Scenario: Solo, digging by hand
- **GIVEN** one offline player with 50 energy and nothing in the hand beside a mound
- **WHEN** the prompt is drawn
- **THEN** it says "Energía -5" beside the seconds, and the dig takes 5

#### Scenario: Solo, a raft stage
- **GIVEN** one offline player beside a raft site whose first stage has its materials
- **WHEN** the prompt is drawn
- **THEN** a row says "Esta etapa: Energía -30, Sed -8", and working it to its end takes that

#### Scenario: Solo, worn out
- **GIVEN** the same player with 0 energy
- **WHEN** the prompt is drawn
- **THEN** it reads "Sin fuerzas: come o descansa." and "Esta etapa: Sed -27", with no energy in it

#### Scenario: Solo, strength for half of it
- **GIVEN** one offline player with 5 energy at a job of 20 s that takes 10
- **WHEN** the prompt is drawn
- **THEN** it says 5, and more seconds than 20

### Requirement: A harm says how bad
Where an effect line or a card says that something may poison or harm, it SHALL say by how much and for how long: "A veces veneno (Salud -20 en 30 s)". The card, which has the room, says the odds too: "A veces veneno (30 %: Salud -20 en 30 s)". A cut says what the wound takes until it dries ("sangrado (Salud -12 en 120 s)"). On a row with no room for all of it the harm goes first and what one gains is left out first. The lagoon's water says what a drink of it does before it is pressed, as an item does. Solo the same.

#### Scenario: Solo, a raw crab
- **GIVEN** one offline player, not a Pescador, with a raw crab selected
- **WHEN** they read its row
- **THEN** it says "A veces veneno (Salud -20 en 30 s)", and its card "A veces veneno (30 %: Salud -20 en 30 s)"

### Requirement: A refused dive says why
A dive pressed with too little energy to pay for it SHALL say so on the notice row, once a press: how much it takes. Nothing is spent. Solo the same.

#### Scenario: Solo, too tired to dive
- **GIVEN** one offline player swimming with 8 energy
- **WHEN** they press dive
- **THEN** they stay up and read that a dive takes more strength than they have

## MODIFIED Requirements

### Requirement: The card says a status's risk
A use whose effect poisons, burns, cuts or brings visions SHALL say it on its card's use line: the status's word ("veneno"), or "A veces veneno" when it is a chance, with what it takes and for how long after it ("A harm says how bad"). The card and the effect line SHALL say each status once, however many of the use's effects can bring it, and only while one of them can reach the player it would land on: the red tide's poison while the red tide is on, a raw fish's on anyone but a Pescador. What picking an item up does reads once on its warning row ("Ojo al cogerlo: quemadura").

#### Scenario: Raw fish
- **GIVEN** a raw fish's card
- **WHEN** it shows
- **THEN** its use line says "veneno" with its odds, "Salud -20" and "30 s"

#### Scenario: Solo, a cooked fish on a clean shore
- **GIVEN** a solo player with a cooked fish on an island without the red tide
- **WHEN** they read its card and its effect line
- **THEN** neither speaks of poison; under the red tide both say "A veces veneno", once

#### Scenario: Solo, a Pescador's raw fish
- **GIVEN** a lone Pescador with a raw fish
- **WHEN** they read its effect line
- **THEN** it says no poison, and says it once under the red tide

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. What gear changes is shown in one row: led by "Puesto:" for an item with an equip slot (dim until it is worn) or "Encima:" for an item that works carried, it lists each holder-scoped modifier the tuning has a word for ("calor -30%", "nadar +30%", "calor +20% en tierra"), a SET told against the stat's usual value where the card knows it ("sed al nadar -33%"), and "la turbonada se lo lleva" for an item a weather knocks off. A stat that only happens in one place does not repeat the place. An item that roasts SHALL have a row with the seconds it takes and what it becomes ("Candela 20 s: Pescado asado"), and one that dries a row with what the sun makes of it. Food that is fresh says how long it stays so, and what comes after ("Fresco: 54 s más, después alimenta la mitad"). Food that has turned SHALL be told as what it is now: its state in the title ("Pescado crudo (pasao)"), its uses with what eating it gives and does in that state, and in place of the fresh food's clock "Pasao: le quedan 5 min" or "Podrío: no te lo comas"; rotten food's card names no roasting, no drying and no recipe that takes no rotten food. Fields the simulation does not read SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

#### Scenario: An item that never spoils
- **GIVEN** an item whose spoilage field is 0 or missing
- **WHEN** its card shows
- **THEN** there is no spoilage row

#### Scenario: A stack with freshness left
- **GIVEN** an item that keeps 240 s in a slot with 150 s left
- **WHEN** its card shows
- **THEN** an orange row says "Fresco: 54 s más, después alimenta la mitad"

#### Scenario: The hat in the bag and on the head
- **GIVEN** a yarey hat in a slot, not worn
- **WHEN** its card shows
- **THEN** a dim row reads "Puesto: calor -30%, la turbonada se lo lleva", and once the hat is worn the same row is plain

#### Scenario: A raw fish, solo
- **GIVEN** exactly one player with a raw fish selected
- **WHEN** its card shows
- **THEN** it reads "Candela 20 s: Pescado asado" and "Tendido al sol: Pescao salao"

#### Scenario: Solo, a fish that turned
- **GIVEN** exactly one player, offline, with a raw fish gone pasado and later podrido
- **WHEN** its card shows
- **THEN** it reads "Pescado crudo (pasao)", "Hambre +15" and the time it has left; then "Pescado crudo (podrío)", "Hambre +8", what it does to the stomach and "Podrío: no te lo comas", with nothing about being fresh

### Requirement: A long hold says its seconds
A prompt whose hold takes this player 4 s or more SHALL say them before the hold begins, rounded up, at the end of what it names ("[E] Armar Fogatica (12 s)"; in brackets already, "candado (suena, 8 s)"). They are the seconds the ring counts, tool and skill included, whoever sets them: the thing, a structure (a pot on the fire) or what is in the hand (a line, a net). They stand in one pair of brackets with why wet hands make them longer and with the energy the hold takes ("A hold says its price"). They never cost the prompt one row more. A shorter hold says no seconds. Solo the same.

#### Scenario: Solo, the fogatica
- **GIVEN** a solo player with driftwood and dry grass on clear sand
- **WHEN** the prompt offers the fogatica, and again with a lighter in the bag
- **THEN** it reads "[E] Armar Fogatica (12 s, Energía -10)" and then "[E] Armar Fogatica"

#### Scenario: Solo, the line in hand
- **GIVEN** a solo player with the fishing line in hand, standing by deep water
- **WHEN** the prompt offers to fish, and they hold interact
- **THEN** it reads "[E] Echar el cordel al agua (8 s)" and its ring fills over those seconds

### Requirement: The crafting list says how long the work takes
The highlighted recipe's lines SHALL end, for work of 4 s or more, with how long it takes this player as they are now ("Toma 20 s", "Takes 20 s"), and in the same line what it takes from them, from 5 points up ("Toma 20 s · Energía -10"): their tools, skill, wet hands and strength counted, as the work itself counts them; wet hands that make it longer are named ("Toma 45 s, manos mojás"). To whoever has no energy left it says so under it. A fire or a rain catcher, built where the player stands, says it too; what is built in stages does not. Solo the same.

#### Scenario: Solo, rested and worn out
- **GIVEN** a solo player at the bench with "Torcer soga" highlighted
- **WHEN** they are rested, and then with no energy left
- **THEN** it says "Toma 20 s · Energía -10" and then "Toma 80 s", with "Sin fuerzas: come o descansa." under it

#### Scenario: Solo, the first fire
- **GIVEN** a solo player at the bench whose list has just opened on "Fogata"
- **WHEN** they have no lighter, and then with one in the bag
- **THEN** it says how long and what energy, and then nothing about either

### Requirement: The prompt steps aside while the player works
While the local player holds a timed interaction on a target that is not a player, or builds at a site whose inputs are all in, the interact prompt SHALL show only its first line (at a staged build, the stage's line, since the bar beside it is that stage's), "Sin fuerzas: come o descansa." for whoever builds with no energy left (in the name's place where the build has no stages), and, when there is one, its progress bar line, and SHALL sit with its top edge 14 px under its target instead of over it, inside the prompt's usual bounds. What the player's own hand does where they stand (a line, a net, a spear, a trap) keeps its prompt over their head, so the water or the sand in front of them is seen. On release it returns over the target with all its lines.

#### Scenario: One player climbs a palm
- **GIVEN** one player offline at a palm, the prompt over the palm
- **WHEN** they hold interact
- **THEN** the prompt is one line and lies under the palm's position
- **AND** when they let go it is over the palm again

#### Scenario: Over a player
- **GIVEN** a downed teammate being revived
- **WHEN** the reviver holds interact
- **THEN** the prompt stays above the teammate's head

#### Scenario: Solo, at the raft's second stage
- **GIVEN** one offline player with all of the second stage's materials in
- **WHEN** they hold interact
- **THEN** the prompt reads the stage ("Etapa 2/4: …") and that stage's percentage

#### Scenario: Solo, working worn out
- **GIVEN** the same player with no energy left
- **WHEN** they hold interact
- **THEN** "Sin fuerzas: come o descansa." stands between the two for as long as they work so
