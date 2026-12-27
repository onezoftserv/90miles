class_name RouteRefusal
extends RefCounted
## rutas-claras (escape-routes "A refused route says why"): why the host did not start a route for a
## player, or did not take a tended carrier's care, as a key of `HudText.refusals` and its argument.
## The host works the reason out (`of_condition`, the passed and seen keys) and sends the key, an id
## and a number to the sender, whose HUD writes the line in its own language (`line`). Pure: nothing
## here sends, draws or changes the run.

## A key with no line to show: the refusal is told some other way (the raft's lashings are on its
## launch prompt) or there is nothing a player could do about it.
const NONE: StringName = &""
const CLEAR: StringName = &"route_clear"
const WEATHER: StringName = &"route_weather"
const HOUR: StringName = &"route_hour"
const ITEM: StringName = &"route_item"
const FIRE: StringName = &"route_fire"
const METER: StringName = &"route_meter"
const STATUS: StringName = &"route_status"
const BUILD: StringName = &"route_build"
const PASSED: StringName = &"route_passed"
## la-esperanza: PASSED with an NPC id: the island's carrier went past by name ("Ramón siguió de largo").
const PASSED_BY: StringName = &"route_passed_by"
const ASKED: StringName = &"route_asked"
const SEEN: StringName = &"route_seen"
## primera-hora: the first press of a launch a patrol boat would see, by day (it watches the whole
## sea) or in its searchlight; a second press is the launch it sees (SEEN).
const SEEN_DAY: StringName = &"route_seen_day"
const SEEN_LIGHT: StringName = &"route_seen_light"
## las-cartas: a tool the route asks for by what it does (HAS_CAPABILITY): "Te falta con qué llevar el
## timón." The id is the capability's number.
const TOOL: StringName = &"route_tool"
## las-prendas: the scorching calm's midday glare blinds the binoculars (BINOCULARS_SEE).
const GLARE: StringName = &"route_glare"
## An item that starts a route this island does not offer (the binoculars where no cay is in sight).
const NOT_HERE: StringName = &"route_not_here"
## el-ciclon: the storm key's hurricane is warned or blowing: no route starts until it passes.
const SEA_CLOSED: StringName = &"route_sea_closed"
## uno-se-apura: the first press of a launch that would leave a friend ashore (the id is who, as said; the
## number, how many), and what those friends read meanwhile (the id is who is about to go).
const LEAVES: StringName = &"route_leaves"
const LEAVES_MORE: StringName = &"route_leaves_more"
const GOING: StringName = &"route_going"
const NOT_NOW: StringName = &"not_now"
## DAY_PHASE_IS: one key per phase (DataEnums.DayPhase order), so each reads naturally.
const PHASES: Array[StringName] = [&"route_dawn", &"route_day", &"route_dusk", &"route_night"]


## Why `condition` refuses, as {key, ref, amount}: the key of the line, the id it names (an item, a
## weather, a recipe) and the number it names (a meter's line). A condition the HUD cannot word reads
## NOT_NOW; null reads NONE.
static func of_condition(condition: ConditionData) -> Dictionary:
	if condition == null:
		return reason(NONE)
	var K := ConditionData.Kind
	match condition.kind:
		K.WEATHER_IS_CLEAR:
			return reason(CLEAR) if not condition.negate else reason(NOT_NOW)
		K.WEATHER_IS:
			return reason(WEATHER, condition.ref_id) if not condition.negate else reason(NOT_NOW)
		K.DAY_PHASE_IS:
			return reason(PHASES[clampi(condition.phase, 0, PHASES.size() - 1)]) if not condition.negate else reason(HOUR)
		K.TIME_IN_PHASE:
			return reason(HOUR)
		K.ANY_OF:
			if RouteSighting.is_window(condition):
				return reason(HOUR)
			# la-candela-del-farallon: an either-or rule reads its first part's reason (the fishing boat's
			# signal: a fire beside you, or a beacon on the cliffs, reads "Sin candela al lado no te ven.").
			if condition.negate or condition.children.is_empty():
				return reason(NOT_NOW)
			return of_condition(condition.children[0] as ConditionData)
		K.ALL_OF:
			# que-te-vean: a whole set reads its first part that is not its clock (the boat's night set
			# reads the fire, its day set the sky).
			if condition.negate:
				return reason(NOT_NOW)
			for child: DataPart in condition.children:
				if not _is_clock(child as ConditionData):
					return of_condition(child as ConditionData)
			return reason(HOUR)
		K.HAS_ITEM:
			return reason(ITEM, condition.ref_id) if not condition.negate else reason(NOT_NOW)
		K.HAS_CAPABILITY:
			return reason(TOOL, StringName(str(int(condition.capability)))) if not condition.negate else reason(NOT_NOW)
		K.LIT_FIRE_NEARBY:
			return reason(FIRE) if not condition.negate else reason(NOT_NOW)
		K.METER_AT_LEAST:
			return reason(METER, StringName(str(int(condition.meter))), ceili(condition.amount)) if not condition.negate else reason(NOT_NOW)
		K.STATUS_ACTIVE:
			return reason(STATUS, StringName(str(int(condition.status)))) if condition.negate else reason(NOT_NOW)
		K.BINOCULARS_SEE:
			return reason(GLARE) if not condition.negate else reason(NOT_NOW)
		K.STRUCTURE_BUILT, K.STRUCTURE_FITTED:
			return reason(BUILD, condition.ref_id) if not condition.negate else reason(NOT_NOW)
	return reason(NOT_NOW)


## One reason: `key`, the id it names and the number it names.
static func reason(key: StringName, ref: StringName = &"", amount: int = 0) -> Dictionary:
	return {"key": key, "ref": ref, "amount": amount}


## Why the first failing of `conditions` refuses `player`, or NONE when they all hold.
## lo-que-dice-la-mar: `party` is who would leave with them, so what one of them carries is not named.
static func of_conditions(conditions: Array[ConditionData], player: PlayerBody, party: Array[PlayerBody] = []) -> Dictionary:
	if player == null:
		return reason(NONE)
	return of_condition(_wanted(ConditionCheck.first_failing(conditions, player, party), player, party))


# que-te-vean: the part of a failing rule that `player` could meet now. An either-or of whole sets
# reads the set whose clock holds (the fishing boat: a fire at night, a mirror at noon), and a set
# reads its own first failing part. Anything else reads as itself.
static func _wanted(condition: ConditionData, player: PlayerBody, party: Array[PlayerBody]) -> ConditionData:
	if condition == null or condition.negate:
		return condition
	if condition.kind == ConditionData.Kind.ANY_OF:
		for child: DataPart in condition.children:
			var part := child as ConditionData
			if part != null and part.kind == ConditionData.Kind.ALL_OF and _in_its_hour(part, player):
				return _wanted(part, player, party)
		return condition
	if condition.kind == ConditionData.Kind.ALL_OF:
		for child: DataPart in condition.children:
			var part := child as ConditionData
			if part != null and not ConditionCheck.holds(part, player, party):
				return _wanted(part, player, party)
	return condition


static func _in_its_hour(whole: ConditionData, player: PlayerBody) -> bool:
	for child: DataPart in whole.children:
		var part := child as ConditionData
		if _is_clock(part) and not ConditionCheck.holds(part, player):
			return false
	return true


static func _is_clock(condition: ConditionData) -> bool:
	return condition != null and (condition.kind == ConditionData.Kind.TIME_IN_PHASE or condition.kind == ConditionData.Kind.DAY_PHASE_IS)


## The line `key` reads in `locale` with its id and number filled in, or "" for NONE or a key with no
## line (an unknown key from a newer host reads "Ahora no se puede."). la-esperanza: PASSED naming
## an NPC reads PASSED_BY with his name.
static func line(key: StringName, ref: StringName, amount: int, words: HudText, locale: String = Habla.locale) -> String:
	if key == NONE or words == null:
		return ""
	if key == PASSED and not ref.is_empty():
		var npc := GameState.content.get_entry(&"npcs", ref) as NpcData
		var by: String = words.refusal(PASSED_BY, locale)
		if npc != null and not by.is_empty():
			return by % npc.get_display_name(locale)
	var form: String = words.refusal(key, locale)
	if form.is_empty():
		return words.refusal(NOT_NOW, locale)
	match key:
		LEAVES, GOING:
			return form % ref
		LEAVES_MORE:
			return form % amount
		ITEM:
			return form % _lower(HudText.item_name(ref, locale))
		WEATHER:
			var weather := GameState.content.get_entry(&"weather", ref) as WeatherData
			return form % _lower(weather.get_display_name(locale) if weather != null else String(ref))
		METER:
			return form % [_lower(words.meter_word(int(String(ref)) as DataEnums.Meter, locale)), amount]
		STATUS:
			return form % _lower(words.status_word(int(String(ref)) as DataEnums.Status, locale))
		TOOL:
			var phrase: String = words.tool_phrase(int(String(ref)) as DataEnums.Capability, locale)
			return form % phrase if not phrase.is_empty() else words.refusal(NOT_NOW, locale)
		BUILD:
			var recipe := GameState.content.get_entry(&"recipes", ref) as RecipeData
			return form % _lower(recipe.get_display_name(locale) if recipe != null else String(ref))
	return form


# Names in the middle of a line read lower-case ("Te falta: prismáticos.").
static func _lower(text: String) -> String:
	return text.to_lower()
