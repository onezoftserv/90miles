class_name HudText
extends Resource
## Every player-facing word the run HUD adds (inventory-hud "HUD text is data"), in one file,
## game/resources/hud_text.tres: use verbs, prompt verbs and labels, tag names, tool phrases,
## refusal lines, the crafting list's lines, the weight label and the gamepad and mouse button
## names. Each entry is Spanish first with English beside it: [es, en]. An empty English text
## shows the Spanish one. Item, recipe and creature names come from their content files, never
## from here. A writer rewords any line here with no script change.

const PATH: String = "res://resources/hud_text.tres"
## que-le-falta: the lines that name a use which leaves the island are this and the route's id.
const GO_PREFIX: String = "go_"
## Every refusal line the HUD can show: an empty slot, an item with no use, a player who is down,
## a player on a crossing, a missing tool ("%s" is its phrase), the generic "not now", missing
## materials and a build site already under way.
## damage-feedback adds a use that would do nothing (inventory-hud "Uses that would do nothing"):
## several statuses to cure and none present, and a teammate who does not need it ("%s" is the
## name). One meter or one status has its own line (wasted_meters, wasted_statuses).
## el-canal-68 adds a use that works only so far out (the VHF) on an island nearer Cuba: no signal.
## primero-el-remiendo adds a press on a build with nothing it needs in the bag.
const REFUSALS: Array[StringName] = [&"empty", &"no_use", &"down", &"down_drink", &"at_sea", &"condition", &"not_now", &"missing_materials", &"in_progress", &"wasted_cures", &"wasted_other", &"need_fire", &"need_sun", &"no_signal", &"need_power", &"nothing_for_it", &"ground_tide", &"ground_wrong", &"ground_near", &"ground_water", &"ground_none", &"hand_line", &"hand_shallows", &"hand_trap"]
## The fixed lines: a required tool ("%s" is its phrase), the speed-up tool (the same), the
## head of a build site's missing inputs, the weight readout's label, a missing input with its
## count ("%s x%d"), a build's progress ("%d %%"), what the list says is carried of an input
## ("%d/%d %s": carried, needed, name), the weight readout ("%s %s/%s": label, carried, limit),
## the decimal separator its numbers use, and the spectator's line (ui-shell "The HUD while
## watching"): whom they watch ("%s" is the name), the same for a disconnected teammate, and the
## two switch keys ("%s" previous, "%s" next).
## damage-feedback adds a cure's float ("Sin %s": the status word) and the effect line's parts
## (inventory-hud "Effect line"): statuses cured ("Cura %s"), the word joining them, a revive,
## a change over time ("%s en %d s": the change, the seconds), a delay ("%s a los %d s"), what is
## useful of a gain ("%s (cabían %d)", or "%s (no cabe)" when none of it is), an item given or spent ("%s" its name), a route started
## ("%s" its name), a noise and smoke (guardacostas-stealth's NOISE and SMOKE).
## island-pressure adds a staged build's stage line ("Etapa %d/%d: %s": the stage, the count, its
## name), a build that costs energy worked with none, and the launch warnings: the day's two lines and
## the night's.
## la-travesia adds the journey row's miles ("Milla %d de %d": miles from Cuba, the journey's total).
## libreta-page adds the run menu's libreta page: its two headings, a stop's miles ("Milla %d"), the
## word for land and for a party at sea.
## a-bordo adds the launch prompt's warning of who stays ashore: one companion named, two, or a count.
## primera-vez adds the first runs' "how to play" page: its header and its line, which takes the
## bound keys for walking, running, crouching, interacting, using the held item and (la-primera-pagina)
## hitting.
## la-primera-pagina adds the verb of the key that hits, the seconds a long hold takes ("%d s", in the
## prompt) and a craft does ("Toma %d s", in the list), and the word of visions that Ánimo did not bring.
## primero-el-remiendo adds what the player already has of a missing input ("%s (traes %d)") and what a press put
## in a build ("Pusiste: %s"), with how many more kinds when they do not all fit ("y %d más").
## quien-fue adds the lines that name the one friend a line used to count or leave unsaid ("%s" is the name).
## la-gente-distingue adds what a friend did ashore, their name in it: an errand paid (the second "%s" is whose), a
## domino padlock opened or broken, a camp robbed (BalserosData.robbed_by_line). que-cuadre adds a friend whom the
## smugglers robbed. al-caido-lo-suyo adds the friend who comes back no more, the one who is back to a reader on the
## ground, and the one who lies across the sea and will need a drink.
const LINES: Array[StringName] = [&"craft_dropped", &"raft_loosened", &"storm_took_raft", &"storm_shook_raft", &"storm_took_gear", &"needs_tool", &"faster", &"missing", &"weight", &"count", &"percent", &"carried", &"weight_readout", &"decimal_point", &"close_note", &"watching", &"watching_dropped", &"host_silent", &"host_back", &"friend_silent", &"friend_back", &"watch_keys", &"cured", &"effect_cure", &"effect_and", &"effect_more", &"effect_revive", &"effect_over", &"effect_delay", &"effect_useful", &"effect_full", &"raft_does_whole", &"effect_give", &"effect_take", &"effect_route", &"effect_noise", &"effect_smoke", &"effect_drain", &"stage", &"no_strength", &"sail_breeze", &"sail_calm", &"launch_day", &"launch_day_hint", &"launch_night", &"launch_tired", &"journey_mile", &"libreta_title", &"libreta_route", &"route_mile", &"route_land", &"route_at_sea", &"controls_header", &"controls_page", &"companion_stays", &"companions_stay", &"companions_stay_count", &"raft_in_tow", &"raft_stays", &"hit", &"hold_seconds", &"seeing_things", &"takes_seconds", &"missing_have", &"put_in", &"put_in_more", &"raft_board", &"stage_price", &"hold_wet", &"raft_mend", &"mate_stripped", &"errand_paid_by", &"domino_opened_by", &"domino_forced_by", &"camp_robbed_by", &"motor_robbed_by", &"friend_wait_over", &"gone_without_you", &"gone_without_you_more", &"rest_at_sea_one", &"rest_party_one", &"rumbo_held_one", &"rumbo_held_needle_one", &"stay_taken_back_other", &"friend_returns_no_more", &"returned_friend_down", &"returned_friend_watched", &"returned_friend_down_last", &"marea_viva_watched", &"inland_rag_segundo", &"friend_across_down"]
## The clock row's words (hud-clarity, ui-shell "Clock strip" and "Phase words"): the phase words
## ("Amanecer", "Mañana" 08-10, "Mediodía" 10-16, "Tarde" 16-18, "Atardecer", "Noche"), the day
## count ("Día %d") and the time left in in-game hours and minutes ("%dh", "%dm").
const CLOCK_WORDS: Array[StringName] = [&"dawn", &"morning", &"midday", &"afternoon", &"dusk", &"night", &"day", &"hours", &"minutes"]
## The objective row's lines (ui-shell "Objective row"), each at most 216 px once filled: a count
## ("Arma la balsa: %d/%d %s": have, need, the item's short name), take it all to the raft, work it
## ("Dale a la balsa: %d%%"), wait for the dark, the default launch line and at sea.
const OBJECTIVE_LINES: Array[StringName] = [&"gather", &"deliver", &"work", &"wait_dark", &"launch_default", &"at_sea", &"storm_tie", &"storm_roof", &"storm_pit", &"storm_hold", &"storm_wait", &"way_fix", &"way_back", &"way_leave", &"fallen_wait", &"fallen_drink", &"fallen_dry", &"fallen_sea", &"raise", &"raise_dry", &"raise_none", &"awaited_one", &"free", &"caught", &"caught_aboard", &"down_across", &"raise_sea", &"watched_down"]

## Verb per ItemUseData.UseAction ("Beber").
@export var use_verbs: Dictionary[ItemUseData.UseAction, PackedStringArray] = {}
## Verb per prompt id (`Interactable.prompt_id`): "Recoger".
@export var prompt_verbs: Dictionary[StringName, PackedStringArray] = {}
## Target per prompt id where no content name applies: "Mata de coco".
@export var prompt_labels: Dictionary[StringName, PackedStringArray] = {}
## Name per item tag a recipe takes: "Yesca".
@export var tag_names: Dictionary[DataEnums.ItemTag, PackedStringArray] = {}
## What a tool lets you do, per capability: "abrir el coco".
@export var tool_phrases: Dictionary[DataEnums.Capability, PackedStringArray] = {}
## Refusal lines by key (REFUSALS).
@export var refusals: Dictionary[StringName, PackedStringArray] = {}
## Fixed lines by key (LINES).
@export var lines: Dictionary[StringName, PackedStringArray] = {}
## Gamepad button names by JoyButton index: Xbox names, and whatever every gamepad calls the same.
@export var joy_buttons: Dictionary[int, PackedStringArray] = {}
## Gamepad axis names by JoyAxis index.
@export var joy_axes: Dictionary[int, PackedStringArray] = {}
## el-mando-a-la-mano: what PlayStation and Nintendo gamepads print instead, by the same indices. The
## PlayStation shapes are drawn by assets/fonts/pad_symbols.fnt, one glyph each.
@export var playstation_buttons: Dictionary[int, PackedStringArray] = {}
@export var playstation_axes: Dictionary[int, PackedStringArray] = {}
@export var nintendo_buttons: Dictionary[int, PackedStringArray] = {}
@export var nintendo_axes: Dictionary[int, PackedStringArray] = {}
## Mouse button names by MouseButton index.
@export var mouse_buttons: Dictionary[int, PackedStringArray] = {}
## The word for each meter in a float and the effect line, as its HUD bar names it: "Sed".
@export var meter_words: Dictionary[DataEnums.Meter, PackedStringArray] = {}
## The word for each status in a cure's float and the effect line: "sangrado".
@export var status_words: Dictionary[DataEnums.Status, PackedStringArray] = {}
## The refusal when a use would raise only full meters, by the first meter it raises: "No tienes sed."
@export var wasted_meters: Dictionary[DataEnums.Meter, PackedStringArray] = {}
## The refusal when a use would cure one status the player does not have: "No 'tás sangrando."
@export var wasted_statuses: Dictionary[DataEnums.Status, PackedStringArray] = {}
## The clock row's words by key (CLOCK_WORDS).
@export var clock_words: Dictionary[StringName, PackedStringArray] = {}
## The objective row's lines by key (OBJECTIVE_LINES).
@export var objective_lines: Dictionary[StringName, PackedStringArray] = {}
## al-caido-lo-suyo (ui-shell "What whoever died reads"): the goal lines, by the same keys and with the same slots, of
## whoever died and looks on: what the party is about, and never an order. A goal that is not here reads the same.
@export var watcher_lines: Dictionary[StringName, PackedStringArray] = {}
## el-canal-68 (content-data "Flag lines"): the line every player in the run reads once when the host
## sets a run flag during play, by flag id (Spanish, English): the fisherman's answer on the radio.
@export var flag_lines: Dictionary[StringName, PackedStringArray] = {}

static var _standard: HudText = null


## The project's HUD text file.
static func load_default() -> HudText:
	if _standard == null:
		_standard = load(PATH) as HudText
	return _standard


## The text of `pair` in `locale`: English when the locale is English and the text exists,
## else Spanish; "" when there is none. mijo-y-mija: as it is said to this install's own player.
static func pick(pair: PackedStringArray, locale: String) -> String:
	return Habla.of_pair(pair, locale)


## The content's name for item `id` in `locale`, which the HUD shows; "" for an id the content
## does not have (the content validator keeps recipes from naming one), never the raw id.
static func item_name(id: StringName, locale: String) -> String:
	var item := GameState.content.get_entry(&"items", id) as ItemData
	return item.get_display_name(locale) if item != null else ""


## The first item by Spanish name that carries `capability`, by its name in `locale`: "Fosforera" for
## lighting a fire. "" when no item does.
static func tool_name(capability: DataEnums.Capability, locale: String) -> String:
	var first: ItemData = tool_item(capability)
	return first.get_display_name(locale) if first != null else ""


static func tool_item(capability: DataEnums.Capability) -> ItemData:
	return _first_item(func(item: ItemData) -> bool: return item.capabilities.has(capability))


## con-su-dibujo: the picture of item `id`, or null.
static func item_picture(id: StringName) -> Texture2D:
	var item := GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null
	return item.sprite if item != null else null


## con-su-dibujo: a picture for something with `tag`: what `inventory` holds of it, else the first by name.
static func tag_picture(tag: DataEnums.ItemTag, inventory: Inventory = null) -> Texture2D:
	return _picture_of(func(item: ItemData) -> bool: return item.tags.has(tag), inventory)


## con-su-dibujo: a picture for a tool with `capability`: the one `inventory` holds, else `tool_name`'s.
static func tool_picture(capability: DataEnums.Capability, inventory: Inventory = null) -> Texture2D:
	return _picture_of(func(item: ItemData) -> bool: return item.capabilities.has(capability), inventory)


static func _picture_of(fits: Callable, inventory: Inventory) -> Texture2D:
	if inventory != null:
		for slot: InventorySlot in inventory.slots:
			var held := GameState.content.get_entry(&"items", slot.item_id) as ItemData if slot != null and not slot.is_empty() else null
			if held != null and fits.call(held):
				return held.sprite
	var first: ItemData = _first_item(fits)
	return first.sprite if first != null else null


static func _first_item(fits: Callable) -> ItemData:
	var first: ItemData = null
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null and fits.call(item) and (first == null or item.name_es.naturalnocasecmp_to(first.name_es) < 0):
			first = item
	return first


func use_verb(action: ItemUseData.UseAction, locale: String = Habla.locale) -> String:
	return pick(use_verbs.get(action, PackedStringArray()), locale)


## equipment: the verb of `action` on the stack `held`: "Quitarse" for the WEAR use of a worn item,
## que-le-falta: a use that leaves the island says so ("Irse a nado"), whatever it is done with; else the
## action's own verb.
func slot_use_verb(action: ItemUseData, held: InventorySlot, locale: String = Habla.locale) -> String:
	if Equipo.wears(action) and held != null and held.worn:
		return line(&"wear_off", locale)
	for effect: EffectData in action.effects:
		var off: StringName = StringName("%s%s" % [GO_PREFIX, effect.ref_id]) if effect != null and effect.kind == EffectData.Kind.START_ROUTE else &""
		if lines.has(off):
			return line(off, locale)
	return use_verb(action.action, locale)


func prompt_verb(prompt_id: StringName, locale: String = Habla.locale) -> String:
	return pick(prompt_verbs.get(prompt_id, PackedStringArray()), locale)


func prompt_label(prompt_id: StringName, locale: String = Habla.locale) -> String:
	return pick(prompt_labels.get(prompt_id, PackedStringArray()), locale)


func tag_name(tag: DataEnums.ItemTag, locale: String = Habla.locale) -> String:
	return pick(tag_names.get(tag, PackedStringArray()), locale)


func tool_phrase(capability: DataEnums.Capability, locale: String = Habla.locale) -> String:
	return pick(tool_phrases.get(capability, PackedStringArray()), locale)


func refusal(key: StringName, locale: String = Habla.locale) -> String:
	return pick(refusals.get(key, PackedStringArray()), locale)


func line(key: StringName, locale: String = Habla.locale) -> String:
	return pick(lines.get(key, PackedStringArray()), locale)


## `gain` ("Sed +15") when only `fits` of it would land: "(cabían 6)". cada-loco-con-su-tema: with room for none of it
## words say so, for "(cabían 0)" read as a fault, and it is what stands on the row of whoever starts with a kit.
func useful(gain: String, fits: int, locale: String = Habla.locale) -> String:
	return line(&"effect_useful", locale) % [gain, fits] if fits > 0 else line(&"effect_full", locale) % gain


## el-canal-68: the line run flag `id` carries in `locale`, or "" when it has none.
func flag_line(id: StringName, locale: String = Habla.locale) -> String:
	return pick(flag_lines.get(id, PackedStringArray()), locale)


## `whose` is an InputLabels.Pad: a button its maker calls the same as Xbox's has no line of its own.
func joy_button(index: int, locale: String = Habla.locale, whose: InputLabels.Pad = InputLabels.Pad.XBOX) -> String:
	var own: Dictionary[int, PackedStringArray] = _own_names(whose, playstation_buttons, nintendo_buttons)
	return pick(own.get(index, joy_buttons.get(index, PackedStringArray())), locale)


func joy_axis(axis: int, locale: String = Habla.locale, whose: InputLabels.Pad = InputLabels.Pad.XBOX) -> String:
	var own: Dictionary[int, PackedStringArray] = _own_names(whose, playstation_axes, nintendo_axes)
	return pick(own.get(axis, joy_axes.get(axis, PackedStringArray())), locale)


static func _own_names(whose: InputLabels.Pad, playstation: Dictionary[int, PackedStringArray], nintendo: Dictionary[int, PackedStringArray]) -> Dictionary[int, PackedStringArray]:
	match whose:
		InputLabels.Pad.PLAYSTATION:
			return playstation
		InputLabels.Pad.NINTENDO:
			return nintendo
	return {}


func mouse_button(index: int, locale: String = Habla.locale) -> String:
	return pick(mouse_buttons.get(index, PackedStringArray()), locale)


func meter_word(meter: DataEnums.Meter, locale: String = Habla.locale) -> String:
	return pick(meter_words.get(meter, PackedStringArray()), locale)


func status_word(status: DataEnums.Status, locale: String = Habla.locale) -> String:
	return pick(status_words.get(status, PackedStringArray()), locale)


func wasted_meter(meter: DataEnums.Meter, locale: String = Habla.locale) -> String:
	return pick(wasted_meters.get(meter, PackedStringArray()), locale)


func wasted_status(status: DataEnums.Status, locale: String = Habla.locale) -> String:
	return pick(wasted_statuses.get(status, PackedStringArray()), locale)


func clock_word(key: StringName, locale: String = Habla.locale) -> String:
	return pick(clock_words.get(key, PackedStringArray()), locale)


var _for_watcher: HudText = null


## al-caido-lo-suyo: this same text, but for the goal lines that whoever looks on reads as news (`watcher_lines`).
func for_watcher() -> HudText:
	if _for_watcher == null:
		_for_watcher = duplicate() as HudText
		_for_watcher.objective_lines = objective_lines.duplicate()
		_for_watcher.objective_lines.merge(watcher_lines, true)
	return _for_watcher


func objective_line(key: StringName, locale: String = Habla.locale) -> String:
	return pick(objective_lines.get(key, PackedStringArray()), locale)
