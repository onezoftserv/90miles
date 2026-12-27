class_name ItemCardText
extends RefCounted
## item-card: the rows of the selected item's card, built from the item's own data by the rules the
## game applies, so the card never says something the run does not do: the weight against the carry
## limit, the uses with what they do (EffectLine, the cooling of a fruit included) and what they
## ask for, the uses left, what the item lets you do (its capabilities, and its verbs as the tool in
## hand), what it feeds (the fire, recipes), how long it keeps when the item says so, and what it
## costs (what picking it up does, what its tags draw), and what it gives worn or carried
## (equipment). Cooking, which the simulation does not read yet, is left out on purpose.

enum Tone {
	TITLE,
	PLAIN,
	WARN,
	DIM,
}

const SEPARATOR: String = " · "
const LIST: String = ", "
const INDENT: String = "  "
const ELLIPSIS: String = "…"
const SURVIVAL: SurvivalTuning = preload("res://resources/survival_tuning.tres")
## equipment: a stat that only happens in one place needs no "en el agua" after it.
const IMPLIED_CONTEXT: Dictionary[ModifierData.Stat, ModifierData.Context] = {
	ModifierData.Stat.SWIM_SPEED: ModifierData.Context.IN_WATER,
	ModifierData.Stat.SWIM_THIRST_FACTOR: ModifierData.Context.IN_WATER,
	ModifierData.Stat.WALK_SPEED: ModifierData.Context.ON_LAND,
}

var lines: PackedStringArray = PackedStringArray()
var tones: PackedInt32Array = PackedInt32Array()


## The card of `item` held in `held` by `body`. `recipes` are the names of what the item goes into,
## `solo` leaves out the uses made on a teammate, and `table` is the tool verbs (null: the standard
## ones). Null `item` gives no rows.
static func build(item: ItemData, held: InventorySlot, body: PlayerBody, tuning: ItemCardTuning, words: HudText, locale: String = Habla.locale, recipes: PackedStringArray = PackedStringArray(), solo: bool = true, table: ToolVerbTable = null) -> ItemCardText:
	var card := ItemCardText.new()
	if item == null or tuning == null or words == null:
		return card
	var width: float = tuning.row_width()
	var count: int = held.count if held != null else 1
	# fruta-roja (crafting-inventory "An unknown plant hides what it is"): an unnamed plant's card is
	# its look, its weight, its verbs with what they do unknown, its notes on the unknown, and no more.
	var hidden: bool = PlantLooks.hides(item, body)
	# lo-que-dice-la-tarjeta: food that has turned is named so, and told as what it is now.
	var turned: Spoilage.State = Spoilage.state(item, held)
	var title: String = Spoilage.label(PlantLooks.shown_name(item, body, locale), turned, words, locale)
	card._add(words.line(&"count", locale) % [title, count] if count > 1 else title, Tone.TITLE, tuning.head_width())
	card._add(weight_row(item, count, body, tuning, words, locale), Tone.PLAIN, tuning.head_width())
	if hidden:
		return _unnamed(card, item, tuning, words, locale, solo, width)
	# jaba-amarra: what is tied up in a sealed bundle.
	if held != null and not held.bundle.is_empty() and body != null:
		card._wrap(Jaba.contents_line(body.inventory, held, locale).split(LIST), LIST, Tone.PLAIN, width)
	if item.durability > 1 and held != null:
		card._add(tuning.word(&"uses_left", locale) % [held.uses_left, item.durability], Tone.WARN if held.uses_left <= 1 else Tone.PLAIN, width)
	# sin-que-te-vea: what it does to a creature, and to one that has not seen its holder.
	card._wrap(weapon_parts(item, body, tuning, locale), SEPARATOR, Tone.PLAIN, width)
	# Each use in full. A use on a teammate is left out solo, unless it is the item's only way to be
	# used (la-ficha-entera: sábila goes on oneself too, and its card said nothing alone).
	var listed: int = 0
	for action: ItemUseData in item.uses:
		if action == null or listed >= tuning.max_uses or (solo and _is_only_for_others(item, action)):
			continue
		var parts: PackedStringArray = use_parts(Spoilage.action_for(action, turned), body, tuning, words, locale)
		if action.can_target_others and not solo:
			parts[0] = tuning.word(&"use_other", locale) % parts[0]
		card._wrap(parts, SEPARATOR, Tone.PLAIN, width)
		listed += 1
	var able: PackedStringArray = capability_phrases(item, words, locale)
	if not able.is_empty():
		card._wrap(_led(tuning.word(&"good_for", locale), able), LIST, Tone.PLAIN, width)
	# equipment: what it changes while worn (dim until it is), or while carried for an item with no
	# equip slot.
	var survival: SurvivalTuning = body.meters.tuning if body != null and body.meters != null else SURVIVAL
	var gear: PackedStringArray = gear_parts(item, tuning, locale, normal_values(survival))
	if not gear.is_empty():
		var unslotted: bool = item.equip_slot == ItemData.EquipSlot.NONE
		var worn: bool = held != null and held.worn
		card._wrap(_led(tuning.word(&"carried_gives" if unslotted else &"worn", locale), gear), LIST, Tone.PLAIN if unslotted or worn else Tone.DIM, width)
	var in_hand: PackedStringArray = tool_phrases(item, tuning, words, locale, table)
	if not in_hand.is_empty():
		card._wrap(_led(tuning.word(&"in_hand", locale), in_hand), LIST, Tone.PLAIN, width)
	var fuel: String = fuel_row(item, body, tuning, locale)
	if not fuel.is_empty():
		card._add(fuel, Tone.PLAIN, width)
	# la-candela-dice: what a fire and the sun make of it. Nothing, once it is podrido: roasted it is
	# still podrido, and the drying line takes none.
	if turned != Spoilage.State.PODRIDO:
		for made: String in turned_rows(item, tuning, locale):
			card._wrap(PackedStringArray([made]), SEPARATOR, Tone.PLAIN, width)
	# What it costs, before what it is merely good to know: the rows past max_rows are dropped.
	var spoil_s: float = spoil_seconds(item, tuning)
	var left_s: float = spoil_left(held, tuning)
	if turned == Spoilage.State.PODRIDO:
		card._add(tuning.word(&"rotten", locale), Tone.WARN, width)
	elif turned == Spoilage.State.PASADO:
		card._add(tuning.word(&"turning", locale) % span(left_s, tuning, locale), Tone.WARN, width)
	elif spoil_s > 0.0 and left_s > 0.0:
		# lo-que-cuesta: until it feeds half, not until it rots: that is what "fresco" is for.
		var fresh_s: float = maxf(left_s - Spoilage.tuning().pasado_below * spoil_s, 1.0)
		card._add(tuning.word(&"spoils_left", locale) % span(fresh_s, tuning, locale), Tone.WARN, width)
	elif spoil_s > 0.0:
		card._add(tuning.word(&"spoils", locale) % span(spoil_s, tuning, locale), Tone.WARN, width)
	var touch: PackedStringArray = pickup_parts(item, body, words, locale)
	if not touch.is_empty():
		card._wrap(_led(tuning.word(&"on_pickup", locale), touch), SEPARATOR, Tone.WARN, width)
	# fruta-roja: a named plant's card is a whole card (standing by Alfredo names it for the party).
	for tag: DataEnums.ItemTag in item.tags:
		if tag == DataEnums.ItemTag.UNKNOWN:
			continue
		var note: String = tuning.tag_note(tag, locale)
		if not note.is_empty():
			card._add(note, Tone.WARN, width)
	if not recipes.is_empty():
		var names: PackedStringArray = recipes.slice(0, tuning.max_recipes)
		if recipes.size() > names.size():
			names[names.size() - 1] += ELLIPSIS
		card._wrap(_led(tuning.word(&"makes", locale), names), LIST, Tone.PLAIN, width)
	if item.stack_size > 1:
		card._add(tuning.word(&"stack", locale) % item.stack_size, Tone.DIM, width)
	var about: String = Habla.both(item.description_es, item.description_en, locale)
	# lo-nunca-leido: the map's card gives the hint that its note gave (SecretHunt.map_text).
	if about.contains(SecretHunt.SLOT):
		var secret := SecretTuning.standard()
		about = SecretHunt.map_text(secret, secret.compass_spot_kind, locale)
	# cada-cosa-sirve: a keepsake has no notes; what it does for its holder is said instead.
	var keepsake := item as KeepsakeData
	if about.is_empty() and keepsake != null:
		about = keepsake.effect_text(locale, body != null and body.meters != null and body.meters.free_revive_spent)
	if not about.is_empty() and tuning.description_rows > 0:
		# la-ficha-entera: the words take the rows the numbers leave, so what they teach is read whole.
		var room: int = clampi(tuning.max_rows - card.size(), 0, tuning.description_rows)
		var rows: PackedStringArray = wrap_words(about.replace("\n", " "), width)
		if room == 0:
			rows.clear()
		elif rows.size() > room:
			rows = rows.slice(0, room)
			rows[rows.size() - 1] = cut(rows[rows.size() - 1] + ELLIPSIS, width)
		for row: String in rows:
			card._add(row, Tone.DIM, width)
	card._trim(tuning.max_rows)
	return card


## la-candela-dice: what `item` becomes on a fire's sticks, with the time it takes, and on the drying
## line; none for an item neither changes.
static func turned_rows(item: ItemData, tuning: ItemCardTuning, locale: String) -> PackedStringArray:
	var rows := PackedStringArray()
	if not item.cooks_into.is_empty():
		rows.append(tuning.word(&"cooks", locale) % [span(item.cook_time_s, tuning, locale), HudText.item_name(item.cooks_into, locale)])
	if not item.dries_into.is_empty():
		rows.append(tuning.word(&"dries", locale) % HudText.item_name(item.dries_into, locale))
	return rows


# fruta-roja: the rest of an unnamed plant's card: each use's verb with "¿?" for what it does (a use
# on a teammate left out solo), its tag notes with the unknown one, and its stack. Nothing that would
# tell it apart from the other plants of its group.
static func _unnamed(card: ItemCardText, item: ItemData, tuning: ItemCardTuning, words: HudText, locale: String, solo: bool, width: float) -> ItemCardText:
	var listed: int = 0
	for action: ItemUseData in item.uses:
		if action == null or listed >= tuning.max_uses or (solo and _is_only_for_others(item, action)):
			continue
		card._add(tuning.word(&"use", locale) % [words.use_verb(action.action, locale), tuning.word(&"unknown_does", locale)], Tone.PLAIN, width)
		listed += 1
	for tag: DataEnums.ItemTag in item.tags:
		var note: String = tuning.tag_note(tag, locale)
		if not note.is_empty():
			card._add(note, Tone.WARN, width)
	if item.stack_size > 1:
		card._add(tuning.word(&"stack", locale) % item.stack_size, Tone.DIM, width)
	card._trim(tuning.max_rows)
	return card


## "Peso 0,5 de 30", or for a stack "Peso 0,5 · x3 = 1,5 de 30": one unit, the stack and the limit.
static func weight_row(item: ItemData, count: int, body: PlayerBody, tuning: ItemCardTuning, words: HudText, locale: String = Habla.locale) -> String:
	var point: String = words.line(&"decimal_point", locale)
	var limit: float = body.inventory.tuning.weight_limit if is_instance_valid(body) and body.inventory != null else (load("res://resources/crafting_tuning.tres") as CraftingTuning).weight_limit
	var unit: String = InventoryStrip.decimal(item.weight, point)
	if count > 1:
		return tuning.word(&"weight_stack", locale) % [unit, count, InventoryStrip.decimal(item.weight * count, point), InventoryStrip.decimal(limit, point)]
	return tuning.word(&"weight_one", locale) % [unit, InventoryStrip.decimal(limit, point)]


## One use as parts to wrap: "Beber: Sed +15", "Hambre +5", "Calor -20", "pide abrir el coco".
static func use_parts(action: ItemUseData, body: PlayerBody, tuning: ItemCardTuning, words: HudText, locale: String = Habla.locale) -> PackedStringArray:
	var parts: PackedStringArray = EffectLine.parts(action, body, null, words, locale, true)
	for condition: ConditionData in action.conditions:
		if condition != null and condition.kind == ConditionData.Kind.HAS_CAPABILITY and not condition.negate:
			var phrase: String = words.tool_phrase(condition.capability, locale)
			if not phrase.is_empty():
				parts.append(tuning.word(&"use_needs", locale) % phrase)
	var verb: String = words.slot_use_verb(action, null, locale)
	if parts.is_empty():
		return PackedStringArray([verb])
	parts[0] = tuning.word(&"use", locale) % [verb, parts[0]]
	return parts


## equipment: what the item's holder-scoped modifiers change, in words: "calor -30%", "nadar +30%",
## "calor +20% en tierra", and "la turbonada se lo lleva" for an item a weather knocks off. A SET is
## told against the stat's value in `normal` (Stat -> value) when it has one, so the wetsuit's swim
## thirst of 2 against 3 reads "sed al nadar -33%". A stat the tuning has no word for is left out.
static func gear_parts(item: ItemData, tuning: ItemCardTuning, locale: String = Habla.locale, normal: Dictionary = {}) -> PackedStringArray:
	var parts: PackedStringArray = []
	for modifier: ModifierData in item.modifiers:
		if modifier == null or modifier.scope != ModifierData.Scope.HOLDER:
			continue
		var noun: String = tuning.word(StringName("stat_" + String(ModifierData.Stat.keys()[modifier.stat]).to_lower()), locale)
		if noun.is_empty():
			continue
		var amount: String = ""
		match modifier.op:
			ModifierData.Op.MULTIPLY:
				amount = "%+d%%" % roundi((modifier.value - 1.0) * 100.0)
			ModifierData.Op.SET:
				var usual: float = float(normal.get(modifier.stat, 0.0))
				if usual > 0.0:
					amount = "%+d%%" % roundi((modifier.value / usual - 1.0) * 100.0)
				else:
					amount = "x%s" % InventoryStrip.decimal(modifier.value, tuning.word(&"decimal_point", locale))
			ModifierData.Op.ADD:
				amount = "%+d" % roundi(modifier.value)
		var where: String = ""
		if IMPLIED_CONTEXT.get(modifier.stat, -1) != modifier.context:
			match modifier.context:
				ModifierData.Context.IN_WATER:
					where = tuning.word(&"in_water", locale)
				ModifierData.Context.ON_LAND:
					where = tuning.word(&"on_land", locale)
				ModifierData.Context.ABOARD_VESSEL:
					where = tuning.word(&"aboard", locale)
		parts.append(("%s %s %s" % [noun, amount, where]).strip_edges())
	if not item.drops_in_weather_ids.is_empty():
		var blown: String = tuning.word(&"blows_off", locale)
		if not blown.is_empty():
			parts.append(blown)
	return parts


## equipment: the usual value of each stat an item can SET, for gear_parts.
static func normal_values(survival: SurvivalTuning) -> Dictionary:
	return {ModifierData.Stat.SWIM_THIRST_FACTOR: survival.thirst_swim_factor}


## What the item lets its holder do, by its capabilities ("abrir el coco", "abrir la lata").
static func capability_phrases(item: ItemData, words: HudText, locale: String = Habla.locale) -> PackedStringArray:
	var phrases: PackedStringArray = []
	for capability: DataEnums.Capability in item.capabilities:
		var phrase: String = words.tool_phrase(capability, locale)
		if not phrase.is_empty() and not phrases.has(phrase):
			phrases.append(phrase)
	return phrases


## What the item does as the tool in hand (tool-verbs), one phrase per kind of target it has a verb
## on: the tuning's phrase for the kind, else the verb's own prompt word.
static func tool_phrases(item: ItemData, tuning: ItemCardTuning, words: HudText, locale: String = Habla.locale, table: ToolVerbTable = null) -> PackedStringArray:
	var phrases: PackedStringArray = []
	if item.capabilities.is_empty():
		return phrases
	var rows: ToolVerbTable = table if table != null else ToolVerbTable.standard()
	if rows == null:
		return phrases
	for verb: ToolVerb in rows.verbs:
		if verb == null or not item.capabilities.has(verb.capability):
			continue
		var phrase: String = tuning.tool_kind_word(verb.target_kind, locale)
		if phrase.is_empty():
			phrase = words.prompt_verb(verb.prompt_id, locale).to_lower()
		if not phrase.is_empty() and not phrases.has(phrase):
			phrases.append(phrase)
	return phrases


## sin-que-te-vea: a weapon's hit as the run counts it for its holder: "Golpe: 20", "sin que te vea: 60",
## "llega a 2 pasos" past a hand's reach, "lo deja sangrando" for one that cuts. Empty for no weapon.
static func weapon_parts(item: ItemData, body: PlayerBody, tuning: ItemCardTuning, locale: String = Habla.locale) -> PackedStringArray:
	if item.weapon_damage <= 0.0:
		return PackedStringArray()
	var by: PeleaTuning = PeleaTuning.standard()
	var parts: PackedStringArray = [
		tuning.word(&"hit", locale) % roundi(Pelea.hit_of(body, item, false, by)),
		tuning.word(&"hit_unaware", locale) % roundi(Pelea.hit_of(body, item, true, by)),
	]
	if item.weapon_reach_tiles > by.fist_reach_tiles:
		parts.append(tuning.word(&"hit_reach", locale) % roundi(item.weapon_reach_tiles))
	for effect: EffectData in item.hit_effects:
		if effect != null and effect.kind == EffectData.Kind.APPLY_STATUS and effect.status == DataEnums.Status.BLEEDING:
			parts.append(tuning.word(&"hit_bleeds", locale))
			break
	return parts


## "Leña: +90 s de candela" for the item the fire is fed with, else "".
static func fuel_row(item: ItemData, body: PlayerBody, tuning: ItemCardTuning, locale: String = Habla.locale) -> String:
	if not is_instance_valid(body) or body.inventory == null or body.inventory.tuning == null:
		return ""
	var crafting: CraftingTuning = body.inventory.tuning
	if crafting.fire_feed_item_id == &"" or crafting.fire_feed_item_id != item.id or crafting.fire_feed_s <= 0.0:
		return ""
	return tuning.word(&"fuel", locale) % span(crafting.fire_feed_s, tuning, locale)


## The seconds `item` keeps before it spoils, 0 when it does not say (read by name: the field
## belongs to another change and an item may not have it).
static func spoil_seconds(item: ItemData, tuning: ItemCardTuning) -> float:
	return _first_above_zero(item, tuning.spoil_fields)


## The seconds the stack in `held` has left before it spoils, 0 when the slot does not say.
static func spoil_left(held: InventorySlot, tuning: ItemCardTuning) -> float:
	return _first_above_zero(held, tuning.spoil_left_fields)


static func _first_above_zero(from: Object, fields: Array[StringName]) -> float:
	if from == null:
		return 0.0
	for field: StringName in fields:
		if not field in from:
			continue
		var value: Variant = from.get(field)
		if (value is float or value is int) and float(value) > 0.0:
			return float(value)
	return 0.0


## What picking the item up does (guao's rash, the oysters' cuts), as EffectLine says it.
static func pickup_parts(item: ItemData, body: PlayerBody, words: HudText, locale: String = Habla.locale) -> PackedStringArray:
	if item.pickup_effects.is_empty():
		return PackedStringArray()
	var touch := ItemUseData.new()
	touch.effects = item.pickup_effects
	var parts: PackedStringArray = EffectLine.parts(touch, body, null, words, locale, true)
	# A status it gives ("Quemadura"), which the effect line of a use has no word for.
	for effect: EffectData in item.pickup_effects:
		if effect == null or effect.kind != EffectData.Kind.APPLY_STATUS:
			continue
		var status: String = words.status_word(effect.status, locale)
		# lo-que-cuesta: nor what the line says already, now with how bad it is ("quemadura (Salud -10 en 20 s)").
		if not status.is_empty() and not Array(parts).any(func(part: String) -> bool: return part == status or part.begins_with(status + " (")):
			parts.append(status)
	return parts


## "90 s" under two minutes, else whole minutes ("4 min").
static func span(seconds: float, tuning: ItemCardTuning, locale: String = Habla.locale) -> String:
	if seconds < 120.0:
		return tuning.word(&"seconds", locale) % roundi(seconds)
	return tuning.word(&"minutes", locale) % roundi(seconds / 60.0)


# Whether `item` has another use of the same kind that needs no teammate, so `action` is the one for them.
static func _is_only_for_others(item: ItemData, action: ItemUseData) -> bool:
	if not action.can_target_others:
		return false
	for other: ItemUseData in item.uses:
		if other != null and other.action == action.action and not other.can_target_others:
			return true
	return false


## `parts` joined by `joiner` into rows of at most `width` pixels; a part never splits unless it is
## longer than a row by itself (then it breaks at its words; a word too long for a row is cut with
## "…"). Rows after the first start indented.
static func wrap_parts(parts: PackedStringArray, joiner: String, width: float) -> PackedStringArray:
	var rows: PackedStringArray = []
	var row: String = ""
	for part: String in parts:
		if part.is_empty():
			continue
		var lead: String = "" if rows.is_empty() else INDENT
		if row.is_empty():
			row = lead + part
		elif Letra.width_px(row + joiner + part + ("" if part == parts[-1] else joiner.rstrip(" "))) <= width:
			row += joiner + part
		else:
			rows.append(row + joiner.rstrip(" "))
			row = INDENT + part
	if not row.is_empty():
		rows.append(row)
	var broken: PackedStringArray = []
	for line: String in rows:
		var at: String = INDENT if line.begins_with(INDENT) else ""
		while Letra.width_px(line) > width and line.strip_edges().contains(" "):
			var space: int = line.rfind(" ")
			while space > at.length() and Letra.width_px(line.left(space)) > width:
				space = line.rfind(" ", space - 1)
			if space <= at.length():
				break
			broken.append(line.left(space))
			at = INDENT
			line = INDENT + line.substr(space + 1)
		broken.append(cut(line, width))
	return broken


## `text` broken at spaces into rows of at most `width` pixels.
static func wrap_words(text: String, width: float) -> PackedStringArray:
	return Letra.wrap(text, width)


## `value` in at most `width` pixels, ending in "…" when cut.
static func cut(value: String, width: float) -> String:
	return Letra.cut(value, width)


func size() -> int:
	return lines.size()


func tone(index: int) -> Tone:
	return tones[index] as Tone


## Every row on one line each (tests and the tooltip read it).
func text() -> String:
	return "\n".join(lines)


static func _led(lead: String, parts: PackedStringArray) -> PackedStringArray:
	var led: PackedStringArray = parts.duplicate()
	led[0] = lead % led[0]
	return led


func _add(line: String, row_tone: Tone, width: float) -> void:
	if line.is_empty():
		return
	_wrap(PackedStringArray([line]), "", row_tone, width)


func _wrap(parts: PackedStringArray, joiner: String, row_tone: Tone, width: float) -> void:
	for row: String in wrap_parts(parts, joiner, width):
		lines.append(row)
		tones.append(row_tone)


func _trim(max_rows: int) -> void:
	if lines.size() > max_rows:
		lines = lines.slice(0, max_rows)
		tones = tones.slice(0, max_rows)
