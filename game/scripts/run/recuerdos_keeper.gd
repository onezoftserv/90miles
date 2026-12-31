class_name RecuerdosKeeper
extends Node
## los-recuerdos: this peer's keepsakes through a run. A child of the run's IslandTravel beside the
## libreta keeper, sharing its profile. It is local, like the libreta: it counts what this peer's own
## player did that a keepsake's unlock asks for (crossings finished alive by route, getting up
## again, the coast guard's capture scene), and at the run's end adds the counts to the profile,
## opens the keepsakes the record has earned and names them on the summary. When this peer's player
## appears it brings the keepsakes the profile has chosen: the host (or a solo peer) equips them at
## once; a client asks the host, which checks them (`CoopSession.ask_carried`, with la-herencia's
## skills and recipes). Works the same with
## exactly one player offline.

const NODE_NAME: StringName = &"Recuerdos"
## los-que-se-quedan: the log's end for a run whose party stayed (translated when shown).
const STAYED_CAUSE: String = "se quedaron en el cayo"
## aunque-se-caiga: the same for a run that lost its host.
const CUT_CAUSE: String = "se cayó la conexión"
## irse-tambien-cuenta: and one the player left on their feet.
const LEFT_CAUSE: String = "lo dejaste ahí"
## And one the host keeps for another day.
const SAVED_CAUSE: String = "quedó pa' otro día"
## se-acabo-pa-todos: and one its host gave up.
const CALLED_OFF_CAUSE: String = "quien hospeda lo dejó ahí"

var session: CoopSession = null
var perfil: Perfil = null
## What this run counted for this peer, by Perfil count key.
var run_counts: Dictionary[String, int] = {}
## te-conozco: the people who remember that this peer's player met this run.
var _people: Dictionary[StringName, bool] = {}
## en-la-cosa: of them, the ones already added to the profile when the run was given up -> whether they were new
## to it. A guest may still come back into the run.
var _banked: Dictionary[StringName, bool] = {}
## nadie-empieza-de-cero: the lines people said to this peer's player this run, in the order heard.
var _heard: PackedStringArray = []
## letra-fresca: which of its texts each sign read this run said to this peer's player, so it says it again.
var signs_read: Dictionary[String, int] = {}
## la-ultima-lectura: the people whose smoke this peer's player has no more need of, and the islands where they spoke
## of it (SmokeSigns).
var smoke: Dictionary[String, bool] = {}
## tu-parte-del-viaje: what the island the run opened on counted, until the host's first word. A client builds one
## before it knows which the run is on, so the host's takes its place.
var _opening: Array[String] = []
var _closed: bool = false
var _body: PlayerBody = null


## Makes the keeper of `keeper`'s run, beside it, reading and writing `keeper`'s profile.
static func attach(keeper: LibretaKeeper) -> RecuerdosKeeper:
	var made := RecuerdosKeeper.new()
	made.name = NODE_NAME
	made.session = keeper.session
	made.perfil = keeper.perfil
	made.session.next_way = made.turn
	keeper.travel.add_child(made)
	keeper.travel.island_loaded.connect(made._on_island_loaded)
	made._stand_on(keeper.travel.island)
	made._opening.assign(made.run_counts.keys())
	made.session.world_state_received.connect(func(_state: Dictionary) -> void: made._opening.clear())
	var scene := made.session.get_node_or_null(NodePath(CaptureScene.NODE_NAME)) as CaptureScene
	if scene != null:
		scene.heard_place = made.said_place
		scene.scene_started.connect(made._on_capture_scene)
		scene.line_changed.connect(func() -> void:
			made.met(scene.current_speaker_id)
			# otra-planilla: the next run's scene starts with what this one did not say.
			made.note_said([scene.current_line_id] as Array[StringName]))
		# el-estrecho: returned on the final crossing is caught by the coast guard too (the Pluma).
		scene.devuelto_reached.connect(made._on_capture_scene)
	return made


## The keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> RecuerdosKeeper:
	var keeper := LibretaKeeper.of(of_session)
	if keeper == null or keeper.travel == null:
		return null
	return keeper.travel.get_node_or_null(NodePath(NODE_NAME)) as RecuerdosKeeper


## This peer's own player appeared: its keepsakes come along, and its getting up is watched.
func bring(body: PlayerBody) -> void:
	if body == null or perfil == null:
		return
	# al-bote: what they picked or bought on the summary or in the lobby, after this keeper read the profile.
	perfil.refresh()
	watch(body)
	var ids: Array[StringName] = perfil.chosen()
	var row: PackedInt32Array = perfil.carried_row()
	var boosts: PackedStringArray = Puntos.to_list(perfil)
	var known: Dictionary[StringName, int] = Conocidos.of_profile(perfil)
	var landed: Dictionary[StringName, int] = Conocidos.landed_of(perfil)
	var heard: PackedInt32Array = YaDicho.row(perfil)
	if known.is_empty() and landed.is_empty() and heard.is_empty() and ids.is_empty() and perfil.carried_xp.is_empty() and perfil.taught_recipes.is_empty() and boosts.is_empty() and perfil.plants.is_empty():
		return
	if session.multiplayer.is_server():
		# que-viaje-es: the things come along only in a run that takes them in; the words below, in every one.
		var brings: bool = RunKind.brings(session)
		if brings:
			Recuerdos.equip(body, Recuerdos.checked(ids))
			# la-herencia: the skills and recipes a run before left.
			Herencia.apply(body, row, perfil.taught_recipes)
			# los-puntos: the boosts bought with Experiencia points.
			Puntos.apply(body, Puntos.checked(boosts))
		# te-conozco: the people this profile has met greet this player so.
		body.known_by = known
		body.landed_with = landed
		# nadie-empieza-de-cero: and start with what this player has not heard.
		body.heard_before = YaDicho.places(heard)
		# fruta-roja: the plants this profile knows, known to the party, unsaid.
		var keeper := IdentifyKeeper.of(session)
		if keeper != null and brings:
			keeper.bring(perfil.plants)
	else:
		session.ask_carried(Recuerdos.checked(ids), row, perfil.taught_recipes, boosts, perfil.plants, known, heard, landed)


## `body` is this peer's own player: its getting up is watched, and what it learned goes to the profile at the
## run's end. tu-parte-del-viaje: also the body a player who dropped comes back to, which brings nothing again.
func watch(body: PlayerBody) -> void:
	if body == null or _body == body:
		return
	_body = body
	if body.meters != null:
		body.meters.downed_changed.connect(_on_downed_changed)
		body.meters.last_stand_changed.connect(_on_downed_changed)


## This peer's own player, or null before it appears.
func own_body() -> PlayerBody:
	return _body if is_instance_valid(_body) else null


## la-medalla-avisa: what this peer's player can win in this run, for their libreta page (which asks by name).
func goal_lines() -> PackedStringArray:
	# que-viaje-es: nothing is won in a run that does not count.
	return Recuerdos.goal_lines(perfil, _so_far()) if RunKind.counts(session) else PackedStringArray()


## recien-llegao: the closed keepsakes whose record this run has completed, for their sound (AlarmSounds).
func completed() -> Array[StringName]:
	var ids: Array[StringName] = []
	if not RunKind.counts(session):
		return ids
	for keepsake: KeepsakeData in Recuerdos.completed(perfil, _so_far()):
		ids.append(keepsake.id)
	return ids


# What this run has counted so far, as `Recuerdos.progress` reads it.
func _so_far() -> Dictionary:
	var now: Dictionary = {}
	now.merge(run_counts)
	if is_instance_valid(session):
		for id: StringName in session.run_record.kills:
			now[Recuerdos.KILLED_NOW % id] = 1
		for keepsake: KeepsakeData in Recuerdos.all():
			if session.run_record.has_flag(Recuerdos.unlock_flag(keepsake.id)):
				now[String(Recuerdos.unlock_flag(keepsake.id))] = 1
	if is_instance_valid(_body) and not _body.background_id.is_empty():
		now[Recuerdos.OFICIO_NOW] = String(_body.background_id)
	return now


## Counts one more `key` this run (a test, or the shell).
func count(key: String, amount: int = 1) -> void:
	if amount > 0 and not key.is_empty():
		run_counts[key] = run_counts.get(key, 0) + amount


## te-conozco: this peer's player met NPC `id` this run (once a run; nothing for one who does not remember).
func met(id: StringName) -> void:
	if not id.is_empty() and not _people.has(id) and Conocidos.remembers(id):
		_people[id] = true
		count(Conocidos.COUNT_KEY % id)


## nadie-empieza-de-cero: somebody said `lines` to this peer's player (con-otros-ojos: or they said them
## themselves). One said again is the last said.
func note_said(lines: Array[StringName]) -> void:
	for id: StringName in lines:
		_heard.erase(String(id))
		_heard.append(String(id))


## el-cuerpo-no-se-repite: the lines said to this peer's player, or by them, this run, the last at the end.
func heard() -> PackedStringArray:
	return _heard.duplicate()


## el-cuerpo-no-se-repite: what was read in this run goes to the profile, for a run that will not be closed: one
## given up, left for later, or that a guest leaves. It was read all the same. Does not save.
func keep_words() -> void:
	if not _closed and perfil != null:
		perfil.keep_heard(_heard)


## en-la-cosa: this peer gives the run up: whoever they met was met all the same, so those counts go to the profile
## now, and once, whether or not a guest comes back into the run and it is closed later. Does not save.
func keep_people() -> void:
	if _closed or perfil == null or not RunKind.counts(session):
		return
	# aunque-se-caiga: a guest whose host went counted the run as it stood, and came back into it.
	var paid: Dictionary = perfil.counts_paid(RunKind.run_id(session))
	for id: StringName in _people:
		var key: String = Conocidos.COUNT_KEY % id
		if not run_counts.has(key):
			continue
		if not paid.has(key):
			_banked[id] = perfil.count_of(key) == 0
			perfil.add_count(key, run_counts[key])
		run_counts.erase(key)


## en-la-cosa: who this peer's player met this run and the profile has not counted, for a kept run that is never
## gone on with (GameShell).
func people() -> PackedStringArray:
	var found := PackedStringArray()
	if not RunKind.counts(session):
		return found
	for id: StringName in _people:
		if run_counts.has(Conocidos.COUNT_KEY % id):
			found.append(String(id))
	return found


## con-otros-ojos: how lately line `id` was said, this run's after every other run's: 0 for never.
func said_place(id: StringName) -> int:
	var at: int = _heard.find(String(id))
	if at >= 0:
		return YaDicho.MAX_LINES + at + 1
	return perfil.heard_lines.find(String(id)) + 1 if perfil != null else 0


## atencion-atencion: which of `count` ways of a line kept in a list (the coast guard's) this peer shows now:
## one never shown, looking from `from` on, else the one shown longest ago. It counts as said. They are
## remembered as `<stem>_<place>`, so new ways go at the end of their list.
func turn(stem: String, count: int, from: int = 0) -> int:
	var ids: Array[StringName] = []
	for n: int in count:
		ids.append(StringName("%s_%d" % [stem, n + 1]))
	var at: int = OtrosOjos.next_of(session, ids, from)
	if not ids.is_empty():
		note_said([ids[at]])
	return at


## letra-fresca: which of the `count` texts of the sign standing at `key`, remembered as `stem`, this peer's
## player reads: what it said the first time this run, or the turn's (looking from its own, `from`).
func sign_way(key: String, stem: String, count: int, from: int) -> int:
	if not signs_read.has(key):
		signs_read[key] = turn(stem, count, from)
	return signs_read[key]


## A crossing ended on this peer: when this peer's player rode it and is alive, it counts for its
## route.
func crossed(finished: CrossingResult) -> void:
	if finished == null or session == null:
		return
	var rider: Dictionary = finished.riders.get(session.multiplayer.get_unique_id(), {})
	if rider.is_empty() or rider.get("dead", false):
		return
	count(Perfil.ROUTE_COUNT % String(finished.route_id))


## los-recuerdos-que-faltan: the party reached an island of `family` (a DataEnums.ChainFamily; anything
## below 0, no island, counts nothing).
func reached(family: int) -> void:
	if family >= 0:
		count(Perfil.FAMILY_COUNT % family)


func _on_island_loaded(loaded: SandbarIsland) -> void:
	if not session.multiplayer.is_server():
		for key: String in _opening:
			run_counts.erase(key)
	_opening.clear()
	_stand_on(loaded)


# The party is on `loaded`: its cay and its family count, but the secret cay's never do.
func _stand_on(loaded: SandbarIsland) -> void:
	if loaded != null and loaded.layout != null and not loaded.layout.off_graph:
		reached(loaded.layout.chain_family)
		count(LoVisto.key_of(loaded.layout))


# The run landed: who this peer's player was, and which companions came ashore with the party.
func _count_landing(summary: RunSummary) -> void:
	if not summary.landed:
		return
	if _body != null and is_instance_valid(_body) and not _body.background_id.is_empty():
		count(Perfil.LANDED_AS_COUNT % String(_body.background_id))
	for id: StringName in summary.companion_fates:
		if summary.companion_fates[id] == EndingRoleData.NpcEndState.ARRIVED:
			count(Perfil.NPC_LANDED_COUNT % String(id))


## The run is over (from LibretaKeeper.close_run, after the run was counted): the counts go to the
## profile, the keepsakes the record earned open, so do those a favour opened (la-foto: the run's
## `keepsake_<id>` flags), and `summary` names them. A second call changes nothing.
func close_run(summary: RunSummary) -> void:
	if _closed or perfil == null:
		return
	_closed = true
	# nadie-empieza-de-cero: what people said this run is the last to be said again.
	perfil.keep_heard(_heard)
	# que-viaje-es: a run that does not count leaves the words and nothing else.
	if not summary.counted:
		return
	# lo-vivido-cuenta: what nothing reads yet, and could not be counted afterwards.
	# aunque-se-caiga: by the body, since a lost host leaves no connection to ask who this peer was.
	for key: String in LifetimeCounts.of_run(summary, session.peer_of(own_body()), session.run_record.kills, GameState.content):
		count(key)
	_count_landing(summary)
	# tu-mejor-viaje: what this landing is measured against, before it is written down.
	summary.best_trip_before_s = perfil.best_trip_s()
	summary.first_with_people = summary.companions_saved > 0 and summary.best_trip_before_s > 0 and not perfil.has_landed_with_people()
	# el-premio-en-la-mano: the cays, ways off and people this profile had never met, before they are counted.
	var isles_new: Array[Sight] = _new_sights(LoVisto.isles()) if perfil.runs > 1 else ([] as Array[Sight])
	var ways_new: Array[Sight] = _new_sights(LoVisto.ways())
	var met_now: Array[StringName] = _new_people()
	# algo-que-querer: and the run it was, since whoever was just met comes first for a while.
	for id: StringName in met_now:
		perfil.counts[Recuerdos.MET_IN % id] = perfil.runs
	# antes-de-zarpar: the first landing with this oficio, right after the ending.
	var landed_as: RunPrize = _first_landing_as(summary)
	if landed_as != null:
		summary.prizes.push_front(landed_as)
	# aunque-se-caiga: what this same run counted as it stood is there already.
	var counts_paid: Dictionary = summary.paid.get(Perfil.PAID_COUNTS, {})
	for key: String in run_counts:
		perfil.add_count(key, run_counts[key] - counts_paid.get(key, 0))
	var plants_before: int = perfil.plants.size()
	var recipes_before: int = perfil.taught_recipes.size()
	# la-herencia: what this peer's player learned goes to the profile.
	if _body != null and is_instance_valid(_body):
		var carried_before: Dictionary = perfil.carried_xp.duplicate()
		var xp_paid: Dictionary = summary.paid.get(Perfil.PAID_XP, {})
		var raised: Array[Dictionary] = Herencia.keep(perfil, _body, summary.landed, xp_paid, RunKind.brings(session))
		# la-ultima-lectura: it says what the next run starts with, so with one raised it names those carried before too.
		summary.carried = Herencia.raised_line(Herencia.carried_levels(perfil)) if not raised.is_empty() else ""
		if summary.cut:
			summary.paid = _paid_so_far(counts_paid, Herencia.paid_by(carried_before, perfil.carried_xp, xp_paid), summary.best_mile_before)
	# fruta-roja: every plant the party named this run, kept for good, however the run ended.
	var plants_known := IdentifyKeeper.of(session)
	if plants_known != null:
		perfil.keep_plants(plants_known.known_list())
	var plants: RunPrize = RunPrize.plants(perfil.plants.slice(plants_before))
	var recipes: RunPrize = RunPrize.recipes(perfil.taught_recipes.slice(recipes_before))
	# los-puntos: the islands reached bank their points.
	summary.points_earned = Puntos.earn(perfil, summary.islands_reached, summary.points_paid)
	if summary.cut:
		summary.paid[Perfil.PAID_POINTS] = summary.points_paid + summary.points_earned
	# la-bitacora: the run goes in the log, with what ended this peer's player.
	var cause: String = ""
	var details: Dictionary = log_details(summary)
	for entry: Dictionary in summary.entries:
		if own_body() != null and entry.get("peer", 0) == session.peer_of(_body) and entry.get("dead", false):
			cause = entry.get("cause_label", "")
			details["died_of"] = entry.get("cause", &"")
	# los-que-se-quedan: a player alive at the family's table reads so in the log.
	if cause.is_empty() and summary.stayed:
		cause = STAYED_CAUSE
	if cause.is_empty() and summary.cut:
		cause = {RunSummary.CutBy.LINE: CUT_CAUSE, RunSummary.CutBy.SAVED: SAVED_CAUSE, RunSummary.CutBy.CALLED_OFF: CALLED_OFF_CAUSE}.get(summary.cut_by, LEFT_CAUSE)
	perfil.log_run(summary.islands_reached, summary.days, summary.landed, cause, details)
	summary.count_points(perfil)
	perfil.save()
	# la-foto: a keepsake a favour opened this run (its run flag reaches every peer).
	var opened: Array[StringName] = Recuerdos.open_from_flags(perfil, summary.flags)
	opened.append_array(Recuerdos.newly_unlocked(perfil))
	# dos-ventanas: another copy of the game may have put them on already, and a second touch takes one off.
	perfil.refresh()
	for id: StringName in opened:
		var keepsake := Recuerdos.data(id)
		if keepsake != null:
			# el-premio-en-la-mano: with a place free, it comes along to the next run without being asked.
			var comes: bool = perfil.chosen().has(id) or (perfil.chosen().size() < Recuerdos.MAX_CHOSEN and perfil.toggle_chosen(id, Recuerdos.MAX_CHOSEN))
			summary.prizes.append(RunPrize.keepsake(keepsake, comes))
	# pelos-ganados: the hairs and hats this run won (a hat anyone wore reaches every peer as a flag).
	for part: LookPart in Estrenos.newly_won(perfil, summary.flags):
		summary.prizes.append(RunPrize.look(part))
	var ways: RunPrize = RunPrize.ways(ways_new, LoVisto.count(LoVisto.ways(), perfil))
	var sights: RunPrize = RunPrize.sights(isles_new, LoVisto.count(LoVisto.isles(), perfil))
	var people: RunPrize = RunPrize.people(met_now, LoVisto.count(LoVisto.people(perfil), perfil))
	for learned: RunPrize in [plants, recipes, ways, sights, people]:
		if learned != null:
			summary.prizes.append(learned)


# aunque-se-caiga: what the counts of a run cut short have paid between them, for its end.
func _paid_so_far(counts_paid: Dictionary, xp: Dictionary, best_mile: int) -> Dictionary:
	var added: Dictionary = counts_paid.duplicate()
	for key: String in run_counts:
		added[key] = maxi(added.get(key, 0), run_counts[key])
	return {Perfil.PAID_XP: xp, Perfil.PAID_COUNTS: added, Perfil.PAID_BEST: best_mile}


# The prize for landing with an oficio that had never landed on this install; null for anything else.
# cada-oficio-cumple: it says so when this peer's player died before their people landed.
func _first_landing_as(summary: RunSummary) -> RunPrize:
	# aunque-se-caiga: asked of the body, since a run can be counted once the host is gone and nobody has an id.
	var peer: int = session.peer_of(own_body())
	var died: bool = peer != 0 and summary.entries.any(func(entry: Dictionary) -> bool: return entry.get("peer", 0) == peer and entry.get("dead", false))
	for id: StringName in GameState.content.list_ids(&"backgrounds"):
		var key: String = Perfil.LANDED_AS_COUNT % String(id)
		if not run_counts.has(key) or perfil.count_of(key) > 0:
			continue
		var left: int = GameState.content.list_ids(&"backgrounds").filter(func(other: StringName) -> bool:
			return other != id and perfil.count_of(Perfil.LANDED_AS_COUNT % String(other)) == 0).size()
		return RunPrize.landed_as(GameState.content.get_entry(&"backgrounds", id) as BackgroundData, left, died)
	return null


# lo-visto: what of `all` this run saw that no run before it had, in the journey's own order. The raft's way off
# is nobody's discovery.
func _new_sights(all: Array[Sight]) -> Array[Sight]:
	var found: Array[Sight] = all.filter(func(sight: Sight) -> bool:
		return not sight.known_from_start and not LoVisto.seen(sight, perfil) and Array(sight.keys).any(func(key: String) -> bool: return run_counts.has(key)))
	# la-ultima-lectura: the plain cay goes by the name the arrow gives them all, so whoever had stood on another
	# face of it has been to "the storm cay" before.
	for sight: Sight in found:
		if not sight.isle.is_empty() and sight.variant.is_empty() and all.any(func(other: Sight) -> bool: return other != sight and other.isle == sight.isle and LoVisto.seen(other, perfil)):
			sight.name = Habla.t(LoVisto.OTHER_ONE) % sight.name
	return found


## lo-que-te-falta: which of the cays `offered` this player has stood on and still not seen every face of.
func with_other_faces(offered: Array[StringName]) -> Array[StringName]:
	var isles: Array[Sight] = LoVisto.isles()
	return offered.filter(func(id: StringName) -> bool: return LoVisto.has_other_face(id, perfil, isles, run_counts))


# The people this run met who had never met this player.
func _new_people() -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in _people:
		if perfil.count_of(Conocidos.COUNT_KEY % id) == 0 or _banked.get(id, false):
			found.append(id)
	return found


## la-bitacora-larga: what the log keeps of this run beside its line (Perfil.LOG_NUMBERS and LOG_TEXTS).
func log_details(summary: RunSummary) -> Dictionary:
	var details: Dictionary = {
		"at": int(Time.get_unix_time_from_system()),
		"version": NetVersion.version(),
		"party": summary.entries.size(),
		"level": GameState.experiencia_level,
		"seconds": floori(summary.length_s),
		"mile": summary.mile,
		# que-viaje-es: the run is told apart by its name, so its number is kept beside it, to be given to a friend.
		"seed": RunDice.number_of(session),
	}
	if _body != null and is_instance_valid(_body):
		details["oficio"] = String(_body.background_id)
	if not summary.raft_name.is_empty():
		details["raft"] = summary.raft_name
	# irse-tambien-cuenta: a run given up is over, so no later end takes its place.
	if summary.goes_on():
		details[Perfil.LOG_CUT] = true
		details[Perfil.LOG_PAID] = summary.paid
	elif summary.cut and summary.cut_by == RunSummary.CutBy.CALLED_OFF:
		details[Perfil.LOG_CALLED_OFF] = true
	return details


func _on_downed_changed(active: bool) -> void:
	if not active and _body != null and is_instance_valid(_body) and _body.meters != null and not _body.meters.dead:
		count(Perfil.STOOD_UP_COUNT)


func _on_capture_scene() -> void:
	count(Perfil.CAPTURED_COUNT)
