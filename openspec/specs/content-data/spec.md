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
- **THEN** no item of the batch names a missing item, creature, weather or background, the net catches only the two crabs (the land crab and the red one) and the snare those and the hutía

#### Scenario: The follow-ups are logged
- **WHEN** `TASKS.md` is read after this change
- **THEN** the creature batches, the recipes batch and the backgrounds batch each list the rule or item they must add for this batch's gear

### Requirement: Short names for counts
An item MAY have a Spanish and an English short name, and the HUD SHALL count the item with it ("0/6 madera"). A short name is lower case and at most 8 characters (so the objective row's count fits its row). An empty short name falls back to the item's name, and an empty English short name to the Spanish one. Driftwood's short names are "madera" and "wood", the inner tube's "cámaras" and "tubes", and rope's "sogas" and "ropes".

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
An island layout MAY have a Spanish and an English launch line, and the objective row SHALL show it while the island's raft is built (ui-shell "Objective at launch and at sea"). A launch line has at most 27 characters and never names a secret island. An empty one uses the HUD's default line ("Zarpa pa'l norte"), and an empty English one the Spanish one. The sandbar's is "Zarpa pa'l próximo cayo" ("Set off for the next cay"). Adding or changing one needs no code change.

#### Scenario: The sandbar's launch line
- **GIVEN** the sandbar layout file
- **WHEN** its launch line is read in Spanish and in English
- **THEN** it is "Zarpa pa'l próximo cayo" and "Set off for the next cay"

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
A POI MAY name a generator (`PoiData.generator`, a `GeneratorData`): the fuel item a start pours in, the seconds of running each use of it gives, the start and fix holds, the POI its light stands on, its light kind, and the set piece that cuts it. The content check SHALL report a generator whose fuel item is no item, whose seconds per use are not positive, whose light kind is missing or lights nothing, whose light's POI is no POI, or whose set piece is no set piece or has no `LIGHTS_OUT` start effect.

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
- its look: `exhaust` (true by default: puffs while running, black smoke when cut), `lamp_offset` (where its lamp glows, from its cell's centre), `exhaust_offset` (where its smoke leaves), and `engine` with `engine_at` (the part of its building's picture that shakes while it runs, and that part's corner; none by default).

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
A set piece's place filters SHALL be read where a set piece is stood on a generated island: it fits a chain when the chain's family is among its chain families or the chain's id among its chain ids (with both lists empty, any chain), and the chain's distance band is among its bands (an empty list, any band). An island with no chain (a drawn island) fits only a set piece with no filter. A set piece whose keeper reads the island's own family instead (the layout's `chain_family`, which a drawn island has too: the signal fire) fits any island, drawn or generated, whose family is among its chain families (an empty list, any family); its chain ids and bands are then not read. Solo: read the same.

#### Scenario: The drone fits the far islands
- **GIVEN** the drone's set piece
- **WHEN** it is fitted to the storm key, the last bar, the reef and no chain
- **THEN** it fits the storm key and the last bar only

#### Scenario: Families or ids
- **GIVEN** a set piece listing the reef's family and the lighthouse chain's id, with no band
- **WHEN** it is fitted to the reef, the lighthouse and the storm key
- **THEN** it fits the reef and the lighthouse only

#### Scenario: Read by the island's family
- **GIVEN** the signal fire's set piece
- **WHEN** it is read by the family of the drawn coast cay, the drawn sandbar, a reef, the lighthouse and the storm key
- **THEN** it fits the coast cay, the sandbar and the reef only

### Requirement: The radio contest's data
The radio contest SHALL be data. Its set piece (`set_pieces/radio_contest.tres`): its name and text in Spanish and English, the island context, the rocky key's chain id as its only place filter, the radio cave as its POI, a clock trigger (at night, 30 to 150 s into it), `chance` 0.5, once a run, 150 s on the air, and one choice, `llamar`, that needs the VHF carried and whose effects take the VHF from the caller, set the run flag `pescador_concurso` and add 15 Ánimo to every player within 6 tiles of the caller. Its tuning (`concurso_tuning.tres`): the set piece it airs (`radio_contest`), the choice its call takes (`llamar`), the call's hold (3 s), the music's loop and where it is heard (full within 4 tiles of the radio, nothing beyond 20). Its prompt (`call_station`: "Llamar" "a la emisora (gastas el radio de mano)") and its two lines (on the air; won by somebody else) SHALL be HUD text. Solo: data only.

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

### Requirement: Bed data
A POI MAY name a bed (`PoiData.bed`, a `BedData`): the seconds of the island's clock a player must sleep in it to be restored (`day_s`), the seconds of holding interact to lie down (`hold_s`), and the run flag set the first time a player of the run has slept a whole day in it (`slept_flag`, empty for none). The content check SHALL report a bed whose day or hold is not positive. A bed changes nothing until its POI stands on an island, for 1 player or for several.

#### Scenario: The family's bed is well formed
- **GIVEN** the shipped content
- **WHEN** the content check runs
- **THEN** it reports nothing for `casa_de_la_familia`'s bed (a day of 720 s, a hold of 1 s, the flag `cama_familia_dormida`), and no other POI names a bed

#### Scenario: A bed with no day
- **GIVEN** a POI whose bed has a day of 0
- **WHEN** the content check runs
- **THEN** it reports that POI's bed

### Requirement: The beacon condition
Content SHALL be able to ask whether a beacon burns: the condition kind `BEACON_LIT` holds while a lit fire stands on a cell of a beacon ground (the cliff fire's data) on the island of the actor's session; with no session or island it does not hold, and `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: read the same with one player.

#### Scenario: Solo, a beacon burns
- **GIVEN** one offline player on a rocky key with a lit fire on a cliff-top cell
- **WHEN** `BEACON_LIT` is checked for them anywhere on the island
- **THEN** it holds, and with `negate` it does not

#### Scenario: A fire on the rock
- **GIVEN** the same player with the only lit fire on plain rock
- **WHEN** `BEACON_LIT` is checked
- **THEN** it does not hold

#### Scenario: Older content keeps its kinds
- **GIVEN** the shipped content
- **WHEN** it loads with the new kind added
- **THEN** every condition saved before reads the same kind as before

### Requirement: The cliff fire's data
The cliff fire SHALL be data (`candela_tuning.tres`): the grounds that make a beacon, the night seconds before the guard sees it, the day phases that count, and the run flag it sets. A route MAY list `sure_when` conditions under which a carrier that may not stop always stops. The content check SHALL report no beacon ground, a ground that is not land, seconds that are not positive, no phase, and a flag that is empty, has no flag line or is not among the cutter's radio flags.

#### Scenario: The cliff fire loads
- **GIVEN** the content catalog
- **WHEN** it loads `candela_tuning.tres` and `routes/fishing_boat.tres`
- **THEN** the cliff tops make a beacon, 20 s of night count, the flag `candela_farallon_vista` has a line and is a radio flag, the boat is sure while a beacon burns, and the content check reports no errors

#### Scenario: A flag the cutter does not hear
- **GIVEN** a cliff fire whose flag is not among the cutter's radio flags
- **WHEN** the content check runs
- **THEN** it reports the flag

### Requirement: Radio data
A POI MAY name a radio (`radio` on its data): the battery item that powers it and how far from the radio the island lays one (0 lays none), how near a battery powers it, the seconds of holding to tune it, the seconds it only hisses after a broadcast, how near a player hears it, the Ánimo of the first hearing, the one-shot sound it plays, and its broadcasts, each a found text's entry (an id, the station in Spanish and English, the words in Spanish and English, a soft version where they swear). The content check SHALL report a radio whose battery is not a heavy find, a power reach, hold, hiss or hearing that is not positive, a sound the sound bank does not hold, no broadcasts, two broadcasts with one id, and a broadcast with no id, no station or no words in either language. Adding a radio to another POI is a data change.

#### Scenario: The cave's radio loads
- **GIVEN** the content catalog
- **WHEN** it loads `pois/cueva_de_la_radio.tres`
- **THEN** its radio is powered by `wreck_battery` laid 2 tiles away, reached within 1.5 tiles, tuned in 3 s, hisses 30 s, is heard within 8 tiles, gives 10 Ánimo, plays `radio_sintonia`, holds four broadcasts, and the content check reports no errors

#### Scenario: A broadcast with no words
- **GIVEN** a radio with a broadcast whose English words are empty
- **WHEN** the content check runs
- **THEN** it reports that broadcast

### Requirement: A loot row laid last
A spawn row in a POI's loot MAY be marked to be laid last (`laid_last`). On a generated island, such a row SHALL be laid:
- after every placed POI's other loot, the chain's ambient rows and the island's starters;
- with the dice the island's ambient pick-ups use;
- around the anchor of the POI it belongs to, by the row's own terrain, distance and spacing rules, on cells no other pick-up holds.

It SHALL lay as many of its units as fit, none when none do, and it SHALL never fail the island's attempt.

A POI that is not placed on an island lays none of its rows, last or not.

An unmarked row is laid as before, so adding a row laid last moves no POI, starter, pick-up or route of an island that was already generated.

A hand-drawn island's own pick-ups and a paraje's loot are not touched by the mark.

Data only: no script change is needed to mark another row. Solo alternative: none needed; generation does not read the party.

#### Scenario: A late row moves nothing
- **GIVEN** a chain whose signature POI gains a loot row marked to be laid last
- **WHEN** islands are generated for the same run seeds before and after the row is added
- **THEN** every POI, starter, earlier pick-up and route is the same, and only the new row's pick-ups are added

#### Scenario: A late row with no room
- **GIVEN** a POI loot row laid last whose terrain rule matches no free cell near its POI
- **WHEN** the island is generated
- **THEN** the row lays nothing, and the attempt is not rejected for it

### Requirement: The chain family condition
A condition of kind `CHAIN_FAMILY_IS` SHALL hold when the island the actor is on belongs to the condition's chain family. A generated island has its chain's family; a drawn island has the family it was drawn as (the first sandbar a sandbar, the coast cay a coast cay). With no island known (no session, or no island keeper) it SHALL not hold, and `negate` inverts it as for any condition. Solo: it reads the same with one player.

#### Scenario: Solo on the mangrove key
- **GIVEN** one offline player on the mangrove key
- **WHEN** `CHAIN_FAMILY_IS` mangrove is checked for them
- **THEN** it holds, and `CHAIN_FAMILY_IS` coast does not

#### Scenario: Solo on the coast cay
- **GIVEN** one offline player on the coast cay
- **WHEN** `CHAIN_FAMILY_IS` coast is checked
- **THEN** it holds, and with `negate` it does not

#### Scenario: No island
- **GIVEN** a player outside any session
- **WHEN** `CHAIN_FAMILY_IS` is checked for any family
- **THEN** it does not hold

### Requirement: A POI placed last
A POI MAY be marked to be placed last (`placed_last`). On a generated island such a POI SHALL be placed after every other POI and the starters, with the POI dice where the other POIs left them, by the usual POI rules and at least its own minimum distance from every POI and starter. It counts toward the chain's POI count, and a required one that fits nowhere fails the attempt. A starter ignores the mark. Solo alternative: none needed; generation does not read the party.

#### Scenario: A POI placed last moves nothing
- **GIVEN** a chain that gains a guaranteed POI marked to be placed last (the mangrove key's hideout)
- **WHEN** islands are generated for the same run seeds with and without it, and both are accepted on the same attempt
- **THEN** every other POI, starter, pick-up and route is the same, and only the new POI and its own rows are added

#### Scenario: It waits for the starters
- **GIVEN** a painted island whose chain holds only a POI placed last and offers a route with a starter POI
- **WHEN** the island's POIs and then its starters are placed
- **THEN** the POI placed last draws nothing with the other POIs and is counted among them, then stands after the starter, at least its minimum distance from the starter's anchor

#### Scenario: One that fits nowhere
- **GIVEN** a required POI placed last whose anchor terrain the island does not have
- **WHEN** the island's POIs, starters and POIs placed last are placed
- **THEN** the attempt fails for it, so the island is drawn again

### Requirement: A bundle's kind
An item that a sealed bundle is SHALL name its kind's numbers. An item that names no kind is the jaba's. A kind holds:

- its bundle item;
- the recipe of its open structure;
- the stacks it holds, 1 to 8;
- the hold that ties or closes it;
- what opening it leaves;
- the tags it refuses;
- the pace food inside turns, 0 or above;
- its put, tie and no-room words.

The content check SHALL refuse a kind that does not fit its item:

- its bundle item is not the item that names it;
- its open recipe does not exist, or its left item is named and does not exist;
- its stacks are out of range;
- its pace is below 0;
- one of its words is not in the HUD text.

Solo alternative: none needed; data does not read the party.

#### Scenario: The shipped kinds check clean
- **WHEN** the content check runs over the shipped items
- **THEN** it reports no error for `jaba_amarrada` or `nevera_cerrada`

#### Scenario: A kind on the wrong item
- **GIVEN** an item that names the cooler's kind but is not `nevera_cerrada`
- **WHEN** the content check runs over it
- **THEN** it reports that the kind's bundle item is another item

#### Scenario: A kind with a word the HUD lacks
- **GIVEN** a kind whose no-room word is not in the HUD text
- **WHEN** the content check runs over the item that names it
- **THEN** it reports the missing word

### Requirement: A loot row laid last on its own dice
A loot row laid last (content-data "A loot row laid last") MAY also be marked to roll dice of its own (`own_dice`). Such a row SHALL:

- be laid after every row laid last on the shared dice, in the order its POIs were placed and its rows are listed;
- roll from a seed of its own, made from the island's pick-up seed, its POI's id and its place in that POI's loot;
- otherwise keep every rule of a row laid last: around its POI's anchor, on free cells, as many units as fit, never failing the island's attempt.

So adding a row on its own dice moves nothing laid before it, not even a row laid last on the shared dice, whose draws it no longer takes. The content check SHALL refuse a row with dice of its own that is not laid last.

Data only: no script change is needed to mark another row. Solo alternative: none needed; generation does not read the party.

#### Scenario: Own dice move no other late row
- **GIVEN** island 3 of `mangrove_maze` in its standard look, whose hideout lays its stash last on the shared dice
- **WHEN** it is generated for the same run seed with and without the tour boat's cooler row, laid last on its own dice
- **THEN** the stash and every other pick-up lie in the same cells, and only the cooler is added

#### Scenario: Own dice on a row not laid last
- **GIVEN** a POI loot row marked to roll dice of its own but not laid last
- **WHEN** the content check runs over the POI
- **THEN** it reports the row

### Requirement: Perch lines on a creature
A creature SHALL carry its perch ride lines as data: a rider line, a seen line, a theft line and a dropping line, each a handwritten line with Spanish, English and an optional clean variant, and the seconds its rider carries it before the dropping line. A line left empty is never said. The content check SHALL report, naming the creature:
- perch lines on a creature that does not ride perched;
- a perch line missing its Spanish or its English text;
- a dropping line with no time, or a dropping time with no line.

The shipped galleguito carries all four, and a solo player hears the three that are theirs.

#### Scenario: Lines on a crab
- **GIVEN** a land creature with a rider line
- **WHEN** the content is checked
- **THEN** one problem names the creature and its lines

#### Scenario: A line in one language
- **GIVEN** a perch rider whose theft line has Spanish text and no English
- **WHEN** the content is checked
- **THEN** one problem names the creature and the theft line

#### Scenario: The shipped gull passes
- **GIVEN** the shipped content
- **WHEN** it is checked
- **THEN** no problem names the galleguito, and its four lines and a 40 s dropping time are there

### Requirement: The signal fire's data
The signal fire SHALL be data. Its set piece (`set_pieces/others_fire.tres`): its name and text in Spanish and English, the island context, the sandbar, coast, mangrove, reef and rocky key families as its only place filter (read by the island's family), `min_island` 2, `chance` 0.2, once a run, `placement` POINT, no aura, nothing it lays, no spawns and no choices. Its tuning (`humareda_tuning.tres`): the set piece it lights (`others_fire`), the run flag it sets when lit (`set_piece:others_fire:lit`), the window after the island is furnished in which it is lit (30 to 90 s), the seconds it burns (420), the tiles from the open sea within which it stands (2), the seconds after the lighting at which the patrol is brought sooner (45) and the tiles from the fire beyond which a launch goes unseen while the guard is busy with it (12). Its lines (the fire to the north, south, east and west; the guard busy; the guard watching the sea again; out before it was seen) SHALL be HUD text in Spanish and English. Solo: data only.

#### Scenario: The signal fire's data loads
- **GIVEN** the game's content
- **WHEN** the signal fire's set piece and tuning are loaded
- **THEN** the piece fits the five families from island 2 with a chance of 0.2 once a run, the tuning names it and its flag, and every line has Spanish and English

### Requirement: The patrol dinghy's data
The patrol dinghy SHALL be data. Its set piece (`set_pieces/patrol_dinghy.tres`): its name and text in Spanish and English, the island context, the sandbar, coast, mangrove, reef and rocky key families as its only place filter (read by the island's family), `min_island` 2, `chance` 0.5, once a run, `placement` POINT, no aura, nothing it lays, no spawns and no choices. Its tuning (`chalupa_tuning.tres`): the set piece (`patrol_dinghy`), the route it offers (`chalupa`), the run flag the theft sets (`set_piece:patrol_dinghy:robada`) and the tiles every soldier must be from the dinghy for it to be left alone (10). Its route (`routes/chalupa.tres`): a SIGHTING route with no requirement, FIXED capacity 4, boarding radius 5, not seen at launch, a BOAT of integrity 120 not beached on arrival, 75 to 90 s, sharks ×0.75, its start effects (the flag; the logbook page to the actor), and two fields any route may use, read for no other route today: `carrier_leaves` (its carrier's going is the host's and every peer's, as a tended carrier's) and `guard_radius_tiles` (it cannot be used while a shore soldier stands within that many tiles of its carrier; 0 never). The patrol's logbook page (`items/bitacora_guardia.tres`) SHALL be a handwritten found text: the logbook presentation, read one entry at a time in order, four entries in formal Spanish and English (official notices keep formal Spanish), +10 Ánimo on a player's first read as every found text, weight 0.1, laid by no island. The dinghy's prompt words, its three lines (where it lies, north, south, east and west, and the guard going back) and the theft's flag line SHALL be HUD text in Spanish and English; Rodríguez's lines are the capture scene's dialogue, and the route has two arrival lines as every route. Solo: data only.

#### Scenario: The patrol dinghy's data loads
- **GIVEN** the game's content
- **WHEN** the dinghy's set piece, tuning, route and logbook page are loaded
- **THEN** the piece fits the five families from island 2 with a chance of 0.5 once a run, the tuning names it, its route and its flag, the route's carrier leaves with its riders and is guarded within 4 tiles, the page has four entries in both languages, and every line has Spanish and English

#### Scenario: Other routes are unchanged
- **GIVEN** every other route
- **WHEN** it is loaded
- **THEN** its carrier is not marked as leaving by this field and it has no guard radius

### Requirement: The bale's data
The bale SHALL be data. Its set piece (`set_pieces/the_bale.tres`): its name and text in Spanish and English, the crossing context, `min_island` 1, `chance` 0.05 and once a run. Its tuning (`fardo_tuning.tres`): the set piece it rolls (`the_bale`), the flotsam piece it floats (`fardo`), the run flags it sets (`set_piece:the_bale:adrift`, `set_piece:the_bale:agarrado`), how long each line shows (3.5 s) and its two lines in Spanish and English. The crossing tuning's flotsam table lists `fardo` last with weight 0, and the table's weighted draw never deals a row of weight 0. A smugglers file MAY name `comes_for_flag` (the run flag its crew comes for), `met_flag` (the run flag set when they leave after meeting the party) and `price_item` (the item their deal takes, one, instead of everything carried); each is empty by default, and the run's own smugglers name none. The bale's owners are a standing NPC (`npcs/lancheros_del_fardo.tres`) with a smugglers file naming `set_piece:the_bale:agarrado`, `set_piece:the_bale:cerrado` and `fardo`, their own talk file (with an `arrive_notice`), and their own look. Adding them needs no script edit beyond the fields. Solo: read the same.

#### Scenario: The bale's data loads
- **GIVEN** the game's content
- **WHEN** the bale's set piece, tuning, item and owners are loaded
- **THEN** the set piece is a crossing's at 0.05 from island 1, the tuning names `the_bale`, `fardo` and both flags, and the owners' smugglers file names the flag they come for, their met flag and the bale as their price

#### Scenario: A weight-0 row is never dealt
- **GIVEN** the crossing tuning's flotsam table with the bale last at weight 0
- **WHEN** ten thousand pieces are drawn by weight, the rounding fallback included
- **THEN** none of them is the bale

#### Scenario: The run's own smugglers are unchanged
- **GIVEN** the smugglers' file (`npc_smugglers_lancheros.tres`)
- **WHEN** it is loaded
- **THEN** it names no flag to come for, no met flag and no price item

### Requirement: A POI's sign read effects
`PoiData` SHALL have `sign_read_effects`, an array of `EffectData` the host lands on a player who reads the POI's sign ("A POI's sign rewards its reading"), each under its own `limit`; empty by default, so every POI's sign changes nothing as before. The content check SHALL report a POI with read effects and no sign (an empty `sign_es`), and an empty slot among them. `el_pilote.tres` names +5 Ánimo to the reader (`METER_ADD`, `ACTOR`, `ONCE_PER_RUN`) and the run flag `pilote_leido` (`SET_FLAG`).

#### Scenario: The piling's board in data
- **GIVEN** the content catalog
- **WHEN** `el_pilote` is read
- **THEN** its sign read effects are +5 Ánimo to the reader once a run and the flag `pilote_leido`, and every other POI names none

#### Scenario: Read effects need a sign
- **GIVEN** a POI with read effects and no `sign_es`
- **WHEN** the content check runs
- **THEN** it reports that POI

### Requirement: Sound food only
A `HAS_ITEM` condition and a `TAKE_ITEM` effect SHALL have a `sound_only` flag, off by default: on, units gone podrido are neither counted nor taken. The item tag `CATCH` marks the raw catch that salt keeps (raw fish, lobster, raw crab); it is appended after `SECRET`, so every saved tag keeps its number.

#### Scenario: One player with a rotten and a sound stack
- **GIVEN** one offline player with 1 podrido raw fish in one slot and 1 sound raw fish in another
- **WHEN** a use with `sound_only` counts and takes 1 raw fish
- **THEN** it counts 1 and takes the sound one

### Requirement: Who talks about a POI's sign
`PoiData` SHALL have `sign_talk_npcs`, an array of NPC ids in order of preference, empty by default; `el_pilote.tres` names `tomas` and `ramon`, and no other POI names any. The content check SHALL report a POI that names one but has no sign read effects (its reading is never told to the host), a named NPC that does not exist, one whose dialogue has no `call_sign_<poi id>` state with lines, and a line of that state without its Spanish or its English text or spoken by anyone but that NPC or the player.

#### Scenario: The piling's speakers in data
- **GIVEN** the content catalog
- **WHEN** it is validated
- **THEN** `el_pilote` names Tomás then Ramón, each has three lines in `call_sign_el_pilote`, the middle one the player's, and the check reports nothing

#### Scenario: A name with no lines
- **GIVEN** a POI with sign read effects that names an NPC whose dialogue has no such state
- **WHEN** the content check runs
- **THEN** it reports that POI and that NPC

### Requirement: A choice that takes time
`ChoiceData` SHALL carry `after_s` (0: at once) with the lines said when the wait starts and when it is due, in both languages, and `SetPieceData` SHALL carry `holds_water_tiles`, the reach within which drinking spots are shut while the piece is open (0: none).

#### Scenario: The queue's data
- **GIVEN** `la_cola` for one offline player
- **WHEN** its files are read
- **THEN** only the choice that asks who is last has a wait, and its words fit the panel in both languages

### Requirement: The chain variant condition
A condition of kind `CHAIN_VARIANT_IS` SHALL hold when the island the actor is on is the variant of its chain that the condition names. On a standard island, and with no session or island keeper, it SHALL not hold; `negate` inverts it as for any condition. Solo: it reads the same with one player.

#### Scenario: Solo on the standard lighthouse
- **GIVEN** one offline player on the standard lighthouse key
- **WHEN** `CHAIN_VARIANT_IS` `apagado` is checked for them
- **THEN** it does not hold, and on the dark lighthouse it does

### Requirement: A generator's start flag and variant
A generator's data MAY name a `start_flag`, the run flag the host sets when it is started, whatever the hour, and a `variant_id`, the only chain variant whose islands stand it. With neither it SHALL behave as before. Solo: data only.

#### Scenario: The lighthouse's lamp loads
- **GIVEN** the content catalog
- **WHEN** it loads `pois/lighthouse_tower.tres`
- **THEN** the tower names a lamp fed by the fuel jug, for the variant `apagado`, with the start flag `faro_prendido`, and the content check reports no errors

### Requirement: Stay data
A POI MAY name a stay (`PoiData.stay`, a `StayData`): the seconds of holding interact to say yes (`hold_s`), how far a player may be from the chair and keep their word (`within_tiles`), the run flags it waits for (`needs_flags`) and the cells it may stand on, from the POI's cell, in order (`cell_offsets`). The content check SHALL report a stay whose hold or reach is not positive, that waits for no flag, or that has no cell. Solo: read the same with one player.

#### Scenario: Solo, the family's stay is well formed
- **GIVEN** the shipped content and one offline player
- **WHEN** the content check runs
- **THEN** it reports nothing for `casa_de_la_familia`'s stay, and no other POI names one

#### Scenario: A chair that waits for nothing
- **GIVEN** a POI whose stay names no flag
- **WHEN** the content check runs
- **THEN** it reports that POI's stay

### Requirement: The patrol plane's data
The plane SHALL be data: its set piece (where, how often), its tuning (`avioneta_tuning.tres`: when, how it flies and sees, what it drops for one player and for each extra one, its flags, drawing and sound), the American cutter's tuning (`cutter_us_tuning.tres`, a `CutterTuning` with its own lines, flags and scene) and the two items it drops, which no other spawn draws.

#### Scenario: The data agrees
- **WHEN** the plane's and both cutters' tunings are loaded
- **THEN** the plane's flag is one of the American cutter's radio flags and none of Rodríguez's, both cutters' windows are as long, and every item it drops exists and fits one pick-up for four players

### Requirement: Power nearby
A condition of kind `POWER_NEARBY` SHALL hold when a heavy find `ref_id` of the actor's island lies or is carried within `radius_tiles` of them, and SHALL be false with no session or no heavy finds. A use refused by it SHALL say that it needs a battery beside it.

#### Scenario: Solo, the wire is short
- **GIVEN** one offline player with the GPS and a truck battery five tiles away
- **WHEN** they use it
- **THEN** it is refused, nothing is spent, and with the battery one tile away the same use works

### Requirement: A lamp aboard a ship
Generator data SHALL be able to name the spot of its POI's ship it stands on; empty, it stands on the POI's own cell. It SHALL also say whether it draws a lamp of its own. The content check reports a spot the ship's plan lacks. Solo: the same.

#### Scenario: A spot that is not there
- **GIVEN** a hull POI whose generator names a spot the plan lacks
- **WHEN** the content check runs
- **THEN** it reports the POI and the spot

### Requirement: Pry data
A POI MAY name what a tool pries out of it (`pry` on its data): the item, how many a pull gives, how many pulls a stay, and the kind of target the tool verb table works on. The content check SHALL report pry data with no item, a count or a number of pulls that is not positive, and a kind no tool verb works on. The item is checked as a reference. Adding plates to another POI is a data change.

#### Scenario: The hull's plates load
- **GIVEN** the content catalog
- **WHEN** it loads `pois/casco_carguero.tres`
- **THEN** its plates give `nails`, two a pull, four pulls, on the kind `nail_plate`, and the content check reports no errors

#### Scenario: Unusable plates
- **GIVEN** pry data with no item, no count, no pulls and a kind no tool works on
- **WHEN** the content check runs
- **THEN** it reports four errors

### Requirement: The trail's data
The machete's trail SHALL read its rules from `game/resources/trocha_tuning.tres`: the capability that cuts (CUT_PATH), the ground it cuts (mangrove), the share of a player's speed on a cut cell (0.8), the new cells a tool cuts for each use it loses (10), and the colours it is drawn in. Its checks SHALL report a missing capability, a share outside (0, 1] and a cell count that is not positive.

#### Scenario: The shipped trail
- **GIVEN** the trail's tuning
- **WHEN** it is loaded and checked
- **THEN** it cuts mangrove with CUT_PATH at 0.8, a use every 10 cells, and its checks report nothing

### Requirement: Sugar and the milordo
The game SHALL ship *Azúcar* (`azucar`), a material that stacks to 5 and is never spawned by tag, and the *Milordo* (`milordo`), a drink of +20 thirst and +3 Ánimo, the Ánimo at most once a day per player, with no water tag, no hunger, no energy and no revive. The sugar's one use (*Batir*, 5 s) SHALL need a rain cup in the bag and turn the cup and the sugar into a milordo, with no station; a seawater cup SHALL NOT make one. The freighter hull's galley SHALL hold 1 to 2 sugars. The same with one player offline.

#### Scenario: The galley's sugar
- **GIVEN** one offline player on the shipwreck reef
- **WHEN** they look in the freighter's galley
- **THEN** 1 to 2 sugars lie there with the galley's pot and cans, and they pick them up alone

#### Scenario: Stirred into a rain cup
- **GIVEN** one offline player with a sugar, a rain cup and a seawater cup in the bag and no bench near
- **WHEN** they use the sugar's *Batir*
- **THEN** they hold a milordo, the rain cup and one sugar are gone and the seawater cup stays

#### Scenario: Seawater makes none
- **GIVEN** one offline player with a sugar and only a seawater cup in the bag
- **WHEN** they try the sugar's *Batir*
- **THEN** the use is refused and nothing changes

#### Scenario: Once a day
- **GIVEN** one offline player at thirst 40 and morale 40 with two milordos
- **WHEN** they drink both on the same day
- **THEN** each gives +20 thirst, the first +3 Ánimo and the second no Ánimo

### Requirement: Sunken vault data
A POI MAY be a vault under water (`sunken_vault` on its data): how many of the island's the party may open, the seconds and reach of the dive that opens it, what it holds, its name and what is seen of it in both languages, and its frames. The content check SHALL report a sunken vault on a POI that does not stand, a pick count, dive time or reach that is not positive, one that holds nothing, a row that is not an item with one positive count, a missing name or note in either language, and a missing sheet. Its items are checked as references. Adding a sunken vault to another island is a data change.

#### Scenario: The yachts load
- **GIVEN** the content catalog
- **WHEN** it loads the six yachts
- **THEN** each asks 3 s and allows 3 of the set, and the content check reports no errors

#### Scenario: An unusable vault
- **GIVEN** a POI that does not stand, with a sunken vault of no picks, no contents, no English note and no sheet
- **WHEN** the content check runs
- **THEN** it reports five errors

### Requirement: Words for a woman and for a man
A text of the content, a menu or a script MAY hold a word in a man's form and a woman's in one mark, `{his|hers}`, in either language. Every text SHALL be shown with its marks read: in the form of the player it is said by or is about when it is about one, else in the form of the player of the screen it is on. A mark SHALL hold no `%` value. What is saved and what is sent between players SHALL keep its marks. A mark without a bar (`{rumbo}`) is no mark of these.

What people call the player (mijo, socio, compadre, hermano, brother, compañero, ciudadano, campeón, compay, chico) SHALL be read in a woman's form for her without a mark, when it stands as a call between signs or at an edge. A call to somebody who is not the player SHALL be written with both forms the same. "Asere", "mi amor" and "caballero" are for anybody.

Where one wording fits both and is as good, a text SHALL have one wording and no mark.

#### Scenario: Solo, a wet woman
- **GIVEN** exactly one offline player, a woman, soaked by the rain
- **WHEN** her HUD shows it
- **THEN** it reads "Mojá", and "Mojao" for a man

#### Scenario: A call
- **GIVEN** the line "Agua, socio."
- **WHEN** a companion says it on a woman's screen and on a man's
- **THEN** she reads "Agua, socia." and he reads "Agua, socio."

#### Scenario: Talk of somebody else
- **GIVEN** the line "Mi socio duerme."
- **WHEN** a woman reads it
- **THEN** it stays as it is

#### Scenario: No bar on the screen
- **GIVEN** every text of the content and the menus, in Spanish and in English
- **WHEN** it is read for a man and for a woman
- **THEN** none shows a bar or an empty mark

### Requirement: The landed-together condition
Content SHALL be able to ask whether the actor has reached Florida with an NPC before: the condition kind `LANDED_WITH` holds when in at least `amount` (1 when it says less) finished runs before this one the actor's party landed with the NPC `ref_id` ashore beside them, as their own profile counted it and the host checked it. `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: read the same with one player.

#### Scenario: Solo, one landing
- **GIVEN** one offline player whose profile counts one landing with Papo
- **WHEN** `LANDED_WITH` is checked for Papo with an amount of 1, and with an amount of 2
- **THEN** it holds for the first and not for the second

#### Scenario: A claim that is not checked by anybody else
- **GIVEN** a client that says it landed 100000 times with Papo and three with somebody who does not exist
- **WHEN** the host takes what its profile brings
- **THEN** Papo's count is the most the host allows and the other is dropped

#### Scenario: Older content keeps its kinds
- **GIVEN** the shipped content
- **WHEN** it loads with the new kind added
- **THEN** every condition saved before reads the same kind as before

### Requirement: The island index condition
A condition of kind `ISLAND_INDEX_AT_LEAST` SHALL hold when the island of the journey the actor's party is on, or left when it is at sea, is the condition's `amount` or a later one (1-based, never less than 1). With no journey known (no session, or no island keeper) it SHALL NOT hold, and `negate` inverts it as for any condition. Solo: it reads the same with one player.

#### Scenario: Solo on the second island
- **GIVEN** one offline player on the second island of the journey
- **WHEN** `ISLAND_INDEX_AT_LEAST` 2 and `ISLAND_INDEX_AT_LEAST` 3 are checked for them
- **THEN** the first holds and the second does not

#### Scenario: No journey
- **GIVEN** a player outside any session
- **WHEN** `ISLAND_INDEX_AT_LEAST` 1 is checked
- **THEN** it does not hold

### Requirement: The talked-to condition
Content SHALL be able to ask whether the actor has talked to an NPC in this run: the condition kind `TALKED_TO` holds when the host has opened a talk of the NPC `ref_id` for the actor since the run began. `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: read the same with one player.

#### Scenario: Solo, before and after
- **GIVEN** one offline player who has never talked to Suset in this run
- **WHEN** `TALKED_TO` is checked for her, and again after a talk with her
- **THEN** it does not hold the first time and holds the second

### Requirement: What play asks for is read from disk once
A set of the game's numbers, words or drawings that a script of the game hands out to the others SHALL be read from disk once, when it is first asked for, and kept for as long as the program runs, whether or not anything on the screen holds it. This holds alike for one player offline, a host and a client.

#### Scenario: Alone beside a finished raft
- **WHEN** exactly 1 player, offline, stands beside a finished raft with the HUD on the screen for 20 frames
- **THEN** in none of them are the sea's numbers read from disk

#### Scenario: Nobody holds what was asked for
- **WHEN** any of the shared sets is asked for, let go of and asked for again
- **THEN** the same object is given both times

#### Scenario: A new set of numbers
- **WHEN** the tests look through every script of the game for a function that asks for nothing and gives back what it has just read from disk
- **THEN** they find none
