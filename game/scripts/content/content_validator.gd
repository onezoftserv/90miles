class_name ContentValidator
extends RefCounted
## Checks every content file a catalog can see (content-data spec): each file uses its
## folder's type, its id equals its file name, it has a Spanish name, and every id it
## references exists. Returns one readable message per problem; empty means valid.

## Guards against runaway nesting (and cycles) in embedded parts.
const MAX_PART_DEPTH := 16
## la-balsa-en-la-sala: the ground a set piece's site may stand on: dry walkable land (IslandLayout's
## WALKABLE without the shallows; a test holds them together). Listed here, since this script compiles
## with the smoke run's own, before any autoload, and IslandLayout reads one.
const SET_PIECE_GROUND: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.BEACH, DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB, DataEnums.Terrain.ROCK,
	DataEnums.Terrain.MANGROVE, DataEnums.Terrain.HAMMOCK, DataEnums.Terrain.CLIFF, DataEnums.Terrain.STEEL_DECK,
	DataEnums.Terrain.WRECK_INTERIOR, DataEnums.Terrain.ROTTEN_DECK,
]
## el-canal-68: the HUD text a generator's words are read from (HudText.PATH, not named: see
## `_check_generator_words`); kept once loaded.
const HUD_TEXT_PATH: String = "res://resources/hud_text.tres"
static var _hud_words: Resource = null
## la-onda-corta: the sound bank, read by its path (a radio's sound is checked against it).
const SOUND_BANK_PATH: String = "res://resources/sound_bank.tres"
static var _sounds: Resource = null
## la-candela-del-farallon (content-data "The cliff fire's data"): the cliff fire's tuning and the
## cutter's, read by their paths (CandelaTuning.PATH, CutterTuning.PATH) as the HUD text is.
const CANDELA_TUNING_PATH: String = "res://resources/candela_tuning.tres"
const CUTTER_TUNING_PATH: String = "res://resources/cutter_tuning.tres"
## la-candela-del-farallon: grounds no fire stands on, so none is a beacon ground: the water, and the
## mangrove roots (SitePlacer: nothing stands on the roots unless its recipe names them; the fire names
## none).
const NO_FIRE_GROUND: Array[DataEnums.Terrain] = [
	DataEnums.Terrain.DEEP, DataEnums.Terrain.SHALLOWS, DataEnums.Terrain.BRACKISH, DataEnums.Terrain.MANGROVE,
]


static func validate(catalog: ContentCatalog) -> PackedStringArray:
	var errors: PackedStringArray = []
	for folder: String in catalog.unregistered_folders():
		errors.append("%s: folder is not a registered content type, so its files are never checked" % folder)
	for type: StringName in catalog.types():
		errors.append_array(_validate_type(catalog, type))
	errors.append_array(check_cliff_fire(ResourceLoader.load(CANDELA_TUNING_PATH), ResourceLoader.load(CUTTER_TUNING_PATH), _hud_text()))
	return errors


## la-candela-del-farallon (content-data "The cliff fire's data"): the cliff fire's tuning has beacon
## grounds a fire stands on, positive seconds, a phase that counts, and a run flag with a line in the
## HUD text `hud` that is one of the radio flags of the cutter's tuning `cutter` (else its line would
## promise a cutter that never comes). Resources are read by their fields, never their classes.
static func check_cliff_fire(tuning: Resource, cutter: Resource, hud: Resource) -> PackedStringArray:
	var errors: PackedStringArray = []
	var where := "candela_tuning"
	if tuning == null:
		errors.append("%s: %s does not load" % [where, CANDELA_TUNING_PATH])
		return errors
	var grounds: Array = tuning.get(&"beacon_terrains")
	if grounds.is_empty():
		errors.append("%s: no beacon ground, so no fire is ever a beacon" % where)
	for ground: Variant in grounds:
		if NO_FIRE_GROUND.has(int(ground)):
			errors.append("%s: beacon ground %s takes no fire" % [where, DataEnums.Terrain.keys()[int(ground)]])
	if float(tuning.get(&"seen_after_s")) <= 0.0:
		errors.append("%s: seen_after_s must be positive" % where)
	var phases: Array = tuning.get(&"seen_phases")
	if phases.is_empty():
		errors.append("%s: no seen phase, so the guard never sees a beacon" % where)
	var flag: StringName = tuning.get(&"seen_flag")
	if flag.is_empty():
		errors.append("%s: seen_flag is empty" % where)
		return errors
	var lines: Dictionary = hud.get(&"flag_lines") if hud != null else {}
	var line: PackedStringArray = lines.get(flag, PackedStringArray())
	if line.is_empty() or line[0].strip_edges().is_empty():
		errors.append("%s: seen_flag %s has no flag line in the HUD text" % [where, flag])
	var radio: Array = cutter.get(&"radio_flags") if cutter != null else []
	if not radio.has(flag):
		errors.append("%s: seen_flag %s is not among the cutter's radio flags, so no cutter comes" % [where, flag])
	return errors


# The game's HUD text, loaded once by its path (see `_check_generator_words`).
static func _hud_text() -> Resource:
	if _hud_words == null:
		_hud_words = ResourceLoader.load(HUD_TEXT_PATH)
	return _hud_words


static func _validate_type(catalog: ContentCatalog, type: StringName) -> PackedStringArray:
	var errors: PackedStringArray = []
	var expected := catalog.script_for(type)
	var seen: Dictionary[StringName, bool] = {}
	for file: String in catalog.list_files(type):
		var file_id := StringName(file.get_basename())
		var where := "%s/%s" % [type, file_id]
		if seen.has(file_id):
			errors.append("%s: duplicate id, more than one file is named %s" % [where, file_id])
			continue
		seen[file_id] = true
		var res := ResourceLoader.load(catalog.folder_path(type).path_join(file))
		if res == null:
			errors.append("%s: file does not load" % where)
			continue
		if not is_instance_of(res, expected):
			errors.append("%s: expected %s, found %s" % [where, _script_name(expected), _resource_type_name(res)])
			continue
		var data := res as ContentData
		if data == null:
			errors.append("%s: %s is not a ContentData type" % [where, _script_name(expected)])
			continue
		if data.id != file_id:
			errors.append("%s: id is %s but the file name is %s" % [where, data.id, file_id])
		if data.requires_name() and data.name_es.strip_edges().is_empty():
			errors.append("%s: name_es is empty" % where)
		errors.append_array(_check_references(catalog, where, data))
		errors.append_array(_check_secret(where, data))
		errors.append_array(_check_patrol(where, data))
		errors.append_array(_check_squad(catalog, where, data))
		errors.append_array(_check_vessel_recipe(where, data))
		errors.append_array(_check_staged_recipe(where, data))
		errors.append_array(_check_hud_words(where, data))
		errors.append_array(_check_variant_overrides(where, data))
		errors.append_array(_check_set_pieces(catalog, where, data))
		errors.append_array(_check_hull(catalog, where, data))
		errors.append_array(_check_generator(catalog, where, data))
		errors.append_array(_check_bed(where, data))
		errors.append_array(_check_stay(where, data))
		errors.append_array(_check_radio(where, data))
		errors.append_array(_check_bundle_kind(catalog, where, data))
		errors.append_array(_check_take_down_word(where, data))
		errors.append_array(_check_own_dice(where, data))
		errors.append_array(_check_pry(where, data))
		errors.append_array(check_sunken_vault(where, data))
		errors.append_array(_check_dives(where, data))
		errors.append_array(_check_route_sounds(where, data))
		errors.append_array(check_sign_reads(where, data))
		errors.append_array(check_sign_talk(catalog, where, data))
		errors.append_array(check_perch_lines(where, data))
	return errors


# el-cofre-del-capitan (island-generation "Set pieces aboard a ship"): a chain's ship has a plan that can be
# stamped, with every spot, sign and set piece where it says. la-sala-de-maquinas: and the spots its POI
# names (the dives', the pry job's, the lamp's) are on that plan.
static func _check_hull(catalog: ContentCatalog, where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var chain := data as ChainData
	if chain == null or chain.hull == null:
		return errors
	for problem: String in chain.hull.problems():
		errors.append("%s: hull: %s" % [where, problem])
	if not catalog.has_entry(&"pois", chain.signature_poi_id):
		return errors
	var poi := catalog.get_entry(&"pois", chain.signature_poi_id) as PoiData
	for spot: StringName in [poi.dive_spot, poi.pry.spot if poi.pry != null else &"", poi.generator.spot if poi.generator != null else &""] as Array[StringName]:
		if not spot.is_empty() and chain.hull.spot(spot) == HullPlanData.NO_CELL:
			errors.append("%s: hull: its POI %s names the spot %s, which the plan lacks" % [where, poi.id, spot])
	return errors


# la-sala-de-maquinas (island-generation "The flooded engine room"): a POI that names what its dives call
# or sound like has dives, a range for the caller, and a sound the bank holds.
static func _check_dives(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData
	if poi == null:
		return errors
	if poi.dive_count <= 0 or poi.dive_prize_id.is_empty():
		if not poi.dive_calls_id.is_empty() or not poi.dive_sound.is_empty() or not poi.dive_spot.is_empty():
			errors.append("%s: it says how its dives go, and has none" % where)
		return errors
	if not poi.dive_calls_id.is_empty() and poi.dive_calls_range_tiles <= 0.0:
		errors.append("%s: what its dives call needs a range to hunt in" % where)
	if not poi.dive_sound.is_empty() and not _sound_in_bank(poi.dive_sound):
		errors.append("%s: its dives' sound %s is not in the sound bank" % [where, poi.dive_sound])
	return errors


# el-fallo (content-data "A POI's sign read effects"): a POI whose sign rewards its reading has a sign,
# and no empty slot among its read effects.
static func check_sign_reads(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData if data is PoiData else null
	if poi == null or poi.sign_read_effects.is_empty():
		return errors
	if poi.sign_es.is_empty():
		errors.append("%s: it has sign read effects but no sign (sign_es)" % where)
	for index: int in poi.sign_read_effects.size():
		if poi.sign_read_effects[index] == null:
			errors.append("%s: sign_read_effects[%d] is empty" % [where, index])
	return errors


# pies-secos (content-data "Who talks about a POI's sign"): a POI that names who talks about its sign has
# read effects (else the host never hears of a read), and each NPC it names has the exchange in its
# dialogue, both languages on every line, said by that NPC or the player. A name that is no NPC is the
# reference check's.
static func check_sign_talk(catalog: ContentCatalog, where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData if data is PoiData else null
	if poi == null or poi.sign_talk_npcs.is_empty():
		return errors
	if poi.sign_read_effects.is_empty():
		errors.append("%s: sign_talk_npcs is set with no sign read effects, so nobody ever talks about it" % where)
	for npc_id: StringName in poi.sign_talk_npcs:
		if not catalog.has_entry(&"npcs", npc_id):
			continue
		var npc := catalog.get_entry(&"npcs", npc_id) as NpcData
		var dialogue := catalog.get_entry(&"dialogue", npc.dialogue_id) as DialogueData if catalog.has_entry(&"dialogue", npc.dialogue_id) else null
		var named := StringName("call_sign_%s" % poi.id)
		var lines: Array[DialogueLineData] = []
		if dialogue != null:
			for state: DialogueStateData in dialogue.states:
				if state != null and state.state == named:
					lines = state.lines
					break
		if lines.is_empty():
			errors.append("%s: %s talks about its sign but has no lines in %s" % [where, npc_id, named])
		for line: DialogueLineData in lines:
			if line.text_es.strip_edges().is_empty() or line.text_en.strip_edges().is_empty():
				errors.append("%s: %s needs both its Spanish and its English text" % [where, line.id])
			if line.speaker_id != npc_id and line.speaker_id != &"player":
				errors.append("%s: %s is said by %s, not by %s or the player" % [where, line.id, line.speaker_id, npc_id])
	return errors


# la-nevera (content-data "A row laid last on its own dice"): only a POI's row laid last rolls from
# dice of its own.
static func _check_own_dice(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData if data is PoiData else null
	if poi == null:
		return errors
	for index: int in poi.loot.size():
		var row: SpawnEntryData = poi.loot[index]
		if row != null and row.own_dice and not row.laid_last:
			errors.append("%s: loot[%d] %s has dice of its own but is not laid last" % [where, index, row.ref_id])
	return errors


# la-nevera (content-data "A bundle's kind"): an item that names a kind of sealed bundle is that
# kind's bundle item; the kind's open structure's recipe and its left item exist; it holds 1 to the
# wire's stacks; food inside does not turn backwards; and its put, tie and no-room words are in the
# HUD text (the tie prompt with its label too).
static func _check_bundle_kind(catalog: ContentCatalog, where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var item := data as ItemData if data is ItemData else null
	if item == null or item.bundle_kind == null:
		return errors
	var kind: JabaTuning = item.bundle_kind
	if kind.bundle_item_id != item.id:
		errors.append("%s: its bundle kind's bundle item is %s, not this item" % [where, kind.bundle_item_id])
	if kind.open_recipe_id.is_empty() or not catalog.has_entry(&"recipes", kind.open_recipe_id):
		errors.append("%s: its bundle kind's open recipe %s does not exist" % [where, kind.open_recipe_id])
	if not kind.leaves_item_id.is_empty() and not catalog.has_entry(&"items", kind.leaves_item_id):
		errors.append("%s: its bundle kind leaves %s, which does not exist" % [where, kind.leaves_item_id])
	if kind.max_stacks < 1 or kind.max_stacks > JabaTuning.STACKS_MAX:
		errors.append("%s: its bundle kind holds %d stacks, not 1 to %d" % [where, kind.max_stacks, JabaTuning.STACKS_MAX])
	if kind.spoil_factor < 0.0:
		errors.append("%s: its bundle kind's spoil factor %s is below 0" % [where, kind.spoil_factor])
	if kind.tie_hold_s < 0.0:
		errors.append("%s: its bundle kind's hold %s is below 0" % [where, kind.tie_hold_s])
	if _hud_text() == null:
		errors.append("%s: the HUD text %s does not load, so its bundle kind's words cannot be read" % [where, HUD_TEXT_PATH])
		return errors
	var wanted: Array[Array] = [
		[&"prompt_verbs", kind.put_prompt_id], [&"prompt_verbs", kind.tie_prompt_id],
		[&"prompt_labels", kind.tie_prompt_id], [&"refusals", kind.no_room_refusal_id],
	]
	for pair: Array in wanted:
		var table: Dictionary = _hud_words.get(pair[0])
		var words: PackedStringArray = table.get(pair[1], PackedStringArray()) if table != null else PackedStringArray()
		if words.is_empty() or words[0].strip_edges().is_empty():
			errors.append("%s: its bundle kind's word %s is not in the HUD text's %s" % [where, pair[1], pair[0]])
	return errors


# la-nevera (crafting-inventory "A structure names its take-down verb"): a recipe that names its
# take-down verb names one the HUD text has.
static func _check_take_down_word(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var recipe := data as RecipeData if data is RecipeData else null
	if recipe == null or recipe.dismantle_prompt_id.is_empty():
		return errors
	var verbs: Dictionary = _hud_text().get(&"prompt_verbs") if _hud_text() != null else {}
	var words: PackedStringArray = verbs.get(recipe.dismantle_prompt_id, PackedStringArray())
	if words.is_empty() or words[0].strip_edges().is_empty():
		errors.append("%s: its take-down verb %s is not in the HUD text" % [where, recipe.dismantle_prompt_id])
	return errors


# la-trocha-y-el-alicate (content-data "Pry data"): a POI's pry spot gives a positive count a pull, a
# positive number of pulls a stay, and names a kind of target some tool verb works on (else nothing
# could ever pry it). Its item is checked as a reference.
static func _check_pry(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData
	if poi == null or poi.pry == null:
		return errors
	if poi.pry.item_id.is_empty():
		errors.append("%s: its pry spot gives no item (item_id)" % where)
	if poi.pry.per_pull <= 0:
		errors.append("%s: its pry spot's per_pull is not positive" % where)
	if poi.pry.pulls <= 0:
		errors.append("%s: its pry spot's pulls is not positive" % where)
	var table := ToolVerbTable.standard()
	var worked: bool = false
	if table != null:
		for verb: ToolVerb in table.verbs:
			if verb != null and verb.target_kind == poi.pry.tool_kind:
				worked = true
	if not worked:
		errors.append("%s: no tool verb works its pry spot's kind %s" % [where, poi.pry.tool_kind])
	return errors


## los-yates (content-data "Sunken vault data"): a POI that is a sunken vault stands (its anchor is where
## the hull lies), may be opened (a positive pick count, dive time and reach), holds something, every row
## an item with one positive count (its keeper hands over the row's count, unrolled), has its name and
## what it shows in both languages, and has a sheet to be drawn from.
static func check_sunken_vault(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData if data is PoiData else null
	if poi == null or poi.sunken_vault == null:
		return errors
	var vault: SunkenVaultData = poi.sunken_vault
	if not poi.stands:
		errors.append("%s: a sunken vault that does not stand is never kept" % where)
	if vault.picks <= 0 or vault.dive_s <= 0.0 or vault.reach_tiles <= 0.0:
		errors.append("%s: its sunken vault's picks, dive_s and reach_tiles must be positive" % where)
	if vault.contents.is_empty():
		errors.append("%s: its sunken vault holds nothing" % where)
	for index: int in vault.contents.size():
		var row: SpawnEntryData = vault.contents[index]
		if row == null or row.kind != SpawnEntryData.Kind.ITEM or row.count.x <= 0 or row.count.x != row.count.y:
			errors.append("%s: sunken vault contents[%d] is not an item with one positive count" % [where, index])
	for line: String in [vault.name_es, vault.name_en, vault.peek_es, vault.peek_en]:
		if line.is_empty():
			errors.append("%s: its sunken vault's name and peek need both languages" % where)
			break
	if vault.sheet == null:
		errors.append("%s: its sunken vault has no sheet" % where)
	return errors


## el-galleguito (content-data "Perch lines on a creature"): a creature's perch lines belong to a
## perch rider (anything else never says them), each has its Spanish and its English, and the
## dropping line comes with its time (and the time with its line).
static func check_perch_lines(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var creature := data as CreatureData if data is CreatureData else null
	if creature == null:
		return errors
	var lines: Dictionary[String, DialogueLineData] = {
		"rider": creature.perch_rider_line,
		"seen": creature.perch_seen_line,
		"theft": creature.perch_theft_line,
		"dropping": creature.perch_dropping_line,
	}
	var named: PackedStringArray = []
	for moment: String in lines:
		if lines[moment] != null:
			named.append(moment)
	if named.is_empty():
		if creature.perch_dropping_after_s > 0.0:
			errors.append("%s: perch_dropping_after_s is set with no dropping line" % where)
		return errors
	if creature.behavior != CreatureData.Behavior.PERCH_RIDE:
		errors.append("%s: perch lines (%s) on a creature that does not ride perched are never said" % [where, ", ".join(named)])
		return errors
	for moment: String in named:
		var line: DialogueLineData = lines[moment]
		if line.text_es.strip_edges().is_empty() or line.text_en.strip_edges().is_empty():
			errors.append("%s: the %s line needs both its Spanish and its English text" % [where, moment])
	if creature.perch_dropping_line != null and creature.perch_dropping_after_s <= 0.0:
		errors.append("%s: the dropping line needs a positive perch_dropping_after_s" % where)
	if creature.perch_dropping_line == null and creature.perch_dropping_after_s > 0.0:
		errors.append("%s: perch_dropping_after_s is set with no dropping line" % where)
	return errors


# la-cama (content-data "Bed data"): a POI's bed takes some time to lie down in and a whole day of
# some seconds to sleep.
static func _check_bed(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData
	if poi == null or poi.bed == null:
		return errors
	if poi.bed.day_s <= 0.0:
		errors.append("%s: its bed's day is not positive (day_s)" % where)
	if poi.bed.hold_s <= 0.0:
		errors.append("%s: its bed's hold is not positive (hold_s)" % where)
	return errors


# los-que-se-quedan (content-data "Stay data"): a POI's chair takes some time to say yes at, asks the
# party to be near it, waits for a flag (never offered on landing) and has cells to stand on.
static func _check_stay(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData
	if poi == null or poi.stay == null:
		return errors
	if poi.stay.hold_s <= 0.0:
		errors.append("%s: its chair's hold is not positive (hold_s)" % where)
	if poi.stay.within_tiles <= 0.0:
		errors.append("%s: its chair's reach is not positive (within_tiles)" % where)
	if poi.stay.needs_flags.is_empty() or poi.stay.needs_flags.has(&""):
		errors.append("%s: its chair waits for no run flag (needs_flags)" % where)
	if poi.stay.cell_offsets.is_empty():
		errors.append("%s: its chair has no cell to stand on (cell_offsets)" % where)
	return errors


# la-onda-corta (content-data "Radio data"): a POI's radio is powered by a heavy find; its power reach,
# hold, hiss and hearing are positive; its sound is in the sound bank (read by its path, like the HUD
# text); and it holds broadcasts, each with an id of its own, a station and words in both languages.
static func _check_radio(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData
	if poi != null:
		errors.append_array(_check_voice(where, poi.voice))
	if poi == null or poi.radio == null:
		return errors
	var radio: RadioData = poi.radio
	if radio.battery_id.is_empty() or HeavyTable.standard().row_for(radio.battery_id) == null:
		errors.append("%s: its radio's battery %s is not a heavy find" % [where, radio.battery_id])
	var numbers: Dictionary[String, float] = {
		"power_tiles": radio.power_tiles, "hold_s": radio.hold_s, "between_s": radio.between_s, "hear_tiles": radio.hear_tiles,
	}
	for field: String in numbers:
		if numbers[field] <= 0.0:
			errors.append("%s: its radio's %s is not positive" % [where, field])
	if not _sound_in_bank(radio.sound_id):
		errors.append("%s: its radio's sound %s is not in the sound bank" % [where, radio.sound_id])
	if radio.broadcasts.is_empty():
		errors.append("%s: its radio has no broadcasts" % where)
	var seen: Array[StringName] = []
	for index: int in radio.broadcasts.size():
		var entry: TextEntryData = radio.broadcasts[index]
		if entry == null or entry.id.is_empty():
			errors.append("%s: its radio's broadcast %d has no id" % [where, index])
			if entry == null:
				continue
		elif seen.has(entry.id):
			errors.append("%s: its radio has two broadcasts %s" % [where, entry.id])
		seen.append(entry.id)
		var named: String = String(entry.id) if not entry.id.is_empty() else str(index)
		if entry.heading_es.strip_edges().is_empty() or entry.heading_en.strip_edges().is_empty():
			errors.append("%s: its radio's broadcast %s has no station in Spanish and English" % [where, named])
		if entry.body_es.strip_edges().is_empty() or entry.body_en.strip_edges().is_empty():
			errors.append("%s: its radio's broadcast %s has no words in Spanish and English" % [where, named])
	return errors


# la-balsa-suena: the sounds a route names are in the sound bank, and its voice under way is sound.
static func _check_route_sounds(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var route := data as RouteData
	if route == null:
		return errors
	errors.append_array(_check_voice(where, route.ride_voice))
	for sound: StringName in [route.launch_sound_id, route.hit_sound_id, route.paddle_sound_id, route.deck_step_id] as Array[StringName]:
		if not sound.is_empty() and not _sound_in_bank(sound):
			errors.append("%s: its sound %s is not in the sound bank" % [where, sound])
	return errors


# cada-cayo-suena: the voice of a POI or a set piece is sound and its sound is in the sound bank.
static func _check_voice(where: String, voice: PlaceVoice) -> PackedStringArray:
	var errors: PackedStringArray = []
	if voice == null:
		return errors
	for problem: String in voice.problems():
		errors.append("%s: its voice: %s" % [where, problem])
	if not voice.sound_id.is_empty() and not _sound_in_bank(voice.sound_id):
		errors.append("%s: its voice's sound %s is not in the sound bank" % [where, voice.sound_id])
	return errors


# la-onda-corta: whether the sound bank holds `id` (read by its path, like the HUD text).
static func _sound_in_bank(id: StringName) -> bool:
	if id.is_empty():
		return false
	if _sounds == null:
		_sounds = ResourceLoader.load(SOUND_BANK_PATH)
	return _sounds != null and _sounds.has_method(&"entry") and _sounds.call(&"entry", id) != null


# el-apagon (content-data "Generator data"): a POI's generator names an item for its fuel, gives a light
# with a radius, runs some seconds on each use, names a POI to light and a set piece to cut it only when
# they exist, and that set piece's start effects are LIGHTS_OUT alone (the only kind a generator reads).
static func _check_generator(catalog: ContentCatalog, where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var poi := data as PoiData
	if poi == null or poi.generator == null:
		return errors
	var generator: GeneratorData = poi.generator
	if generator.fuel_item_id.is_empty() or not catalog.has_entry(&"items", generator.fuel_item_id):
		errors.append("%s: its generator's fuel %s is not an item" % [where, generator.fuel_item_id])
	if generator.seconds_per_use <= 0.0:
		errors.append("%s: its generator runs no time on a use of its fuel (seconds_per_use)" % where)
	if generator.start_hold_s < 0.0 or generator.stop_hold_s < 0.0 or generator.fix_hold_s < 0.0:
		errors.append("%s: its generator has a negative hold" % where)
	if generator.light == null or generator.light.light_radius_tiles <= 0.0:
		errors.append("%s: its generator gives no light (a light kind with a radius)" % where)
	if not generator.light_poi_id.is_empty() and not catalog.has_entry(&"pois", generator.light_poi_id):
		errors.append("%s: its generator lights %s, which is not a POI" % [where, generator.light_poi_id])
	errors.append_array(_check_generator_words(where, generator))
	# el-generador-suena: a sound it names is in the sound bank.
	for sound: StringName in [generator.hum_id, generator.cough_id, generator.started_id]:
		if not sound.is_empty() and not _sound_in_bank(sound):
			errors.append("%s: its generator's sound %s is not in the sound bank" % [where, sound])
	if generator.outage_piece_id.is_empty():
		return errors
	var piece := catalog.get_entry(&"set_pieces", generator.outage_piece_id) as SetPieceData if catalog.has_entry(&"set_pieces", generator.outage_piece_id) else null
	if piece == null:
		errors.append("%s: its generator's apagón %s is not a set piece" % [where, generator.outage_piece_id])
		return errors
	var cuts: bool = false
	for effect: EffectData in piece.on_start_effects:
		if effect == null:
			continue
		if effect.kind == EffectData.Kind.LIGHTS_OUT:
			cuts = true
		else:
			errors.append("%s: its generator's apagón %s starts with %s, which a generator does not read (only LIGHTS_OUT)" % [where, piece.id, EffectData.Kind.keys()[effect.kind]])
	if not cuts:
		errors.append("%s: its generator's apagón %s has no LIGHTS_OUT start effect, so it cuts nothing" % [where, piece.id])
	return errors


# el-canal-68 (content-data "A generator's words and switches"): the HUD text has the prompts and lines
# its words make that it can show: the start, the stop and the fuel left (the running prompt's target)
# when it can be stopped, "needs fuel" when its start is offered to a player with no jug, the empty
# tank, and the cut and the fix when an apagón can cut it. The HUD text is read by its path, never by its class: this file compiles before the autoloads
# exist (the smoke run), and the HUD text's class reaches one.
static func _check_generator_words(where: String, generator: GeneratorData) -> PackedStringArray:
	var errors: PackedStringArray = []
	if _hud_text() == null:
		errors.append("%s: the HUD text %s does not load, so its generator's words cannot be read" % [where, HUD_TEXT_PATH])
		return errors
	var verbs: Dictionary = _hud_words.get(&"prompt_verbs")
	var lines: Dictionary = _hud_words.get(&"lines")
	var wanted: Array[Array] = [[verbs, generator.prompt_key("start")], [lines, generator.line_key("empty")]]
	if generator.stoppable:
		wanted.append([verbs, generator.prompt_key("stop")])
		wanted.append([lines, generator.line_key("fuel_left")])
	if not generator.fuel_in_hand:
		wanted.append([verbs, generator.prompt_key("no_fuel")])
	if not generator.outage_piece_id.is_empty():
		wanted.append([verbs, generator.prompt_key("fix")])
		wanted.append([lines, generator.line_key("cut")])
		wanted.append([lines, generator.line_key("fixed")])
	for pair: Array in wanted:
		var table: Dictionary = pair[0]
		var key: StringName = pair[1]
		var words: PackedStringArray = table.get(key, PackedStringArray())
		if words.is_empty() or words[0].strip_edges().is_empty():
			errors.append("%s: its generator's words (%s) have no HUD text %s" % [where, generator.words, key])
	return errors


# la-boya (island-generation "A chain variant's generation overrides"): every override of a chain's
# variants names a stored field of the chain, not one the chain keeps, with a value of that field's type.
static func _check_variant_overrides(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var chain := data as ChainData
	if chain == null:
		return errors
	for variant: ChainVariantData in chain.variants:
		if variant == null:
			continue
		for problem: String in variant.override_problems(chain):
			errors.append("%s: %s" % [where, problem])
	return errors


# la-balsa-en-la-sala (content-data "Set-piece choices as data"): a set piece's choices each have an
# id of their own and words, and a refusal when they have needs; a LAY_VESSEL names a vessel built at a
# site and at most one fitting of it; the piece's name, words and choices fit its panel whole. A drawn
# island's set-piece cells (its own and its drawn variants') name set pieces and stand on walkable
# ground inside its rows. A missing recipe is the reference check's to report, not reported twice.
static func _check_set_pieces(catalog: ContentCatalog, where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var piece := data as SetPieceData
	if piece != null:
		errors.append_array(_check_voice(where, piece.voice))
		var ids: Dictionary[StringName, bool] = {}
		for i: int in piece.choices.size():
			var choice: ChoiceData = piece.choices[i]
			if choice == null:
				errors.append("%s: choices[%d] is empty" % [where, i])
				continue
			if choice.id.is_empty() or ids.has(choice.id):
				errors.append("%s: choices[%d] needs an id of its own" % [where, i])
			ids[choice.id] = true
			if choice.label_es.strip_edges().is_empty():
				errors.append("%s: choice %s has no words (label_es)" % [where, choice.id])
			if not choice.needs.is_empty() and choice.refusal_es.strip_edges().is_empty():
				errors.append("%s: choice %s has needs but no refusal (refusal_es)" % [where, choice.id])
			# lo-callado: what its place is heard making as it is taken.
			if not choice.outcome_sound_id.is_empty() and not _sound_in_bank(choice.outcome_sound_id):
				errors.append("%s: choice %s's sound %s is not in the sound bank" % [where, choice.id, choice.outcome_sound_id])
			for effect: EffectData in choice.effects:
				if effect != null and effect.kind == EffectData.Kind.LAY_VESSEL:
					errors.append_array(_check_lay_vessel(catalog, "%s: choice %s" % [where, choice.id], effect))
		if not piece.choices.is_empty():
			for locale: String in ["es", "en"]:
				if not SetPieceRows.fits(piece, locale):
					errors.append("%s: its name, words and choices do not fit the set-piece panel (%s)" % [where, locale])
	var layouts: Dictionary[String, IslandLayoutData] = {}
	var variants: Array[ChainVariantData] = []
	var layout := data as IslandLayoutData
	if layout != null:
		layouts[where] = layout
		variants = layout.variants
	var chain := data as ChainData
	if chain != null:
		variants = chain.variants
	for variant: ChainVariantData in variants:
		if variant != null and variant.layout != null:
			layouts["%s variant %s" % [where, variant.id]] = variant.layout
	for label: String in layouts:
		errors.append_array(_check_set_piece_cells(catalog, label, layouts[label]))
	return errors


static func _check_lay_vessel(catalog: ContentCatalog, where: String, effect: EffectData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var vessel := catalog.get_entry(&"recipes", effect.ref_id) as RecipeData if catalog.has_entry(&"recipes", effect.ref_id) else null
	if vessel != null and (vessel.output_kind != RecipeData.OutputKind.VESSEL or not vessel.build_site):
		errors.append("%s: LAY_VESSEL lays %s, which is not a vessel built at a site" % [where, effect.ref_id])
	if effect.param.is_empty():
		return errors
	var fitting := catalog.get_entry(&"recipes", effect.param) as RecipeData if catalog.has_entry(&"recipes", effect.param) else null
	if fitting == null or fitting.output_kind != RecipeData.OutputKind.VESSEL_UPGRADE:
		errors.append("%s: LAY_VESSEL's fitting %s is not a vessel fitting (a VESSEL_UPGRADE recipe)" % [where, effect.param])
	return errors


static func _check_set_piece_cells(catalog: ContentCatalog, where: String, layout: IslandLayoutData) -> PackedStringArray:
	var errors: PackedStringArray = []
	for id: StringName in layout.set_piece_cells:
		var cell: Vector2i = layout.set_piece_cells[id]
		if not catalog.has_entry(&"set_pieces", id):
			errors.append("%s: set_piece_cells names %s, which is not a set piece" % [where, id])
		if cell.y < 0 or cell.y >= layout.rows.size() or cell.x < 0 or cell.x >= layout.rows[cell.y].length():
			errors.append("%s: set piece %s stands outside the rows at %s" % [where, id, cell])
			continue
		var glyph: String = layout.rows[cell.y][cell.x]
		if not layout.terrain_glyphs.has(glyph) or not SET_PIECE_GROUND.has(layout.terrain_glyphs[glyph]):
			errors.append("%s: set piece %s stands on %s, which is not dry walkable ground" % [where, id, cell])
	return errors


# island-pressure (crafting-inventory "Build stages", "Work costs"): a staged recipe is a build site
# whose stages add up to its inputs and its time, each stage with work time and names in both
# languages; stages take items only, never tags. A work cost is never negative.
static func _check_staged_recipe(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var recipe := data as RecipeData
	if recipe == null:
		return errors
	if recipe.work_energy_per_s < 0.0 or recipe.work_thirst_per_s < 0.0:
		errors.append("%s: a work cost is never negative" % where)
	if recipe.exhausted_work_factor < 0.0 or recipe.exhausted_work_factor > 1.0:
		errors.append("%s: the slow-work factor is between 0 and 1" % where)
	if not recipe.is_staged():
		return errors
	if not recipe.build_site:
		errors.append("%s: only a build site has stages" % where)
	if not recipe.input_tags.is_empty():
		errors.append("%s: a staged recipe takes items only, no tag inputs" % where)
	var summed: Dictionary[StringName, int] = {}
	var time_s: float = 0.0
	for i: int in recipe.stages.size():
		var stage: BuildStageData = recipe.stages[i]
		if stage == null:
			errors.append("%s: stage %d is empty" % [where, i + 1])
			continue
		if stage.name_es.strip_edges().is_empty() or stage.name_en.strip_edges().is_empty():
			errors.append("%s: stage %d needs a Spanish and an English name" % [where, i + 1])
		if stage.time_s <= 0.0:
			errors.append("%s: stage %d has no work time (time_s must be above 0)" % [where, i + 1])
		time_s += stage.time_s
		for id: StringName in stage.inputs:
			summed[id] = summed.get(id, 0) + stage.inputs[id]
	if summed != recipe.inputs:
		errors.append("%s: the stages' inputs %s do not add up to the recipe's %s" % [where, summed, recipe.inputs])
	if absf(time_s - recipe.time_s) > 0.001:
		errors.append("%s: the stages' times add up to %s s, not the recipe's %s s" % [where, time_s, recipe.time_s])
	return errors


# hud-clarity, content-data "Short names for counts" and "Launch lines": the objective row fits 27
# glyphs, so a count noun is lower case and at most 8 characters and a launch line at most 27.
static func _check_hud_words(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var item := data as ItemData if data is ItemData else null
	if item != null:
		for field: String in ["short_name_es", "short_name_en"]:
			var noun: String = item.get(field)
			if noun.length() > ItemData.SHORT_NAME_MAX:
				errors.append("%s: %s \"%s\" is longer than %d characters" % [where, field, noun, ItemData.SHORT_NAME_MAX])
			elif noun != noun.to_lower():
				errors.append("%s: %s \"%s\" must be lower case" % [where, field, noun])
	var layout := data as IslandLayoutData if data is IslandLayoutData else null
	if layout != null:
		for field: String in ["launch_line_es", "launch_line_en"]:
			var line: String = layout.get(field)
			if line.length() > IslandLayoutData.LAUNCH_LINE_MAX:
				errors.append("%s: %s \"%s\" is longer than %d characters" % [where, field, line, IslandLayoutData.LAUNCH_LINE_MAX])
		# la-esperanza: a drawn island's rolled row is a route it offers only some runs.
		for i: int in layout.route_rows.size():
			var row: ChainRouteEntryData = layout.route_rows[i]
			if row == null:
				errors.append("%s: route_rows[%d] is empty" % [where, i])
			elif layout.route_ids.has(row.route_id) or row.guaranteed:
				errors.append("%s: route_rows[%d] %s is always offered, so it is no rolled row" % [where, i, row.route_id])
			elif row.chance <= 0.0 or row.chance >= 1.0:
				errors.append("%s: route_rows[%d] %s needs a chance between 0 and 1, not %s" % [where, i, row.route_id, row.chance])
	return errors


# island-stop "Mending a built raft", "Raft fittings": a mend restores integrity and a fitting
# raises the maximum or changes the vessel at sea; both are worked on the raft itself, never at a
# bench or as a placed site.
static func _check_vessel_recipe(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var recipe := data as RecipeData
	if recipe == null:
		return errors
	var kind := recipe.output_kind
	if kind != RecipeData.OutputKind.VESSEL_REPAIR and kind != RecipeData.OutputKind.VESSEL_UPGRADE and kind != RecipeData.OutputKind.VESSEL_TIE:
		return errors
	if recipe.station != RecipeData.Station.NONE or recipe.build_site:
		errors.append("%s: a vessel recipe is worked on the raft: station NONE and no build site" % where)
	if kind == RecipeData.OutputKind.VESSEL_REPAIR and recipe.integrity_delta <= 0.0:
		errors.append("%s: a mend restores no integrity (integrity_delta must be above 0)" % where)
	if kind == RecipeData.OutputKind.VESSEL_UPGRADE and recipe.integrity_delta <= 0.0 and recipe.vessel_modifiers.is_empty():
		errors.append("%s: a fitting does nothing (no integrity_delta and no vessel modifier)" % where)
	for modifier: ModifierData in recipe.vessel_modifiers:
		if modifier == null or modifier.scope != ModifierData.Scope.VESSEL:
			errors.append("%s: a fitting's modifiers apply to the vessel (scope VESSEL)" % where)
		# el-hoyo-azul: an outboard SETs the share of the crossing it pushes, above 0 and at most 0.9.
		elif modifier.stat == ModifierData.Stat.VESSEL_MOTOR_SHARE and (modifier.op != ModifierData.Op.SET or modifier.value <= 0.0 or modifier.value > 0.9):
			errors.append("%s: a motor share is SET above 0 and at most 0.9" % where)
	return errors


# guardacostas-capture "Shore squad data": a patrol creature that names a squad lands soldiers that
# search and capture, with a touch and a free radius, its calls in both languages, a scene and a
# commander. A missing id is the reference check's to report, so it is not reported twice here.
static func _check_squad(catalog: ContentCatalog, where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var creature := data as CreatureData if data is CreatureData else null
	if creature == null or creature.patrol == null:
		return errors
	var patrol: PatrolData = creature.patrol
	if patrol.squad_size <= 0 and patrol.squad_creature_id.is_empty():
		return errors
	if patrol.squad_size < 1:
		errors.append("%s: squad_size %d must be at least 1 for a patrol with a squad" % [where, patrol.squad_size])
	if patrol.squad_creature_id.is_empty():
		errors.append("%s: squad_creature_id is empty for a patrol with a squad" % where)
	elif catalog.has_entry(&"creatures", patrol.squad_creature_id):
		var soldier := catalog.get_entry(&"creatures", patrol.squad_creature_id) as CreatureData
		if soldier != null and soldier.behavior != CreatureData.Behavior.SEARCH_CAPTURE:
			errors.append("%s: squad creature %s must have the SEARCH_CAPTURE behavior" % [where, patrol.squad_creature_id])
	if patrol.capture_touch_tiles <= 0.0 or patrol.capture_touch_s <= 0.0:
		errors.append("%s: capture_touch_tiles and capture_touch_s must be above 0" % where)
	if patrol.free_guard_radius_tiles <= 0.0:
		errors.append("%s: free_guard_radius_tiles must be above 0" % where)
	if patrol.capture_dialogue_id.is_empty():
		errors.append("%s: capture_dialogue_id names no scene" % where)
	if patrol.commander_npc_id.is_empty():
		errors.append("%s: commander_npc_id names no commander" % where)
	for lines: Array in [
		["squad_land_lines_es", patrol.squad_land_lines_es], ["squad_land_lines_en", patrol.squad_land_lines_en],
		["squad_spot_lines_es", patrol.squad_spot_lines_es], ["squad_spot_lines_en", patrol.squad_spot_lines_en],
		["squad_leave_lines_es", patrol.squad_leave_lines_es], ["squad_leave_lines_en", patrol.squad_leave_lines_en],
	]:
		if (lines[1] as PackedStringArray).is_empty():
			errors.append("%s: %s needs at least one line" % [where, lines[0]])
	return errors


# secret-cay "Secret items": no item-tag spawn may ever draw a secret item, so its weight is 0.
static func _check_secret(where: String, data: ContentData) -> PackedStringArray:
	var item := data as ItemData if data is ItemData else null
	if item != null and item.tags.has(DataEnums.ItemTag.SECRET) and item.spawn_weight > 0.0:
		return PackedStringArray(["%s: a secret item must have spawn_weight 0, not %s" % [where, item.spawn_weight]])
	return PackedStringArray()


# guardacostas-stealth: a PATROL-tagged creature has a patrol part whose lap fits its period,
# whose cone and range make a light, whose meter drains and which has loudhailer lines. A boat that
# passes by (la-lancha-de-las-seis) loops with the day, names its report flag and needs no alert.
static func _check_patrol(where: String, data: ContentData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var creature := data as CreatureData if data is CreatureData else null
	if creature == null or not creature.creature_tags.has(DataEnums.CreatureTag.PATROL):
		return errors
	var patrol: PatrolData = creature.patrol
	if patrol == null:
		errors.append("%s: a PATROL creature needs a patrol part" % where)
		return errors
	if patrol.route_lap_s >= patrol.route_period_s - patrol.horizon_warning_s:
		errors.append("%s: route_lap_s %s must be shorter than route_period_s %s minus horizon_warning_s %s" % [where, patrol.route_lap_s, patrol.route_period_s, patrol.horizon_warning_s])
	if patrol.route_lap_s <= 0.0:
		errors.append("%s: route_lap_s must be above 0" % where)
	if patrol.spot_time_s <= 0.0:
		errors.append("%s: spot_time_s must be above 0" % where)
	# la-lancha-de-las-seis: a boat that passes by loops with the day, names its report and never alerts.
	if patrol.passes_by:
		if not is_equal_approx(patrol.route_period_s, DayClock.DAY_S):
			errors.append("%s: a boat that passes by loops with the day: route_period_s must be %s, not %s" % [where, DayClock.DAY_S, patrol.route_period_s])
		if patrol.pass_at_s < 0.0 or patrol.pass_at_s >= DayClock.DAY_S:
			errors.append("%s: pass_at_s %s must be from 0 to under %s" % [where, patrol.pass_at_s, DayClock.DAY_S])
		if patrol.report_flag.is_empty():
			errors.append("%s: a boat that passes by needs a report_flag" % where)
	elif patrol.alert_s <= 0.0:
		errors.append("%s: alert_s must be above 0" % where)
	# la-moto: a patrol that never lights a searchlight (no searchlight_phases) needs no cone.
	if not patrol.searchlight_phases.is_empty():
		if patrol.searchlight_cone_deg <= 0.0 or patrol.searchlight_cone_deg > 180.0:
			errors.append("%s: searchlight_cone_deg %s must be above 0 and at most 180" % [where, patrol.searchlight_cone_deg])
		if patrol.searchlight_range_tiles <= 0.0:
			errors.append("%s: searchlight_range_tiles must be above 0" % where)
	if patrol.spot_drain_per_s <= 0.0:
		errors.append("%s: spot_drain_per_s must be above 0" % where)
	var needed: Array = []
	if not patrol.passes_by:
		needed.append_array([["alert_lines_es", patrol.alert_lines_es], ["alert_lines_en", patrol.alert_lines_en]])
	needed.append_array([["give_up_lines_es", patrol.give_up_lines_es], ["give_up_lines_en", patrol.give_up_lines_en]])
	for lines: Array in needed:
		if (lines[1] as PackedStringArray).is_empty():
			errors.append("%s: %s needs at least one line" % [where, lines[0]])
	errors.append_array(_check_vigilance(where, patrol))
	errors.append_array(_check_other_ways(where, patrol))
	return errors


# atencion-atencion: the other ways of a line are for a cause or a level that has its plain line, and there
# are as many in one language as in the other.
static func _check_other_ways(where: String, patrol: PatrolData) -> PackedStringArray:
	var errors: PackedStringArray = []
	for cause: StringName in patrol.cause_more_es.keys() + patrol.cause_more_en.keys():
		var es: PackedStringArray = patrol.cause_more_es.get(cause, PackedStringArray())
		var en: PackedStringArray = patrol.cause_more_en.get(cause, PackedStringArray())
		if es.size() != en.size() or not patrol.cause_lines_es.has(cause) or not patrol.cause_lines_en.has(cause):
			errors.append("%s: cause_more_es and cause_more_en need the same number of lines for %s, which needs its cause_lines" % [where, cause])
	if patrol.taken_lines_es.size() != patrol.taken_lines_en.size():
		errors.append("%s: taken_lines_es and taken_lines_en need the same number of lines" % where)
	var levels: int = patrol.vigil_lines_es.size()
	if patrol.vigil_more_es.size() > levels or patrol.vigil_more_es.size() != patrol.vigil_more_en.size():
		errors.append("%s: vigil_more_es and vigil_more_en need one list per vigil_lines line" % where)
		return errors
	for level: int in patrol.vigil_more_es.size():
		if patrol.vigil_more_es[level].size() != patrol.vigil_more_en[level].size():
			errors.append("%s: vigil_more_es and vigil_more_en need the same number of lines for level %d" % [where, level + 1])
	if patrol.vigil_echo_es.is_empty() != patrol.vigil_echo_en.is_empty():
		errors.append("%s: vigil_echo_es and vigil_echo_en go together" % where)
	return errors


# la-vigilancia: the levels begin in rising order, none inside the landing grace, and each level has
# its line in both languages; the per-level effects have no more entries than levels.
static func _check_vigilance(where: String, patrol: PatrolData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var levels: int = patrol.vigil_after_s.size()
	var before: float = -INF
	for after: float in patrol.vigil_after_s:
		if after <= before:
			errors.append("%s: vigil_after_s must rise" % where)
		if after < patrol.landing_squad_grace_s:
			errors.append("%s: vigil_after_s %s begins inside landing_squad_grace_s %s" % [where, after, patrol.landing_squad_grace_s])
		before = after
	if patrol.vigil_sweep_points < 0:
		errors.append("%s: vigil_sweep_points must not be negative" % where)
	if patrol.vigil_sweep_level < 0 or patrol.vigil_sweep_level > levels:
		errors.append("%s: vigil_sweep_level %d must be 0 or one of the %d levels" % [where, patrol.vigil_sweep_level, levels])
	if patrol.vigil_lines_es.size() != levels or patrol.vigil_lines_en.size() != levels:
		errors.append("%s: vigil_lines_es and vigil_lines_en need one line per vigil_after_s level (%d)" % [where, levels])
	for effect: Array in [
		["vigil_away_cut_s", patrol.vigil_away_cut_s], ["vigil_range_add_tiles", patrol.vigil_range_add_tiles],
		["vigil_search_add_s", patrol.vigil_search_add_s], ["vigil_spot_fill_mult", patrol.vigil_spot_fill_mult],
	]:
		if (effect[1] as Array).size() > levels:
			errors.append("%s: %s has more entries than vigil_after_s levels" % [where, effect[0]])
	return errors


## Checks the references `obj` declares (a ContentData entry or an embedded DataPart), then
## recurses into every DataPart it holds, alone or in an array. `path` prefixes field names in
## messages ("parts[1].children[0]."), so nested problems say exactly where they are.
static func _check_references(catalog: ContentCatalog, where: String, obj: Resource, path: String = "", depth: int = 0) -> PackedStringArray:
	var errors: PackedStringArray = []
	if depth > MAX_PART_DEPTH:
		errors.append("%s: %sparts are nested deeper than %d levels" % [where, path, MAX_PART_DEPTH])
		return errors
	var refs: Dictionary[StringName, StringName] = obj.call(&"get_reference_fields")
	for field: StringName in refs:
		var target: StringName = refs[field]
		var label := path + String(field)
		if not field in obj:
			errors.append("%s: reference field %s does not exist" % [where, label])
			continue
		if not catalog.has_type(target):
			errors.append("%s: %s points at unknown content type %s" % [where, label, target])
			continue
		var ids: Array[StringName] = []
		var unsupported := _collect_ids(obj.get(field), ids)
		if not unsupported.is_empty():
			errors.append("%s: %s holds unsupported type %s (use an id, an array of ids or a dictionary keyed by id)" % [where, label, unsupported])
			continue
		for ref_id: StringName in ids:
			if not catalog.has_entry(target, ref_id):
				errors.append("%s: %s references missing %s/%s" % [where, label, target, ref_id])
	if obj is EffectData:
		errors.append_array(_check_harm_cause(catalog, where, path, obj as EffectData))
	for prop: Dictionary in obj.get_property_list():
		if not int(prop["usage"]) & PROPERTY_USAGE_STORAGE:
			continue
		var prop_name: String = prop["name"]
		var value: Variant = obj.get(prop_name)
		if value is DataPart:
			errors.append_array(_check_references(catalog, where, value, "%s%s." % [path, prop_name], depth + 1))
		elif value is Array:
			var items: Array = value
			for i: int in items.size():
				if items[i] is DataPart:
					errors.append_array(_check_references(catalog, where, items[i], "%s%s[%d]." % [path, prop_name, i], depth + 1))
	return errors


# de-que-fue (survival-meters "Cause ids"): an effect that takes health names what a death from it
# was, so no shipped loss of health reads "causa desconocida"; a cause on any effect is a DeathCause
# id or a creature.
static func _check_harm_cause(catalog: ContentCatalog, where: String, path: String, effect: EffectData) -> PackedStringArray:
	var errors: PackedStringArray = []
	var takes_health: bool = effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HEALTH and effect.amount < 0.0
	if takes_health and effect.cause.is_empty():
		errors.append("%s: %scause is empty, but the effect takes health (name what a death from it was)" % [where, path])
	elif not effect.cause.is_empty() and DeathCause.checked(effect.cause, catalog, &"").is_empty():
		errors.append("%s: %scause %s is not a cause id (a DeathCause id or a creature)" % [where, path, effect.cause])
	return errors


## Appends the ids held by a reference field to `ids`: a single id, an array of ids, or
## dictionary keys. Returns the name of the first unsupported value type, or "" if none.
static func _collect_ids(value: Variant, ids: Array[StringName]) -> String:
	match typeof(value):
		TYPE_STRING_NAME, TYPE_STRING:
			if not String(value).is_empty():
				ids.append(StringName(value))
		TYPE_ARRAY, TYPE_PACKED_STRING_ARRAY:
			for item: Variant in value:
				if typeof(item) != TYPE_STRING_NAME and typeof(item) != TYPE_STRING:
					return type_string(typeof(item))
				ids.append(StringName(item))
		TYPE_DICTIONARY:
			for key: Variant in value:
				if typeof(key) != TYPE_STRING_NAME and typeof(key) != TYPE_STRING:
					return type_string(typeof(key))
				ids.append(StringName(key))
		TYPE_NIL:
			pass
		_:
			return type_string(typeof(value))
	return ""


static func _script_name(script: Script) -> String:
	if script == null:
		return "<no type>"
	var global_name := script.get_global_name()
	return String(global_name) if not String(global_name).is_empty() else script.resource_path


static func _resource_type_name(res: Resource) -> String:
	var script := res.get_script() as Script
	return _script_name(script) if script != null else res.get_class()
