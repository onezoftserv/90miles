## ADDED Requirements

### Requirement: The launch says where the mending is
While this player's goal row says to mend the raft, the prompt of a built raft's launch SHALL add the line "Pa' remendar, párate más al <rumbo>." ("To mend it, stand farther <heading>."), before what it says of the raft's state, where the heading is the way from the player's cell to the cell the raft is worked from, one of the eight the game names. The launch stays the player's to press. The line is not there while the goal is another, while a job that is no mend lies on her, on a raft that refuses another trip (her work answers from anywhere), nor on the prompt of her work. The same with exactly 1 player, offline.

#### Scenario: Solo, a loose raft
- **GIVEN** one offline player with the raft at 40 of 100 and something in reach to mend her with
- **WHEN** they stand on any cell where her launch has the button, and walk the way the line says, cell by cell
- **THEN** the button becomes the mending's, without that line

#### Scenario: Solo, nothing to mend
- **GIVEN** the same player with the raft at 100, and then at 10
- **WHEN** they stand in her middle
- **THEN** the line is not there

#### Scenario: Solo, a fitting half done
- **GIVEN** one offline player with an empty bag, and a toldo begun on the raft at 40 of 100
- **WHEN** they stand where her launch has the button
- **THEN** the line is not there; with a mend begun in its place, it is

## MODIFIED Requirements

### Requirement: Prompt verbs and targets
A prompt's verb, and its target where no content name applies, SHALL come from the HUD text file under the prompt id the interactable sets; the target is the content name where one exists: the item lying there, the site's recipe, the item a structure yields, the creature, the player to drag or pull. The name of an item lying there that begins with an article SHALL read with that article in small letters, as in the middle of a sentence ("Recoger una botella con papeles", "Pick up the songbook"); every other name keeps its capital. An interactable that hides what it holds names only itself; one with no prompt id shows the key alone. Solo the same.

#### Scenario: The sandbar's prompts
- **GIVEN** a solo player on the sandbar
- **WHEN** they stand within reach of each kind of interactable in turn
- **THEN** the prompts read "Recoger <item name>", "Trepar la mata de coco", "Fabricar en el banco", "Construir Balsa", "Apagar la fogata", "Tomar Vaso de agua de lluvia", "Zarpar en la balsa" and "Espantar Gaviota"

#### Scenario: A bare palm
- **GIVEN** a solo player within 1 tile of a palm with no coconuts left
- **WHEN** the HUD is drawn and they hold E for the climb
- **THEN** the prompt reads "[E] Trepar la mata de coco" and under it "Ya no le quedan cocos.", and the climb gives nothing and costs nothing

#### Scenario: A concealed thing
- **GIVEN** an interactable whose scene marks it as hiding what it holds, with an item inside
- **WHEN** a solo player stands within reach
- **THEN** the prompt shows its own verb and label and never the item's name

#### Scenario: Solo, a paper on the sand
- **GIVEN** a solo player, offline, beside a songbook lying on the sand
- **WHEN** its prompt is drawn in Spanish, and then in English
- **THEN** it reads "[E] Recoger el cancionero", and then "[E] Pick up the songbook"

### Requirement: The raft's prompt shows its state
A built raft's launch prompt SHALL add a line with its integrity and maximum as this peer has them ("Balsa 90/120"), then, when it has fittings, their Spanish names in fitted order, whole, on two lines at most; names that do not fit become a count ("+4"). The raft's list shows the same lines at its head. These lines are in quiet gray, and what to do and what to mind stay in white. Below half its maximum it adds the raft's warning line, which never refuses a launch. Solo the same.

#### Scenario: Solo at a worn raft
- **GIVEN** a solo player beside the coast cay's beached raft at 48 of 100 with no fittings
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa", its lines read which way to stand to mend it, "Balsa 48/100" and the raft's warning line, and holding E for 1 s still launches the raft

#### Scenario: A fitted raft
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón and a toldo
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Toldo", and no warning line shows

#### Scenario: Four fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo and the tarp sail
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Defensas · Toldo · Vela de lona"

#### Scenario: Five fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo, the tarp sail and the lantern
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120", "Clavazón · Defensas · Toldo · Vela de lona" and "Farol"

#### Scenario: Nine fittings end on a count
- **GIVEN** the same raft with all nine fittings, the locker first
- **WHEN** the HUD is drawn or the raft's list opens
- **THEN** the fittings read "Cajón · Clavazón · Defensas · Farol" and "Fogón de lata · Relleno de goma · +3"
