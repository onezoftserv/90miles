class_name GeneratorData
extends DataPart
## el-apagon (island-generation "The resort's generator", content-data "Generator data"): a generator a
## POI names (PoiData.generator): a fitting that a fuel item starts and that lights a place while it
## runs in a lit phase (the resort's generator shed lights the hotel). Every number of it is here; the
## Generator fitting reads it. el-canal-68 (content-data "A generator's words and switches"): any fuelled
## light is one, with words and switches of its own (the buoy's lamp on its mast).

## The item a start pours in, whole: each use it has left is `seconds_per_use` of running (the fuel jug).
@export var fuel_item_id: StringName = &"bidon"
## Seconds of running each use of the fuel item gives (75: a full jug of 4 uses runs one night).
@export var seconds_per_use: float = 75.0
## Seconds of holding interact to start it (with fuel left, or pouring a jug in).
@export var start_hold_s: float = 6.0
## Seconds of holding interact to stop it while it runs (its fuel is kept).
@export var stop_hold_s: float = 0.5
## Seconds of holding interact to fix it once cut, before a companion who mends faster shortens it.
@export var fix_hold_s: float = 10.0
## The POI on whose cell its light stands (the hotel); empty, or a POI the island does not hold,
## stands the light on the generator itself.
@export var light_poi_id: StringName = &""
## The light it gives while it runs in a lit phase: a light kind with no item and no fuel of its own.
@export var light: LightKind = null
## The set piece (a SetPieceData id) whose start effects cut it: the apagón. Empty, nothing cuts it.
@export var outage_piece_id: StringName = &""

@export_group("Words and switches")
## el-canal-68: the name its HUD text keys are made from: the prompts `start_<words>`, `<words>_no_fuel`,
## `stop_<words>` and `fix_<words>`, the lines `<words>_fuel_left`, `<words>_started`, `<words>_empty`,
## `<words>_cut` and `<words>_fixed` (`generator`: the resort's; `farol`: the buoy's lamp).
@export var words: StringName = &"generator"
## el-canal-68: false burns till its fuel is gone and offers nothing while it burns (the buoy's lamp,
## whose cell its mast's sign shares).
@export var stoppable: bool = true
## el-canal-68: true offers a start with a dry tank only to a player holding the fuel item in hand
## (the buoy's lamp: anyone else at the mast reads its sign).
@export var fuel_in_hand: bool = false
## el-canal-68: the run flag the host sets the first moment it runs in a lit phase (the buoy's lamp:
## `pescador_farol`, the fisherman sees it). Empty: none.
@export var night_flag: StringName = &""
## la-luz-de-caridad: the run flag the host sets when it is started, whatever the hour (the dark
## lighthouse's lamp: `faro_prendido`, the beam on the last crossing). Empty: none.
@export var start_flag: StringName = &""
## la-luz-de-caridad: the chain variant it stands on (the dark lighthouse, apagado); on any other island
## its POI has no generator. Empty: every island its POI stands on.
@export var variant_id: StringName = &""
## el-farol-del-carguero: the spot of the POI's ship (a HullPlanData spot) it stands on (the freighter's
## lamp, in the captain's cabin). Empty: the POI's own cell.
@export var spot: StringName = &""

@export_group("Look")
## el-farol-del-carguero: it draws its own body, a ship's lamp on a bracket, lit or dark. False: whatever
## stands on its cell already shows it (the shed, the buoy's mast).
@export var draws_lamp: bool = false
## el-canal-68: puffs of exhaust while it runs and a wisp of black smoke when cut (the generator); a
## lamp has neither.
@export var exhaust: bool = true
## el-canal-68: where its lamp glows while it runs, in pixels from its cell's centre (the generator's
## bulb over the shed door; the buoy's lamp at the mast's top).
@export var lamp_offset: Vector2 = Vector2(0.0, -14.0)
## lo-que-se-prende: where its smoke leaves, in pixels from its cell's centre (the mouth of the shed's
## chimney). Read only with `exhaust`.
@export var exhaust_offset: Vector2 = Vector2(0.0, -16.0)
## la-candela-viva: the part of its building's picture that shakes while it runs, and where that part's corner
## is from its cell's centre. None: nothing shakes.
@export var engine: Texture2D = null
@export var engine_at: Vector2 = Vector2.ZERO

@export_group("Sounds")
## el-generador-suena (audio "The generator's hum and cough"): the loop heard near it while it runs, every
## peer, louder the nearer its own player stands (the resort's `generator_hum`). Empty: silent (a lamp).
@export var hum_id: StringName = &""
## el-generador-suena: the one-shot heard near it as it starts, runs dry or is cut (the resort's
## `generator_cough`). Empty: silent.
@export var cough_id: StringName = &""
## la-candela-y-el-ciclon: the one-shot heard near it as it starts, over that cough (the dead lighthouse's lamp
## coming back, a wick lamp catching). Empty: none.
@export var started_id: StringName = &""


## Seconds of running a fuel item with `uses` uses left gives.
func run_s_for(uses: int) -> float:
	return maxf(float(uses), 0.0) * maxf(seconds_per_use, 0.0)


## The ids it holds (a part inside a POI file, so ContentValidator checks them where it walks parts).
func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"fuel_item_id": &"items", &"light_poi_id": &"pois", &"outage_piece_id": &"set_pieces"}


## el-canal-68: the HUD key of its prompt `kind` (`start`, `no_fuel`, `stop`, `fix`), made from `words`.
func prompt_key(kind: String) -> StringName:
	if kind == "no_fuel":
		return StringName("%s_no_fuel" % words)
	return StringName("%s_%s" % [kind, words])


## el-canal-68: the HUD key of its line `kind` (`fuel_left`, `started`, `empty`, `cut`, `fixed`), made
## from `words`.
func line_key(kind: String) -> StringName:
	return StringName("%s_%s" % [words, kind])
