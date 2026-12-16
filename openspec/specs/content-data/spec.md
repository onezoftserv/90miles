# content-data Specification

## Purpose
Keeps all game content (creatures, items, recipes, NPCs, dialogue, island chains, POIs, set pieces, routes, backgrounds, weather, texts and keepsakes) as typed, validated data files, so content is added or tuned without changing code.

## Requirements

### Requirement: One content type per content folder
Each content folder listed in the content manifest SHALL have exactly one content type, and every content file in that folder SHALL be of that type.

#### Scenario: Content file matches its folder
- **WHEN** the content check loads every file in the creatures folder
- **THEN** each file is a creature definition and the check passes

#### Scenario: Wrong type in a folder
- **GIVEN** an item definition saved in the creatures folder
- **WHEN** the content check runs
- **THEN** it fails and names that file and the expected type

### Requirement: Content is identified by its file name
Every content file SHALL carry an id equal to its file name without extension, and ids SHALL be unique within a content type.

#### Scenario: Id matches file name
- **WHEN** the file `reef_shark` in the creatures folder is loaded
- **THEN** its id is `reef_shark`

#### Scenario: Mismatched id
- **GIVEN** a creature file named `reef_shark` whose id is `bull_shark`
- **WHEN** the content check runs
- **THEN** it fails and names the file and both ids

### Requirement: Spanish-first names
Every content entry that has a player-visible name SHALL have a Spanish name. When the English name is empty, the English text SHALL fall back to the Spanish name.

#### Scenario: Missing Spanish name
- **GIVEN** an item file with an empty Spanish name
- **WHEN** the content check runs
- **THEN** it fails and names the file

#### Scenario: English falls back to Spanish
- **GIVEN** an item with Spanish name "Coco" and no English name
- **WHEN** its English name is requested
- **THEN** "Coco" is returned

### Requirement: References between content resolve
Content SHALL refer to other content by id, and every referenced id SHALL exist in the content type it points to.

#### Scenario: Valid reference
- **GIVEN** a recipe that needs `driftwood` and an item file `driftwood` exists
- **WHEN** the content check runs
- **THEN** the reference passes

#### Scenario: Dangling reference
- **GIVEN** a recipe that needs `driftwod` and no such item exists
- **WHEN** the content check runs
- **THEN** it fails and names the recipe, the field and the missing id

### Requirement: New content needs no code change
Content SHALL be discovered by folder at runtime, in the editor and in exported builds, so a valid new content file is available without editing any script.

#### Scenario: Add a creature
- **GIVEN** the project with no `hutia` creature
- **WHEN** a valid `hutia` file is added to the creatures folder
- **THEN** the content catalog lists `hutia` and returns its definition with no script edited

#### Scenario: Exported build
- **WHEN** an exported build lists the creatures folder
- **THEN** it returns the same ids as the editor build

### Requirement: Water, food and plant items as data
The water, food and unknown-plant items `docs/ITEMS.md` lists SHALL each be one item file in the items folder that passes the content check, with the effect numbers the doc gives. Items that `docs/CONTENT_MANIFEST.md` gives to another batch, and items already shipped, are not duplicated. No script changes to add them.

#### Scenario: The batch loads and validates
- **GIVEN** the project with this batch's item files
- **WHEN** the content check runs
- **THEN** every water, food and plant item of the batch is listed by the content catalog, and the check reports no problem for any of them

#### Scenario: One file per item
- **GIVEN** the aloe already shipped as `aloe`, and the coco plum, which is the plant `hicaco`
- **WHEN** the items folder is listed
- **THEN** there is no `sabila` file beside `aloe` and no `coco_plum` file beside `hicaco`, and this batch adds no grapefruit, grapefruit steak or milordo, which the balsero gear batch builds

### Requirement: Spanish first, in Cuban speech
Every item of the batch SHALL have a Spanish name and a Spanish description, with English beside both. Spanish descriptions use spoken Cuban contractions (pa', na', to', 'tá) where the speech allows, never textbook "para" or "nada"; English keeps the key slang untranslated.

#### Scenario: Names and descriptions in both languages
- **WHEN** any item of the batch is loaded
- **THEN** its Spanish and English names and descriptions are not empty, and its Spanish description differs from its English one

#### Scenario: Spoken contractions
- **WHEN** the Spanish descriptions of the batch are read
- **THEN** none contains the word "para" or "nada", and each contains a spoken contraction or a Cuban word from the project's list

### Requirement: Unknown plants hide what they are
Each unknown plant of the batch SHALL belong to an identify group (fruit, mushroom or herb) and carry the unknown tag. Plants of one group SHALL carry the same tags, stack size and weight, so none of these tells a player which plant it is before it is identified. Manchineel always shows the green-fruit look.

#### Scenario: Same tags, stack and weight inside a group
- **GIVEN** the batch's unknown fruits, among them manchineel, noni and guanábana
- **WHEN** their tags, stack sizes and weights are compared
- **THEN** every one carries the same tags, stack size and weight, and every one carries the unknown tag

#### Scenario: Manchineel's fixed look
- **WHEN** the manchineel item is loaded
- **THEN** it is in the fruit group and its look is fixed to the green fruit

### Requirement: Risks the game cannot roll yet are never certain harm
An item risk that the docs give as a chance (raw crab and fish poison, canned food poison, the beach mushroom's hallucinations) SHALL be written as a chance-gated status, not as a certain meter loss, so that a game that does not yet roll chances skips the risk instead of applying it every time.

#### Scenario: Raw crab
- **GIVEN** the raw crab item
- **WHEN** its eat use is read
- **THEN** it restores 20 hunger, and its poison is a status with a 30% chance that takes 20 health over 30 s, never a health loss without a chance

### Requirement: References only to content that exists
The batch's items SHALL refer only to content that is shipped. A rule that needs content not yet built (the Pescador's exemption from raw-food poison, red-tide oysters, the ex-militar spotting wild tobacco, the conch horn, raw hutía and iguana) is left out and logged in `TASKS.md` under the batch that builds that content.

#### Scenario: No dangling reference
- **WHEN** the content check runs over the batch
- **THEN** no item of the batch names a missing background, weather, item or creature

#### Scenario: The follow-ups are logged
- **WHEN** `TASKS.md` is read after this change
- **THEN** the backgrounds batch, the weather batch, the tools batch and the creature batches each list the rule they must add to these items

### Requirement: Tool, material and wearable items as data
The tools, materials and wearables `docs/ITEMS.md` lists SHALL each be one item file in the items folder that passes the content check, with the uses, durability, capabilities and effects the doc gives. The conch horn is one more tool (`docs/ITEMS.md` Tools 18 to 19, Counts 116 to 117). Items already shipped, and items `docs/CONTENT_MANIFEST.md` gives to another batch, are not duplicated. No script changes to add them.

#### Scenario: The batch loads and validates
- **GIVEN** the project with this batch's item files
- **WHEN** the content check runs
- **THEN** every tool, material and wearable of the batch and the conch horn are listed by the content catalog, and the check reports no problem for any of them

#### Scenario: Nothing doubled, nothing taken from batch 11
- **GIVEN** the knife, lighter, mirror, binoculars, driftwood, dry grass, inner tube, plastic jug, rope, tarp, nails and red-band hat already shipped
- **WHEN** the items folder is listed
- **THEN** each of them is still one file, and this batch adds no surfboard, board sail, drum, propeller, fuel jug, sugar or bicycle tube, which the balsero gear batch builds

#### Scenario: Durability as the doc gives it
- **WHEN** the batch's tools are read
- **THEN** the machete has 60 uses, the broken bottle 5, the spear 30, the fishing line 25, the net 15, the snare 10, the pliers 50 and the shovel-oar 30. The lure, compass, charts, flint and steel, the horn and every wearable have no use counter and never wear out

### Requirement: Gear descriptions in Cuban speech
Every item of the batch SHALL have a Spanish name and a Spanish description, with English beside both. Spanish descriptions use spoken Cuban contractions (pa', na', to', 'tá) where the speech allows, never textbook "para" or "nada"; where swimming is meant they write "nadar", never the homograph. English keeps the key slang untranslated.

#### Scenario: Names and descriptions in both languages
- **WHEN** any item of the batch is loaded
- **THEN** its Spanish and English names and descriptions are not empty, and its Spanish description differs from its English one

#### Scenario: Spoken contractions
- **WHEN** the Spanish descriptions of the batch are read
- **THEN** none contains the word "para" or "nada", and each contains a spoken contraction or a Cuban word from the project's list

### Requirement: Gear the game cannot run yet is data, not code
Worn slots, passive modifiers, weapon damage and hit effects, fishing catches, trap catches and weather that knocks an item off SHALL be written as item data in the fields the data model has, with no script added. Until a later change reads a field, it changes nothing in play, for 1 player or for several. `TASKS.md` lists each such change.

#### Scenario: The yarey hat as data
- **WHEN** the straw hat item is loaded
- **THEN** it is a head wearable that lowers heat gain to 70% and is knocked off by a squall, and the red-band hat still differs from it by never being knocked off

#### Scenario: Fins carry their cost
- **WHEN** the fins item is loaded
- **THEN** it is a foot wearable that raises swim speed by 30% in the water and lowers walk speed by 30% on land

#### Scenario: The runtime follow-ups are logged
- **WHEN** `TASKS.md` is read after this change
- **THEN** it lists the code changes that will read the batch's data: equipment and modifiers, player weapons, fishing and traps, navigation tools at sea, and the horn's noise

### Requirement: Gear references only content that exists
The batch's items SHALL refer only to content that is shipped. A rule that needs content not yet built is left out and logged in `TASKS.md` under the batch that builds that content: hutía in the snare, the creatures that react to sandals, the spear or shiny items, the rock and stick some recipes need, and background starting kits.

#### Scenario: No dangling reference
- **WHEN** the content check runs over the batch
- **THEN** no item of the batch names a missing item, creature, weather or background, and the snare and the net catch only the land crab

#### Scenario: The follow-ups are logged
- **WHEN** `TASKS.md` is read after this change
- **THEN** the creature batches, the recipes batch and the backgrounds batch each list the rule or item they must add for this batch's gear

### Requirement: Short names for counts
An item MAY have a Spanish and an English short name, and the HUD SHALL count the item with it ("0/6 madera"). A short name is lower case and at most 8 characters (so the objective row's count fits 27 glyphs). An empty short name falls back to the item's name, and an empty English short name to the Spanish one. Driftwood's short names are "madera" and "wood", the inner tube's "cámaras" and "tubes", and rope's "sogas" and "ropes".

#### Scenario: A count uses the short name
- **GIVEN** driftwood with the name "Madera de la costa" and the short name "madera"
- **WHEN** the HUD asks for its count noun in Spanish
- **THEN** "madera" is returned

#### Scenario: No short name
- **GIVEN** an item with the name "Coco" and no short names
- **WHEN** the HUD asks for its count noun in English
- **THEN** "Coco" is returned

#### Scenario: A short name too long
- **GIVEN** an item file whose Spanish short name has 9 characters
- **WHEN** the content check runs
- **THEN** it fails and names the file

### Requirement: Launch lines
An island layout MAY have a Spanish and an English launch line, and the objective row SHALL show it while the island's raft is built (ui-shell "Objective at launch and at sea"). A launch line has at most 27 characters and never names a secret island. An empty one uses the HUD's default line ("Zarpa pa'l norte"), and an empty English one the Spanish one. The sandbar's is "Zarpa pa'l cayo" ("Set off for the cay"). Adding or changing one needs no code change.

#### Scenario: The sandbar's launch line
- **GIVEN** the sandbar layout file
- **WHEN** its launch line is read in Spanish and in English
- **THEN** it is "Zarpa pa'l cayo" and "Set off for the cay"

#### Scenario: A launch line too long
- **GIVEN** an island layout file whose Spanish launch line has 28 characters
- **WHEN** the content check runs
- **THEN** it fails and names the file

### Requirement: Trade value
Every item SHALL have a trade value, a whole number of 0 or more, read through one rule: the item's own `trade_value` when it is above 0; 0 when it is below 0; otherwise the value its category has in the trade value table (`npc_trade_values.tres`). An item a player cannot pick up, and an item whose nature is still hidden from the player, SHALL be worth 0. Food and things with no other use both have a value. Adding or changing a value SHALL need no code change.

#### Scenario: Food and junk both count
- **GIVEN** the shipped items
- **WHEN** the value of a coconut and of the chavitos is read
- **THEN** the coconut is worth its category's value (2) and the chavitos their own (5)

#### Scenario: A fixed thing is worth nothing
- **GIVEN** an item with `can_pick_up` false
- **WHEN** its value is read
- **THEN** it is 0

### Requirement: Items that stay in the hand at sea
`ItemData` SHALL carry `kept_overboard` (default false). An item with it set never leaves the hand of a rider who falls into the sea on a crossing. Keepsakes never drop whatever the flag says. The knife sets it.

#### Scenario: The knife is flagged
- **GIVEN** the shipped content
- **WHEN** the knife's data is read
- **THEN** `kept_overboard` is true, and the rope's is false

### Requirement: A condition on the item in hand
Content SHALL be able to ask what the actor holds in hand: the condition kind `ITEM_IN_HAND` holds while the actor's selected slot holds the item `ref_id` (at least `amount` of it, 1 when `amount` is 0) and never for the same item packed in another slot; `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: one offline player's own hand is read, as any player's.

#### Scenario: Solo, in hand
- **GIVEN** one offline player whose selected slot holds the uncle's watch
- **WHEN** an `ITEM_IN_HAND` condition on `reloj_del_tio` is checked for them
- **THEN** it holds, and the same condition with `negate` does not

#### Scenario: Packed, not in hand
- **GIVEN** the same player with the watch in another slot and driftwood selected
- **WHEN** the condition is checked
- **THEN** it does not hold, while `HAS_ITEM` on `reloj_del_tio` does

#### Scenario: Older content keeps its kinds
- **GIVEN** the shipped content
- **WHEN** it loads with the new kind added
- **THEN** every condition saved before reads the same kind as before

### Requirement: Set-piece choices as data
A set piece's choices SHALL be data: each `ChoiceData` keeps its words, conditions and effects, and adds `needs` (conditions read when it is asked: a set piece shows the row dimmed and refuses it while they fail), a refusal line and an outcome line (Spanish and English); a `SetPieceData` adds `party_radius_tiles`, the reach within which other players count as present for its choices; a hand-drawn layout's `set_piece_cells` names set pieces by id with their cells; `EffectData.Kind.LAY_VESSEL` (appended) names a vessel recipe in `ref_id` and the fitting it comes with in `param`. The content check SHALL report a set-piece cell naming no set piece, lying off the map or on ground that is not dry and walkable (on a layout or on any of its variants), a `LAY_VESSEL` whose recipe is no vessel built at a site or whose fitting is no vessel fitting, a choice with no id, a repeated id or no words, a choice with needs and no refusal line, and a piece whose panel rows do not fit the panel in Spanish or English.

#### Scenario: The living-room raft loads
- **GIVEN** the content catalog
- **WHEN** it loads `set_pieces/balsa_en_la_sala.tres`
- **THEN** it has three choices with Spanish and English words and outcome lines, the window's needs, a `LAY_VESSEL` of `raft` with `raft_relleno` in two of them, and the content check reports no errors

#### Scenario: A cell naming nothing
- **GIVEN** a drawn layout whose `set_piece_cells` names an id no set piece has
- **WHEN** the content check runs
- **THEN** it reports that cell

### Requirement: Generator data
A POI MAY name a generator (`PoiData.generator`, a `GeneratorData`): the fuel item a start pours in, the seconds of running each use of it gives, the start and fix holds, the POI its light stands on, its light kind, and the set piece that cuts it. The content check SHALL report a generator whose fuel item is no item or has no uses, whose seconds per use are not positive, whose light kind is missing or lights nothing, whose light's POI is no POI, or whose set piece is no set piece, does not anchor at the generator's POI or has no `LIGHTS_OUT` start effect.

#### Scenario: The shed's generator loads
- **GIVEN** the content catalog
- **WHEN** it loads `pois/planta_electrica.tres` and `set_pieces/el_apagon.tres`
- **THEN** the shed names a generator fed by the fuel jug, lighting the hotel, cut by the apagón, and the content check reports no errors

#### Scenario: A generator cut by a piece that does not cut it
- **GIVEN** a generator whose set piece has no `LIGHTS_OUT` start effect
- **WHEN** the content check runs
- **THEN** it reports the generator

### Requirement: The distance band condition
A condition of kind `DISTANCE_BAND_IS` SHALL hold when the island the party is on belongs to a chain of the condition's band: a generated island has its chain's band, a drawn island (the first sandbar, the coast cay and its village, the secret cay) the coast band. With no island known (no session, or no island keeper), it SHALL not hold; `negate` inverts it as for any condition. Several bands are asked with `ANY_OF` (the VHF: far or final). Solo: read the same with one player.

#### Scenario: The storm key is far
- **GIVEN** one offline player on island 5, a storm key (far band)
- **WHEN** `DISTANCE_BAND_IS` far is checked for them
- **THEN** it holds, and `DISTANCE_BAND_IS` final does not

#### Scenario: The coast cay is near
- **GIVEN** one offline player on the coast cay
- **WHEN** `DISTANCE_BAND_IS` coast is checked
- **THEN** it holds

### Requirement: Flag lines
HUD text SHALL map run flag ids to a line (Spanish, English): when the host sets a run flag that has a line during play, every player in the run reads it once on the note row (coop-networking "A flag's line on every peer"). The fisherman's four flags have lines: his answer on the radio (`pescador_radio`), the boat that flashed its lights (`pescador_farol`), the drone that circled the party and went north (`pescador_dron`) and the Miami station naming the party the contest's winners and asking the boats on channel 68 to look out for them (`pescador_concurso`). Every flag line SHALL have its Spanish; a flag with no line shows nothing. Solo: the one player reads it.

#### Scenario: A flag with a line
- **GIVEN** one offline player and a flag line for `pescador_radio`
- **WHEN** the run flag is set, and then set again
- **THEN** the player reads the line once

#### Scenario: A flag with no line
- **GIVEN** one offline player
- **WHEN** a run flag with no line is set
- **THEN** nothing shows on the note row

### Requirement: A generator's words and switches
A generator's data SHALL also hold:
- `words`: the name its HUD text keys are made from (`start_<words>`, `<words>_no_fuel`, `stop_<words>`, `fix_<words>` for its prompts; `<words>_fuel_left`, `<words>_started`, `<words>_empty`, `<words>_cut`, `<words>_fixed` for its lines), `generator` by default (the resort's), `farol` for the buoy's lamp;
- `stoppable` (true by default): false burns till its fuel is gone and offers nothing while it burns;
- `fuel_in_hand` (false by default): true offers a start with a dry tank only to a player holding the fuel item in hand;
- `night_flag` (none by default): the run flag the host sets the first moment it burns in a lit phase;
- its look: `exhaust` (true by default: puffs while running, black smoke when cut) and `lamp_offset` (where its lamp glows, from its cell's centre).

The content check SHALL report a generator whose words name no start prompt or no empty line; one that can be stopped whose words name no stop prompt or no fuel-left line; one whose start is offered to a player with no fuel whose words name no needs-fuel prompt; and one an apagón can cut whose words name no fix prompt, cut line or fixed line. A generator with no apagón piece is valid. A running generator whose words have no fuel-left line names itself in its prompt by its label alone. Solo: data only.

#### Scenario: The lamp's words
- **GIVEN** the buoy mast's lamp data
- **WHEN** the content check runs
- **THEN** it reports nothing, and the lamp's start prompt reads from `start_farol`

#### Scenario: A lamp with no words
- **GIVEN** a generator whose words name no start prompt in the HUD text
- **WHEN** the content check runs
- **THEN** it reports the generator

### Requirement: The Strait's fisherman data
The Strait's tuning SHALL hold the fisherman: the run flags any of which brings him (`pescador_radio`, `pescador_farol`, `pescador_dron`, `pescador_concurso`; with none he never comes), the seconds of the last stretch he tows (20, of its 30), the pages that stand in place of the opening when he comes (Spanish, English), his own pages at his beat, and how long they show together (8 s). A tow longer than the last stretch SHALL be read as the whole stretch. Every page SHALL fit the crossing's line row whole (its two rows of glyphs), as the Strait's other pages do. Solo: data only.

#### Scenario: The tuning loads
- **GIVEN** the game's Strait tuning
- **WHEN** it is loaded
- **THEN** it names the four flags, a tow of 20 s and two pages of his own, each fitting the line row

#### Scenario: A tow longer than the stretch
- **GIVEN** a Strait tuning whose fisherman tows 45 s of a 30 s last stretch
- **WHEN** his tow is read
- **THEN** it is 30 s

### Requirement: The drone's data
The drone SHALL be data. Its set piece (`set_pieces/the_drone.tres`): its name and text in Spanish and English, the island context, the far and final bands as its only place filter, `chance` 0.1, rolled again on every far stay (not once a run), no aura and nothing it lays. Its tuning (`drone_tuning.tres`): the set piece it flies for (`the_drone`), the window after the landing in which it comes (40 to 100 s), its speed (2.5 tiles a second), the tiles it flies in and out (28), its circle (5 tiles, 18 s), how high above its shadow it is drawn, how far from the point under it a wave is seen (9 tiles), the wave's hold (1.5 s) and the run flag a seen wave sets (`pescador_dron`). Its prompt (`wave_drone`: "Saludar" "al dron") and its two lines (it came; it went north) SHALL be HUD text. Solo: data only.

#### Scenario: The drone's data loads
- **GIVEN** the game's content
- **WHEN** the drone's set piece and tuning are loaded
- **THEN** the piece fits the far and final bands with a chance of 0.1, the tuning names it and `pescador_dron`, and the prompt and both lines have Spanish and English

### Requirement: A set piece's place filters
A set piece's place filters SHALL be read where a set piece is stood on a generated island: it fits a chain when the chain's family is among its chain families or the chain's id among its chain ids (with both lists empty, any chain), and the chain's distance band is among its bands (an empty list, any band). An island with no chain (a drawn island) fits only a set piece with no filter. Solo: read the same.

#### Scenario: The drone fits the far islands
- **GIVEN** the drone's set piece
- **WHEN** it is fitted to the storm key, the last bar, the reef and no chain
- **THEN** it fits the storm key and the last bar only

#### Scenario: Families or ids
- **GIVEN** a set piece listing the reef's family and the lighthouse chain's id, with no band
- **WHEN** it is fitted to the reef, the lighthouse and the storm key
- **THEN** it fits the reef and the lighthouse only

### Requirement: The radio contest's data
The radio contest SHALL be data. Its set piece (`set_pieces/radio_contest.tres`): its name and text in Spanish and English, the island context, the rocky key's chain id as its only place filter, the radio cave as its POI, a clock trigger (at night, 30 to 150 s into it), `chance` 0.5, once a run, 150 s on the air, and one choice, `llamar`, that needs the VHF carried and whose effects take the VHF from the caller, set the run flag `pescador_concurso` and add 15 Ánimo to every player within 6 tiles of the caller. Its tuning (`concurso_tuning.tres`): the set piece it airs (`radio_contest`), the choice its call takes (`llamar`), the call's hold (3 s), the music's loop and where it is heard (full within 4 tiles of the radio, nothing beyond 20). Its prompt (`call_station`: "Llamar" "a la emisora") and its two lines (on the air; won by somebody else) SHALL be HUD text. Solo: data only.

#### Scenario: The contest's data loads
- **GIVEN** the game's content
- **WHEN** the contest's set piece and tuning are loaded
- **THEN** the piece fits the rocky key at night with a chance of 0.5, its choice takes the VHF and sets `pescador_concurso`, the tuning names the piece and its choice, and the prompt and both lines have Spanish and English

### Requirement: A generator's sounds
A generator's data SHALL name its hum (a loop) and its cough (a one-shot) by sound id, each empty for silence; the content check SHALL report a named sound the sound bank does not hold.

#### Scenario: A sound not in the bank
- **GIVEN** the resort's generator with its hum renamed to an id the bank does not hold
- **WHEN** the content check reads it
- **THEN** it reports that sound
