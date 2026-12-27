class_name RunSnapshot
extends RefCounted
## la-pausa-larga: everything a solo run carries from one island to the next, as plain values that go in a
## file and come back. The island itself is never here: it is built again from the run's seed.
## `KEPT` names, for each thing that lives as long as the run, what of it is kept; `LEFT` names the rest and
## test_la_pausa_larga fails on a variable in neither, so a new one is decided on, not forgotten.

const WALK: StringName = &"travel"
const RECORD: StringName = &"record"
const PLAYER: StringName = &"player"
const METERS: StringName = &"meters"
const OFICIO: StringName = &"oficio"
const PRACTICA: StringName = &"practica"
const SABOR: StringName = &"sabor"
const FECHORIAS: StringName = &"fechorias"
const LIBRETA: StringName = &"libreta"
const APUNTES: StringName = &"apuntes"
const PLANTS: StringName = &"plants"

const KEPT: Dictionary[StringName, Array] = {
	WALK: [&"islands_reached", &"headings", &"needle_declined"],
	RECORD: [&"flags", &"creature_counts", &"kills", &"launches", &"claims"],
	PLAYER: [&"falls", &"background_id", &"keepsake_ids", &"keepsakes_heard", &"known_by", &"landed_with", &"heard_before", &"boosts_applied", &"boost_downed_s"],
	# In this order: the dictionaries before the flags they explain, the ceilings before what they hold down.
	METERS: [&"_status_left_s", &"_status_drain_per_s", &"_status_drain_left_s", &"_drain_boosts", &"_poison_boosts", &"_vision_doses",
		&"_dose_left_s", &"_last_harm", &"_down_cause", &"luto_marks", &"morale_ceiling", &"health_max", &"promise",
		&"promise_health", &"free_revives", &"free_revive_spent", &"morale_drain_factor", &"thirst_boost_factor", &"thirst", &"hunger",
		&"heat", &"energy", &"rested", &"morale", &"health", &"wetness", &"vision_left_s", &"sunstroke", &"hallucinating",
		&"bleeding_left_s", &"burn_left_s", &"stung_left_s", &"poison_left_s", &"poison_span_s", &"health_owed", &"gains_taken",
		&"status_flags", &"downed_time_left_s", &"downed", &"last_stand", &"came_back"],
	OFICIO: [&"_learned", &"_lent"],
	PRACTICA: [&"_xp", &"_own"],
	SABOR: [&"value"],
	FECHORIAS: [&"counts"],
	LIBRETA: [&"slot", &"entries", &"read_before", &"landing", &"seen_to", &"landings_before", &"_used", &"_mourned"],
	APUNTES: [&"written", &"in_use", &"known", &"_watched_s"],
	PLANTS: [&"known"],
	&"Npcs": [&"_placements", &"_stood_on", &"_met_here", &"_granted", &"offers_heard"],
	&"Npcs/Chivato": [&"hurried", &"signals", &"_states"],
	&"Npcs/Lanchero": [&"_states", &"_gone"],
	&"Npcs/Trade": [&"_wariness", &"_sold"],
	&"Npcs/Candados": [&"_placements", &"_codes", &"_emptied"],
	&"Npcs/Carrier": [&"_met", &"_gone"],
	&"Npcs/FavourLays": [&"_laid"],
	&"Npcs/Comite": [&"hurried", &"signals", &"_dark_s", &"_alarms"],
	&"Npcs/Inspector": [&"seized_units", &"fined_units", &"hurried", &"signals", &"_bribed", &"_called"],
	&"Npcs/Consignas": [&"kept_rows", &"_placements", &"_progress"],
	&"Npcs/Lancheros": [&"robbed_units", &"paid_units", &"arrival_notice", &"_gone", &"_ashore", &"_told"],
	&"Npcs/Balseros": [&"_told"],
	&"Npcs/Companions": [],
	&"Npcs/SignTalk": [&"said", &"_told"],
	&"Npcs/Noticias": [&"spoken", &"aired", &"chatted", &"mourning", &"gone", &"known_before"],
	&"Npcs/CharlaDeMar": [&"said"],
	&"Npcs/Leccion": [&"_progress", &"_charts_given"],
	&"Npcs/Choices": [],
	&"FoundPages": [&"_laid_on"],
	&"Lectura": [&"read_by", &"_reads"],
	&"Botella": [&"owed", &"found_count", &"wreck_index", &"wreck_layout", &"wreck_cell", &"_noted_index", &"_read_letter"],
	&"Rumbos": [],
	&"Libreta": [],
	&"Apuntes": [],
	&"Album": [&"said"],
	&"Lugares": [],
	&"Recuerdos": [&"run_counts", &"_people", &"_banked", &"_heard", &"signs_read", &"smoke"],
}

## What is not kept: the nodes, the tables and the panels a run makes again, what each island starts anew,
## what is kept another way (`_talks_out`, `_members_out`), and seconds counted from the launch of the game.
const LEFT: Dictionary[StringName, Array] = {
	WALK: [&"island", &"session", &"history", &"landed", &"devuelto", &"stayed", &"_results", &"landed_results", &"came_in_pieces",
		&"_waiting_peers", &"_travel_queued", &"is_dimming", &"_due_ms", &"_off_chain", &"chain_overrides", &"_asked", &"leaves_threads", &"_pending", &"_received", &"_cargo",
		&"_salvage", &"brought_pickups", &"_capture_landing", &"_heading_locked",
		&"_locked_detour"],
	RECORD: [],
	METERS: [&"tuning", &"animo", &"soak", &"solo", &"downed_bonus_s", &"world_drain_factor", &"at_sea",
		&"at_sea_source", &"animo_tier", &"death_cause", &"dead", &"_timed", &"_delayed_effects",
		&"_delayed_left_s", &"_still_s"],
	OFICIO: [&"body", &"sabor", &"practica", &"told_voice_id", &"_tells_joiners", &"_water_near", &"_water_look_s"],
	PRACTICA: [&"body", &"tuning", &"_tells_joiners", &"_rose_from"],
	SABOR: [&"body", &"tuning", &"song_id", &"song_left_s", &"auto", &"_idle_s", &"_sent_value", &"_sent_song",
		&"_since_sent_s", &"_bus"],
	FECHORIAS: [&"body", &"_tells_joiners"],
	LIBRETA: [&"lines", &"run_seed"],
	APUNTES: [&"table", &"version"],
	PLANTS: [&"session", &"tuning", &"seed_override", &"looks", &"_drawn", &"_drawn_seed", &"_check_left_s"],
	&"Npcs": [&"travel", &"session", &"talks", &"panel", &"last_heard", &"last_call", &"gritos", &"_note_for", &"_note_state", &"roles", &"trade",
		&"informers", &"boatmen", &"locks", &"comite", &"inspectors", &"smugglers", &"consignas", &"balseros",
		&"companions", &"skippers", &"favour_lays", &"choices", &"leccion", &"sign_talk", &"news", &"sea_talk", &"_cells", &"_drawn", &"_pages",
		&"_talking_to", &"_errand_text", &"last_notice", &"_hud"],
	&"Npcs/Chivato": [&"watches"],
	&"Npcs/Lanchero": [&"jobs", &"last_notice", &"_hud"],
	&"Npcs/Trade": [&"panel", &"last_answer", &"_asked_at", &"_now_s"],
	&"Npcs/Candados": [&"table", &"panel", &"last_score", &"last_notice", &"noises", &"_tried_at", &"_now_s", &"_noise_in_s",
		&"_last_guess", &"_hud"],
	&"Npcs/Carrier": [&"_routes"],
	&"Npcs/FavourLays": [&"_standing", &"_island_id"],
	&"Npcs/Comite": [&"watches"],
	&"Npcs/Inspector": [&"_books"],
	&"Npcs/Consignas": [&"table", &"_read_at", &"_now_s", &"_waiting", &"_hud"],
	&"Npcs/Lancheros": [&"landed_for_s", &"last_notice", &"_books", &"_offered", &"_hud", &"_stood_ms"],
	&"Npcs/Balseros": [&"last_notice", &"last_argued", &"_camps", &"_grid", &"_hud"],
	&"Npcs/Companions": [&"members", &"last_call", &"_loads", &"_was_night", &"_badge_tuning", &"_hud_text"],
	&"Npcs/SignTalk": [&"_readers", &"_lines", &"_npc_id", &"_reader_peer", &"_wait_s", &"_hud"],
	&"Npcs/Noticias": [&"in_talks", &"_wait_s", &"_answer", &"_answer_s"],
	&"Npcs/CharlaDeMar": [&"_trips", &"_wait_s"],
	&"Npcs/Leccion": [&"tuning", &"panel", &"offered", &"_talker", &"_was_met", &"_favour_talk"],
	&"Npcs/Choices": [&"panel", &"_offered"],
	&"FoundPages": [&"travel", &"session", &"table"],
	&"Lectura": [&"travel", &"session", &"sign_note", &"sent_count", &"_queue", &"_paper"],
	&"Botella": [&"travel", &"session", &"tuning", &"sign_note", &"sent_count", &"_marker", &"_paper"],
	&"Rumbos": [&"travel", &"session", &"_check_left_s", &"_choices_seen", &"_post_on", &"_post_cell"],
	&"Libreta": [&"travel", &"session", &"lines", &"perfil", &"libreta", &"card", &"unread", &"kept_read", &"_closed", &"_reading",
		&"_guest", &"_begun", &"_taken_up", &"_opening"],
	&"Apuntes": [&"libreta_keeper", &"session", &"table", &"apuntes", &"watching", &"aware_marks", &"landing_marks", &"calm_left_s", &"_health", &"_under", &"_drew"],
	&"Album": [&"session", &"perfil", &"_look_left_s", &"_quiet_left_s", &"_line_left_s", &"_line_up_s", &"_line_shown",
		&"_line_warns", &"_bubble", &"_again", &"_fade"],
	&"Lugares": [&"libreta_keeper", &"_look_left_s"],
	&"Recuerdos": [&"session", &"perfil", &"_opening", &"_closed", &"_body"],
}

## The parts that are one player's own; every other is the run's, or the host's own book.
const OWN: Array[StringName] = [PLAYER, METERS, OFICIO, PRACTICA, SABOR, FECHORIAS]
const TALK: Array[StringName] = [&"_done", &"_met", &"_visits", &"_turns", &"_heard", &"_asked", &"_told", &"_owed"]
const JOB: Array[StringName] = [&"given", &"fixed", &"stayed_s", &"hurried", &"gone", &"kept_until_s"]
const WATCH: Array[StringName] = [&"state", &"due_s", &"day", &"tells", &"signal_s", &"known", &"rained", &"wet_s"]
const BOOK: Array[StringName] = [&"day", &"bribed", &"called", &"signal_s"]
const MEMBER: Array[StringName] = [&"flask", &"where", &"fate", &"stays", &"route_id", &"riders", &"stone_wait_s",
	&"rope_wait_s", &"night_ashore", &"calls", &"calmed", &"flee_to", &"stay_asked", &"chatted", &"last_called", &"hunger_said",
	&"hunger_waits"]
const TIMED: Array[StringName] = [&"meter", &"rate_per_s", &"time_left_s", &"cause"]
const RESULT: Array[StringName] = [&"route_id", &"integrity", &"broken", &"drift_offset_tiles", &"riders", &"maximum",
	&"fittings", &"launched", &"stove", &"caught", &"helped", &"tubes_left", &"floats_worn"]
const SLOT: Array[StringName] = [&"item_id", &"count", &"uses_left", &"spoil_left_s", &"worn"]
## cada-oficio-cumple: in each stack, whether its item spoiled when the run was kept.
const SPOILS: StringName = &"spoils"
const ENTRY: Array[StringName] = [&"layout_id", &"index", &"off_graph"]


## Everything `travel`'s run carries now, but not its bag (`stacks_out`) nor its sky.
static func take(travel: IslandTravel) -> Dictionary:
	var out: Dictionary = take_own(travel, _body(travel))
	for part: StringName in KEPT:
		var thing := part_of(travel, part)
		if thing != null and not OWN.has(part):
			out[part] = fields_out(thing, KEPT[part])
	out[&"history"] = list_out(travel.history.entries, ENTRY)
	out[&"talks"] = _talks_out(NpcKeeper.of(travel.session))
	out[&"members"] = _members_out(NpcKeeper.of(travel.session).companions)
	# A meeting is kept under the player's own object, which the next launch makes anew.
	out[&"key"] = _body(travel).get_instance_id()
	return out


## seguir-juntos: what one player, `body`, carries: their part of `take`.
static func take_own(travel: IslandTravel, body: PlayerBody) -> Dictionary:
	var out: Dictionary = {}
	for part: StringName in OWN:
		var thing := part_of(travel, part, body)
		if thing != null:
			out[part] = fields_out(thing, KEPT[part])
	out[&"timed"] = list_out(body.meters._timed, TIMED)
	return out


## seguir-juntos: gives `body` back what `take_own` kept.
static func put_own(travel: IslandTravel, kept: Dictionary, body: PlayerBody) -> void:
	for part: StringName in OWN:
		var thing := part_of(travel, part, body)
		var values: Variant = kept.get(part)
		if thing != null and values is Dictionary:
			fields_in(thing, values, KEPT[part])
	body.meters._timed.clear()
	for each: Dictionary in kept[&"timed"]:
		var left_s: float = each[&"time_left_s"]
		if left_s > 0.0:
			body.meters._timed.append(MeterOverTime.new(each[&"meter"], each[&"rate_per_s"] * left_s, left_s, each[&"cause"]))


## seguir-juntos: who the people of the run have met under `old` (a body's key) is the body `new` now.
static func meet_again(travel: IslandTravel, old: int, new: int) -> void:
	var keepers := NpcKeeper.of(travel.session)
	var books: Array[Array] = [[keepers.skippers, KEPT[&"Npcs/Carrier"]], [keepers.leccion, KEPT[&"Npcs/Leccion"]],
			[travel.session.run_record, [&"claims"]], [keepers.smugglers, [&"_told"]]]
	for id: StringName in keepers.talks:
		books.append([keepers.talks[id], TALK])
	for book: Array in books:
		fields_in(book[0], _under_new_key(fields_out(book[0], book[1]), old, new), book[1])
	for member: CompanionKeeper.Member in keepers.companions.members.values():
		if member.feeder_key == old:
			member.feeder = instance_from_id(new) as PlayerBody
			member.feeder_key = 0


## Puts `kept` (from `take`) back on `travel`'s run, which has just begun with the same seed.
static func put(travel: IslandTravel, from: Dictionary) -> void:
	var keepers := NpcKeeper.of(travel.session)
	# Meetings, lessons and what each person has been paid once are kept under the player's object.
	var kept: Dictionary = _under_new_key(from, from[&"key"], _body(travel).get_instance_id())
	put_own(travel, kept, _body(travel))
	for part: StringName in KEPT:
		var thing := part_of(travel, part)
		var values: Variant = kept.get(part)
		if thing != null and values is Dictionary and not OWN.has(part):
			fields_in(thing, values, KEPT[part])
	# el-cuerpo-no-se-repite: the lines go on after those said before the run was left.
	var recuerdos := RecuerdosKeeper.of(travel.session)
	if recuerdos != null:
		travel.session.world_state[VoiceTurns.STATE_KEY] = VoiceTurns.next(MeterVoices.CONTENT_ID, recuerdos.said_place, GameState.content)
	# la-misma-mar: the next crossing goes on from the number it would have had.
	Crossing.follow_serial(travel.session, travel.session.run_record.launched())
	travel.history.entries.clear()
	for each: Dictionary in kept[&"history"]:
		var entry := IslandHistory.Entry.new()
		fields_in(entry, each, ENTRY)
		travel.history.entries.append(entry)
	_talks_in(keepers, kept[&"talks"])
	_members_in(keepers.companions, kept[&"members"])
	var oficio := Oficio.of(_body(travel))
	if oficio != null:
		oficio._changed()
	LibretaKeeper.of(travel.session).go_on()


## The object that part `part` of a run is, or null when this run has none; `of` is whose, for a part of OWN.
static func part_of(travel: IslandTravel, part: StringName, of: PlayerBody = null) -> Object:
	var body: PlayerBody = of if of != null else _body(travel)
	var oficio := Oficio.of(body)
	match part:
		WALK:
			return travel
		RECORD:
			return travel.session.run_record
		PLAYER:
			return body
		METERS:
			return body.meters
		OFICIO:
			return oficio
		PRACTICA:
			return Practica.of(body)
		SABOR:
			return oficio.sabor if oficio != null else null
		FECHORIAS:
			return Fechorias.of(body)
		LIBRETA:
			return LibretaKeeper.of(travel.session).book()
		APUNTES:
			var notes := travel.get_node_or_null(^"Apuntes") as ApuntesKeeper
			return notes.apuntes if notes != null else null
		PLANTS:
			return IdentifyKeeper.of(travel.session)
	return travel.get_node_or_null(NodePath(part))


static func fields_out(from: Object, names: Array) -> Dictionary:
	var out: Dictionary = {}
	for named: StringName in names:
		var value: Variant = from.get(named)
		if value is Dictionary:
			value = (value as Dictionary).duplicate(true)
		elif value is Array:
			value = (value as Array).duplicate(true)
		elif typeof(value) >= TYPE_PACKED_BYTE_ARRAY:
			value = value.duplicate()
		out[named] = value
	return out


## Sets the fields `names` of `on` that `values` holds with the type they have.
static func fields_in(on: Object, values: Dictionary, names: Array) -> void:
	for named: StringName in names:
		if not values.has(named):
			continue
		var now: Variant = on.get(named)
		var value: Variant = values[named]
		if now is Dictionary and value is Dictionary:
			(now as Dictionary).assign(value)
		elif now is Array and value is Array:
			(now as Array).assign(value)
		elif typeof(now) == typeof(value):
			on.set(named, value.duplicate() if typeof(value) >= TYPE_PACKED_BYTE_ARRAY else value)


static func list_out(from: Array, names: Array[StringName]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for each: Object in from:
		out.append(fields_out(each, names))
	return out


static func stacks_out(slots: Array[InventorySlot]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for slot: InventorySlot in slots:
		var stack: Dictionary = fields_out(slot, SLOT)
		stack[&"bundle"] = stacks_out(slot.bundle)
		stack[SPOILS] = _spoil_s(slot.item_id) > 0.0
		out.append(stack)
	return out


# cada-oficio-cumple: the seconds the item `id` keeps for, 0 for one that never spoils.
static func _spoil_s(id: StringName) -> float:
	var item := GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null
	return item.spoil_s if item != null else 0.0


## cada-oficio-cumple: food kept by a build in which it did not spoil has no freshness written down, and is
## fresh now, not rotten. A file from before `SPOILS` tells no rotten fish from it, and is given both fresh.
static func stacks_in(stacks: Array) -> Array[InventorySlot]:
	var out: Array[InventorySlot] = []
	for stack: Dictionary in stacks:
		var slot := InventorySlot.new()
		fields_in(slot, stack, SLOT)
		if slot.spoil_left_s <= 0.0 and not stack.get(SPOILS, false):
			slot.spoil_left_s = _spoil_s(slot.item_id)
		slot.bundle = stacks_in(stack[&"bundle"])
		out.append(slot)
	return out


static func results_in(kept: Array) -> Array[CrossingResult]:
	var out: Array[CrossingResult] = []
	for each: Dictionary in kept:
		var result := CrossingResult.new()
		fields_in(result, each, RESULT)
		out.append(result)
	return out


static func _body(travel: IslandTravel) -> PlayerBody:
	return travel.session.body(travel.session.multiplayer.get_unique_id())


static func _talks_out(keeper: NpcKeeper) -> Dictionary:
	var out: Dictionary = {}
	for id: StringName in keeper.talks:
		out[id] = fields_out(keeper.talks[id], TALK)
	var jobs: Dictionary = {}
	for id: StringName in keeper.boatmen.jobs:
		jobs[id] = fields_out(keeper.boatmen.jobs[id], JOB)
	var informers: Dictionary = {}
	for id: StringName in keeper.informers.watches:
		informers[id] = fields_out(keeper.informers.watches[id], WATCH)
	var posts: Dictionary = {}
	for id: StringName in keeper.comite.watches:
		posts[id] = fields_out(keeper.comite.watches[id], WATCH)
	var books: Dictionary = {}
	for id: StringName in keeper.inspectors._books:
		books[id] = fields_out(keeper.inspectors._books[id], BOOK)
	return {"talks": out, "jobs": jobs, "informers": informers, "posts": posts, "books": books}


static func _talks_in(keeper: NpcKeeper, kept: Dictionary) -> void:
	keeper.talks.clear()
	for id: StringName in kept["talks"]:
		var talk := keeper.talk_of(id)
		if talk != null:
			fields_in(talk, kept["talks"][id], TALK)
	keeper.boatmen.jobs.clear()
	for id: StringName in kept["jobs"]:
		fields_in(keeper.boatmen.job_of(id), kept["jobs"][id], JOB)
	keeper.informers.watches.clear()
	for id: StringName in kept["informers"]:
		fields_in(keeper.informers.watch_of(id), kept["informers"][id], WATCH)
	keeper.comite.watches.clear()
	for id: StringName in kept["posts"]:
		fields_in(keeper.comite.watch_of(id), kept["posts"][id], WATCH)
	keeper.inspectors._books.clear()
	for id: StringName in kept["books"]:
		fields_in(keeper.inspectors.book_of(id), kept["books"][id], BOOK)


static func _members_out(keeper: CompanionKeeper) -> Dictionary:
	var out: Dictionary = {}
	for id: StringName in keeper.members:
		var member: CompanionKeeper.Member = keeper.members[id]
		var kept: Dictionary = fields_out(member, MEMBER)
		kept[&"state"] = member.state.to_dict() if member.state != null else {}
		kept[&"fed_by"] = member.feeder.get_instance_id() if is_instance_valid(member.feeder) else member.feeder_key
		out[id] = kept
	return out


static func _members_in(keeper: CompanionKeeper, kept: Dictionary) -> void:
	keeper.members.clear()
	for id: StringName in kept:
		var member := keeper._member_of(id)
		if member == null:
			continue
		fields_in(member, kept[id], MEMBER)
		member.state = CompanionState.from_variant(kept[id][&"state"])
		var host: PlayerBody = keeper.session().body(keeper.multiplayer.get_unique_id())
		# A file from before kept only that a player had fed him.
		var fed_by: int = kept[id].get(&"fed_by", host.get_instance_id() if kept[id].get(&"fed_by_player", false) else 0)
		if fed_by == host.get_instance_id():
			member.feeder = host
		else:
			member.feeder_key = fed_by


# `kept` with every mention of the player's old object, in keys and inside them, changed to the new one's.
static func _under_new_key(kept: Dictionary, old: int, new: int) -> Dictionary:
	return str_to_var(var_to_str(kept).replace(str(old), str(new)))
