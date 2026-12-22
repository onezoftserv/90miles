## ADDED Requirements

### Requirement: A tap on work that is held says so
When the local player lets go of interact within 0.5 s of pressing it on something that takes a hold and would have accepted it, the HUD SHALL show the notice "Mantén [E] apretá." with the key or button in use. The same notice shows for a tap of the use button on an item whose use takes time. A press that finished, one held longer, and one on a site still missing materials show nothing new, and once the player has held a press for that long no tap of theirs brings it again. Solo the same.

#### Scenario: Solo, a tap on a palm
- **GIVEN** one offline player at the foot of a palm with coconuts
- **WHEN** they tap interact for 0.2 s
- **THEN** the notice reads "Mantén [E] apretá."

#### Scenario: Solo, they already know
- **WHEN** the same player holds for a second and lets go, or holds until the coconut comes down
- **THEN** no such notice shows

### Requirement: A thief is named
When a creature takes an item out of a player's bag, the HUD of that player alone SHALL show on the notice row, as an alert, which creature took it and what it took ("Gaviota te llevó: Coco."). The host tells the robbed player's peer; a theft from the ground shows nothing. Solo the same.

#### Scenario: Solo, a gull and the coconut
- **GIVEN** one offline player working with a coconut in the bag
- **WHEN** a seagull swoops and takes it
- **THEN** the notice reads "Gaviota te llevó: Coco."

#### Scenario: A client is robbed
- **GIVEN** a host and a client
- **WHEN** a seagull takes the client's coconut
- **THEN** the client's notice names it and the host's shows nothing

## MODIFIED Requirements

### Requirement: Prompt verbs and targets
A prompt's verb, and its target where no content name applies, SHALL come from the HUD text file under the prompt id the interactable sets; the target is the content name where one exists: the item lying there, the site's recipe, the item a structure yields, the creature, the player to drag or pull. An interactable that hides what it holds names only itself; one with no prompt id shows the key alone. Solo the same.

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

### Requirement: Crafting list contents
The list SHALL show every known workbench recipe and every known build-site recipe whose output is a structure, sorted by each recipe's list order from its recipe file (lower first) and, within one order, by Spanish name. The structures a new player needs first carry the lowest orders (the fire, then the rain catcher), so the list opens with "Fogata" highlighted however many item recipes the bench offers; a recipe that sets no order sorts after them. The highlighted row lists each input and tag as carried/needed by name, each required tool as "Con qué <tool phrase>" and an optional speed-up tool as "Más rápido con: <tool>", the first item by Spanish name that has the capability. Anything carried fewer times than needed is dimmed; the speed-up tool never is. A workbench recipe missing anything is dimmed; a build-site row never is. The panel's last line names the keys that move the highlight and make the recipe, for the device in use ("[↑/↓] Mover  [E] Hacer"). Solo the same.

#### Scenario: The sandbar's list
- **GIVEN** a solo player at the hut's workbench carrying 3 driftwood and no tinder
- **WHEN** the list opens
- **THEN** it reads "Fogata" then "Recogedor de lluvia" and after them the item recipes by Spanish name, and with "Fogata" highlighted it shows "3/3 Madera de la costa", a dimmed "0/1 Yesca" and "Más rápido con: Fosforera", and the "Fogata" row itself is not dimmed

#### Scenario: Partly carried
- **GIVEN** the same player carrying 2 driftwood instead
- **WHEN** "Fogata" is highlighted
- **THEN** "2/3 Madera de la costa" is dimmed

#### Scenario: A new item recipe never displaces the fire
- **GIVEN** a solo player at the hut's workbench and a known workbench recipe named "Anzuelo" that sets no list order
- **WHEN** the list opens
- **THEN** "Fogata" is the first row and highlighted, and "Anzuelo" comes after "Recogedor de lluvia"

#### Scenario: Long rows
- **GIVEN** a row longer than the panel's 29 characters
- **WHEN** the list draws it
- **THEN** it ends in "…" and stays on one line

#### Scenario: A new recipe file
- **WHEN** a writer adds a workbench recipe `.tres`
- **THEN** the list shows it with no script change
