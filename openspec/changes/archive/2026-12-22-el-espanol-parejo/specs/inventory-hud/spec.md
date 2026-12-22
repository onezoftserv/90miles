## MODIFIED Requirements

### Requirement: Interact prompt
While the local player can act and holds no interact press, the HUD SHALL show one prompt over the interactable that the interaction picker would choose for them now (among the enabled ones within 1 tile that they may use, the highest interact priority, then the nearest; player-movement "Interaction"), as the interact key, a verb and a target: "[E] Recoger Coco". It shows nothing with no candidate in reach, while the player is down or out of play, while the crafting list is open or while a screen is shown. This peer computes it; the host still decides. Solo the same.

#### Scenario: Nearest one wins
- **GIVEN** a solo player 0.5 tiles from a coconut and 0.9 tiles from a palm
- **WHEN** the HUD is drawn
- **THEN** one prompt shows, over the coconut: "[E] Recoger Coco"

#### Scenario: Out of reach
- **GIVEN** a solo player 2 tiles from every interactable
- **WHEN** the HUD is drawn
- **THEN** no prompt shows

#### Scenario: A client's prompt
- **GIVEN** a client whose player stands within 1 tile of the raft site
- **WHEN** the client draws its HUD
- **THEN** it shows "[E] Construir Balsa" over the site without waiting for the host

#### Scenario: The perched gull's shoo shows over its palm
- **GIVEN** a solo player at the foot of a nest palm whose gull is perched there
- **WHEN** the HUD is drawn
- **THEN** one prompt shows, the gull's shoo ("[E] Espantar …"), and not "[E] Trepar la mata de coco"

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

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. What gear changes is shown in one row: led by "Puesto:" for an item with an equip slot (dim until it is worn) or "Encima:" for an item that works carried, it lists each holder-scoped modifier the tuning has a word for ("calor -30%", "nadar +30%", "calor +20% en tierra"), a SET told against the stat's usual value where the card knows it ("sed al nadar -33%"), and "la turbonada se lo lleva" for an item a weather knocks off. A stat that only happens in one place does not repeat the place. Fields the simulation does not read (cooking results at the time of this change) SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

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

### Requirement: The player minds what the weather takes
When a weather is warned that would knock off something the local player wears, the player SHALL say so once ("Viene la turbonada: o me quito el sombrero de yarey o se lo lleva el viento."); when the weather takes it they SHALL say that too ("¡Mi sombrero de yarey! Se lo llevó la turbonada pa'l mar."). The lines go in a bubble only that player's peer sees, or on the notice row when the player cannot speak, never while a screen is over the run, and write nothing to the run. Solo alternative: none needed; the watch reads the local player.

#### Scenario: Solo warned and robbed by a squall
- **GIVEN** 1 player, offline, wearing the yarey hat
- **WHEN** a squall is warned, then falls
- **THEN** they say the warning once, and after the squall takes the hat they say it was taken

#### Scenario: A client hears it from its own player
- **GIVEN** a client whose player wears the yarey hat
- **WHEN** the host's sky warns a squall and it falls
- **THEN** the client's player says the warning and then the loss, and the hat is gone from the client's inventory

### Requirement: The prompt of a press that holds
While one press holds the work ("Un toque en vez de mantener la tecla") and the key is up, the prompt's first line SHALL read "[E] Soltar" with the player's own key, beside the ring or over the bar of what is being done. While something grips the player it reads "[E] Zafarse: un toque".

#### Scenario: What the key does now
- **GIVEN** 1 player building the raft by one press
- **WHEN** the key is up
- **THEN** the prompt reads "[E] Soltar" with the stage's bar
