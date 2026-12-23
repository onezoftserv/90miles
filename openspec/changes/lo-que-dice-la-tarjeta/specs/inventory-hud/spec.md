## ADDED Requirements

### Requirement: An item's words are true
What a food, a drink or a medicine says of itself SHALL hold in the run: the bait names each kind of creature that dozes off with it and no other, the can each kind of tool that opens it, the aloe the sting it cures, the coconut what is lost by cracking it on a rock, the rum its second swig in a row; an item that can be had in several places names none of them as its own. A tip for the thirsty SHALL be something that can be done: at sea nothing carried is drunk. In Spanish and in English, the same alone.

#### Scenario: Solo, reading the bait
- **GIVEN** one offline player with a sleepy bait
- **WHEN** they read its card
- **THEN** it names the crab nest, the fisherman's dog, the reef shark and the bull shark, the ones the game lets take it

#### Scenario: The tip for the thirsty
- **GIVEN** a 1-player run lost to thirst
- **WHEN** the summary gives its tip
- **THEN** it says to drink from what there is ashore, or to drink before setting off

## MODIFIED Requirements

### Requirement: Effect line
While the selected item has a use, the row above its line (the refusal row) SHALL say what the use the button would send does. The text is built from that use's effects by the rules the host applies:
- signed meter changes ("Sed +15");
- a meal's energy;
- a change over time ("Salud -50 en 60 s");
- statuses cured ("Cura sangrado y quemadura");
- a revive ("Levanta").

Gains of one meter at once (not a meal) are said together ("Ánimo +10"), and a gain for the players nearby that lands only under a condition (the botija's 5 more with a Músico among them) is said only while the condition holds now, read over the players near the one who would use it, as the host reads it (la-botija). One outcome of a roll SHALL read as a chance, a gain as much as a harm ("A veces Salud +30"), a meal with its energy ("A veces Hambre +10 y Energía +10"), and is never added up with what is sure. Visions are said too, with the doses they take when it is more than one ("2 seguíos: visiones"). A gain whose limit the player has used up (once a day) is not said until it can be had again; one for the players nearby is said while any of them can still have it. Kinds the host does not apply are left out. A line longer than the row SHALL say first the harm the use may do ("A veces veneno", "Sometimes poison"), so what the row cuts is never the risk. After the harm comes what it takes from a meter, at once or over time, then what it cures, and what it gives last. A refusal replaces the row for 2 s. Solo the same.

#### Scenario: A coconut's line, solo
- **GIVEN** a solo player, offline, holding a knife and a coconut, the coconut selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Sed +15 · Hambre +5 · Energía +10"

#### Scenario: Waste shows before use
- **GIVEN** a solo player at thirst 94, hunger 50 and energy 50, holding a knife and a coconut, the coconut selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Sed +15 (+6 útil) · Hambre +5 · Energía +10"

#### Scenario: Sábila's line
- **GIVEN** a solo player at 90 health with sábila selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Cura quemadura y sangrado · Salud +5", in the order of sábila's effects (its heal added by `bleeding-and-sabila`)

#### Scenario: A drain over time
- **GIVEN** a solo player with manzanillo selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Salud -50 en 60 s · Sed ×2"

#### Scenario: The line follows the use the button picks
- **GIVEN** a co-op player with a coconut selected, 0.5 tiles from a downed teammate
- **WHEN** the strip is drawn
- **THEN** the row reads "Levanta · Sed +15 · Hambre +5 · Energía +10"

#### Scenario: Nothing to use
- **GIVEN** a solo player with driftwood selected
- **WHEN** the strip is drawn
- **THEN** the row is empty

#### Scenario: A refusal takes the row
- **GIVEN** a solo player with a coconut selected and no blade
- **WHEN** they press F
- **THEN** "Te falta con qué abrir el coco." shows in the row for 2 s, then the effect line returns

#### Scenario: The line never drifts from the effects
- **GIVEN** every item in the content catalog
- **WHEN** its uses' lines are built
- **THEN** each effect kind the host applies has its words in `hud_text.tres`, and no line names a kind the host skips

#### Scenario: The botija's line names the Músico's five only beside him
- **GIVEN** a player at morale 50 with a botija selected, with no Músico within 5 tiles
- **WHEN** the strip is drawn, and again with a Músico 3 tiles away
- **THEN** the row reads "Ánimo +5 · Hace ruido", then "Ánimo +10 · Hace ruido"; with the Músico 6 tiles away it reads "Ánimo +5 · Hace ruido" again

#### Scenario: Solo, a raw fish nearly full
- **GIVEN** a solo player at hunger 90 and energy 95 with a raw fish selected
- **WHEN** the strip is drawn in Spanish or in English
- **THEN** the row starts with "A veces veneno" or "Sometimes poison", whole, and stays within the row's width

#### Scenario: Solo, a mushroom is a coin in the air
- **GIVEN** a solo player, offline, who knows the beach mushroom and has it selected
- **WHEN** the strip is drawn
- **THEN** the row reads "A veces visiones · A veces Hambre +10 y Energía +10", in English "Sometimes visions · Sometimes Hunger +10 and Energy +10"

#### Scenario: Solo, the milordo of the day
- **GIVEN** a solo player, offline, at 30 thirst with two milordos
- **WHEN** they drink one and look at the other
- **THEN** the row says no Ánimo, and says it again the next day

#### Scenario: Solo, a row too long
- **GIVEN** a solo player with every meter full, a bottle of rum, a noni and rotten food
- **WHEN** they look at the row of each, in Spanish or in English
- **THEN** the rum's says the thirst it brings later, the noni's that it cures poison and the rotten food's the health it takes, whole; what is cut is what they would gain

### Requirement: Uses that would do nothing
Before sending, the HUD SHALL refuse a use that would change nothing for whoever it goes on: every meter it raises is already full or less than 1 point from it, every status it cures is absent, and it has no other effect. It shows a Cuban reason from `hud_text.tres` for 2 s, and nothing is sent or spent. When all that is in the way is that its gain was had today, the reason says that ("Por hoy ya no da más."), and never that the player needs none. Solo the same.

#### Scenario: Which reason shows
- **GIVEN** a refused use that would do nothing
- **WHEN** its reason is picked
- **THEN** it is the line of the first meter it raises ("No tienes sed."), or of the one status it cures ("No 'tás sangrando."), or "No hay na' que curar." for several statuses, and "A Papo no le hace falta." when it goes on Papo

#### Scenario: Sábila with nothing to cure, solo
- **GIVEN** a solo player, offline, at full health who is neither bleeding nor sunburnt, with sábila selected
- **WHEN** they press F
- **THEN** "'Tás entero." shows (sábila's heal is the first meter it raises, since `bleeding-and-sabila`), nothing is sent and the sábila stays

#### Scenario: A coconut at full thirst and hunger
- **GIVEN** a solo player with thirst, hunger and energy all full, holding a knife and a coconut
- **WHEN** they press F
- **THEN** "No tienes sed." shows, nothing is sent, and the coconut and the knife's uses stay

#### Scenario: Part of it still helps
- **GIVEN** a solo player with full thirst and hunger 80, holding a knife and a coconut
- **WHEN** they hold F for 2 s
- **THEN** the coconut is drunk and hunger rises

#### Scenario: Sábila on a teammate who does not need it
- **GIVEN** a co-op player with sábila selected, aiming it at Papo, who is neither bleeding nor sunburnt
- **WHEN** they press F
- **THEN** "A Papo no le hace falta." shows and nothing is sent

#### Scenario: Solo, the solar charger's second time today
- **GIVEN** a solo player, offline, at 46 Ánimo on a sunny day who played the solar charger's songs this morning
- **WHEN** they press F with it selected
- **THEN** "Por hoy ya no da más." shows and its use stays; the next day it plays

### Requirement: The card says a status's risk
A use whose effect poisons, burns, cuts or brings visions SHALL say it on its card's use line: the status's word ("veneno"), or "A veces veneno" when it is a chance. The card and the effect line SHALL say each status once, however many of the use's effects can bring it, and only while one of them can reach the player it would land on: the red tide's poison while the red tide is on, a raw fish's on anyone but a Pescador. What picking an item up does reads once on its warning row ("Ojo al cogerlo: quemadura").

#### Scenario: Raw fish
- **GIVEN** a raw fish's card
- **WHEN** it shows
- **THEN** its use line says "A veces veneno"

#### Scenario: Solo, a cooked fish on a clean shore
- **GIVEN** a solo player with a cooked fish on an island without the red tide
- **WHEN** they read its card and its effect line
- **THEN** neither speaks of poison; under the red tide both say "A veces veneno", once

#### Scenario: Solo, a Pescador's raw fish
- **GIVEN** a lone Pescador with a raw fish
- **WHEN** they read its effect line
- **THEN** it says no poison, and says it once under the red tide

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. What gear changes is shown in one row: led by "Puesto:" for an item with an equip slot (dim until it is worn) or "Encima:" for an item that works carried, it lists each holder-scoped modifier the tuning has a word for ("calor -30%", "nadar +30%", "calor +20% en tierra"), a SET told against the stat's usual value where the card knows it ("sed al nadar -33%"), and "la turbonada se lo lleva" for an item a weather knocks off. A stat that only happens in one place does not repeat the place. An item that roasts SHALL have a row with the seconds it takes and what it becomes ("Candela 20 s: Pescado asado"), and one that dries a row with what the sun makes of it. Food that has turned SHALL be told as what it is now: its state in the title ("Pescado crudo (pasao)"), its uses with what eating it gives and does in that state, and in place of the fresh food's clock "Pasao: le quedan 5 min" or "Podrío: no te lo comas"; rotten food's card names no roasting, no drying and no recipe that takes no rotten food. Fields the simulation does not read SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

#### Scenario: An item that never spoils
- **GIVEN** an item whose spoilage field is 0 or missing
- **WHEN** its card shows
- **THEN** there is no spoilage row

#### Scenario: A stack with freshness left
- **GIVEN** an item that keeps 240 s in a slot with 90 s left
- **WHEN** its card shows
- **THEN** an orange row says 90 s are left of 4 min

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
