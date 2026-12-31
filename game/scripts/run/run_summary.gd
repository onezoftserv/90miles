class_name RunSummary
extends RefCounted
## What the run summary shows (endings-progression "Run summary totals" and "Cause of death on
## the run summary"): the totals and one entry per player. Entry keys: `name`, `dead`, `cause`
## (a DeathCause id, empty for a survivor), `cause_label`, `line` (the one-liner), `line_id`,
## `peer` (0 for a removed player), `tip` for a death (what to do next time), with `again` when the run before
## ended the same way for this peer's player (la-misma-piedra) and `told` when they had read that very tip, `raised`
## when the medal had got them up (cuarenta-viajes), and `route` (its name) and `route_id` only for a survivor who
## left by a route, whose one-liner is that route's (endings-progression "Survivor one-liners"), and
## `swam` only for one of them who came in swimming because what they left on broke (con-los-brazos).
## `nickname` (los-nombretes) is what the run leaves them called, and why.
## Living players come first in peer order, then the removed in removal order.
## It also carries this peer's libreta (la-travesia): see `landed`, `libreta`, `landing`, `ending`.

## aunque-se-caiga: why a run was counted before its end: the line to its host fell, this peer's player left it, the host
## left it for later, or whoever it belonged to gave it up. se-acabo-pa-todos: or its host did, on a guest's screen.
enum CutBy { LINE, LEAVING, SAVED, GIVING_UP, CALLED_OFF }

## The endings that are no landing and still play their scene on the card.
const OFF_LAND_ENDINGS: Array[int] = [DataEnums.Ending.DEVUELTO, DataEnums.Ending.SE_QUEDARON]
## con-los-brazos: the arrival lines of whoever swam in from what broke under them, whatever it was.
const WRECKED: StringName = &"wrecked"
## cuarenta-viajes: what the profile keeps as read of a creature with no tip of its own: the text of its card.
const OWN_TEXT: String = "hint_%s"

var islands_reached: int = 1
## hasta-donde-llegaste: the furthest mile from Cuba the party got to (-1: not told, as in a summary made by
## hand), and the furthest this install's player had been before it (0: this was the first run).
var mile: int = -1
var best_mile_before: int = 0
## la-balsa-con-nombre: the raft's name with its number, "" for none.
var raft_name: String = ""
var days: int = 1
## la-clave: the run's number, which the summary says in four words; 0 for none.
var number: int = 0
var length_s: float = 0.0
## tu-mejor-viaje: for a landing this peer's player lived, their shortest one before it (0: none), and whether it is
## their first with somebody picked up on a cay, after landing without.
var best_trip_before_s: int = 0
var first_with_people: bool = false
## papo: companions who reached land with the party, and those met and lost (dead, left behind, or
## still with a party that never landed). Found texts stay 0 until they exist. One that stayed of its
## own will (tomas, STAYED) is neither.
var companions_saved: int = 0
var companions_lost: int = 0
## papo: what became of each companion met (NPC id -> EndingRoleData.NpcEndState), which the
## ending reads for its survivors and its slots.
var companion_fates: Dictionary[StringName, int] = {}
var texts_found: int = 0
## el-album: kinds this install's player has ever seen (and those among them seen first in this run), and
## how many the album can hold.
var album_seen: int = 0
var album_new: int = 0
var album_total: int = 0
## la-experiencia: this peer's Experiencia level before the run was counted and after (-1: not
## counted, as in a summary made by hand).
var experiencia_before: int = -1
var experiencia_after: int = -1
## una-meta-a-tu-alcance: how many runs of this peer's install have landed, this one included; and whether this
## peer sailed on someone else's boat, whose level the run plays.
var landings: int = 0
## cuarenta-viajes: how many times this install's player has lived to see land, this run included (0: not counted).
var nth_landing: int = 0
var guest: bool = false
## el-premio-en-la-mano: what this run won for this peer's install, in the order it shows: an ending read
## for the first time, backgrounds, keepsakes, hairs and hats, plants and recipes learned for good, and the
## islands and people met for the first time.
var prizes: Array[RunPrize] = []
## lo-ganado: the ending this peer's player read, by name ("" for none), whether it is the first time,
## and how many of the endings this install has read.
var ending_name: String = ""
var ending_new: bool = false
var endings_seen: int = 0
var endings_total: int = 0
## lo-ganado: the closest thing left to win, in one line ("" with nothing left).
var closest: String = ""
## a-las-claras: the same with more to it, shown where it fits (Recuerdos.Goal.full).
var closest_full: String = ""
## guardado-entero: this install's profile could not be written at the run's end.
var unsaved: bool = false
## la-herencia: the carried skill levels this run raised ("Pesca 1, Construcción 2"); "" for none.
var carried: String = ""
## los-puntos: the Experiencia points this run banked on this peer's install, and the bank after.
var points_earned: int = 0
var points_banked: int = 0
## lo-ganado: whether the bank holds no more, and whether a boost is still for sale.
var points_full: bool = false
var points_useful: bool = true
## la-balsa-con-nombre: every boost is bought and nothing for the raft yet: the points have a new use.
var points_open_raft: bool = false
## cada-cosa-su-nombre: a name for it that the bank pays for tonight; "" for none.
var points_raft_name: String = ""
## a-las-claras: what it means, for who reads the game in English.
var points_raft_gloss: String = ""
## cada-cosa-su-nombre: the price of the cheapest boost while the bank pays for none; 0 when it pays for one.
var points_short_of: int = 0
## el-premio-en-la-mano: some were spent on the Recuerdos page since the run ended.
var points_spent: bool = false
## cada-cosa-a-su-hora: seconds the bells of the last death still ring on this peer as its summary comes up (0: long
## over, or nobody died).
var bells_s: float = 0.0
## que-viaje-es: false for a run that does not count (RunKind): the summary says so in one line, and nothing of it
## is measured against earlier runs.
var counted: bool = true
var entries: Array[Dictionary] = []
## la-travesia "The story: la libreta", filled by LibretaKeeper.close_run on each peer for itself.
## The party landed at the end of the journey.
var landed: bool = false
## los-que-se-quedan: the party chose to stay with the family on the storm key: no landing and no loss.
var stayed: bool = false
## aunque-se-caiga: the run may go on without this peer's player, who lost its host or left it: it is counted as it
## stood, and nothing of it is an ending. irse-tambien-cuenta: `cut_by` says why, and a run given up does not go on.
var cut: bool = false
var cut_by: CutBy = CutBy.LINE
## irse-tambien-cuenta: whoever left it was the last one playing, so there is no run without them.
var last_one: bool = false
## a-las-claras: this peer's player had died, and comes back at the next landing of the run if they go in again.
var returns_next: bool = false
## aunque-se-caiga: the points this run banked when it was counted so before, and the rest that count paid
## (Perfil.LOG_PAID); on a run cut short, once it is closed, what the two have paid.
var points_paid: int = 0
var paid: Dictionary = {}
## la-misma-piedra: what this player's row says, on a run cut short: read once this summary shows.
var unread_lines: PackedStringArray = []
## This peer's libreta so far, one page per island reached: `header` ("Día 2 · Milla 20") and `text`.
var libreta: Array[Dictionary] = []
## After a landing this peer lived through: the line written on land, then the promise's answer
## (a page headed "Lo prometido", Libreta.KEPT_ES). Empty otherwise.
var landing: Array[Dictionary] = []
## otra-vez-de-este-lado: what this peer writes on landing again, before the libreta is read back; empty on a
## first landing.
var again: Array[Dictionary] = []
## Whether the landing card plays for this peer before the summary shows.
var ending: bool = false
## el-estrecho: the run's ending (DataEnums.Ending, or EndingScene.NONE) and its handwritten scene as
## card pages, which open the landing card (for `devuelto`, they are the whole card).
var ending_id: int = -1
var ending_pages: Array[Dictionary] = []
## cada-llegada-su-cuento: which telling of it the pages are (0 for the first).
var ending_telling: int = 0
## los-finales: the run's flags when the summary was made (the host's, mirrored to every client:
## coop-networking "Run flags on every peer"), which the ending's lines and roles read.
var flags: Dictionary[StringName, bool] = {}
## las-estampas: each player's look when the summary was made, by peer id: {slot, pinta} (the body's
## look slot and its Pinta). The ending's picture draws the living players in them; drawing only.
var looks: Dictionary[int, Dictionary] = {}
# ese-ya-me-lo-se: the one-liners and nicknames the host had read when the run began, the last at the end, then this summary's.
var _told: PackedStringArray = []


## The summary of `session`'s run, read from its players, their routes and the run seed.
static func collect(session: CoopSession, islands: int, day: int, run_length_s: float, lines: DeathLines, catalog: ContentCatalog, arrival_lines: DeathLines = null) -> RunSummary:
	var made := RunSummary.new()
	made.islands_reached = islands
	made.days = day
	made.length_s = run_length_s
	made._told = session.world_state.get(CoopSession.TOLD_KEY, PackedStringArray()).duplicate()
	var run_seed: int = session.world_state["run_seed"] if session.world_state.get("run_seed") is int else 0
	made.number = run_seed
	var routes := session.get_node(^"Routes") as IslandRoutes
	var travel := IslandTravel.of(session)
	for peer_id: int in session.peer_ids():
		var body: PlayerBody = session.body(peer_id)
		made.looks[peer_id] = {"slot": body.look_slot, "pinta": body.pinta}
		var meters := body.meters
		var player_name: String = session.player_name(peer_id)
		if meters.dead:
			made._add_dead(player_name, peer_id, DeathCause.of(meters), run_seed, lines, catalog, session.locale)
			# cuarenta-viajes: known on the host and on this player's own machine, which is where it is read; not to a
			# guest who dropped out and came back since, whose new body was never told.
			made.entries[-1]["raised"] = meters.free_revive_spent
		else:
			var swam: bool = travel != null and travel.swam_in(peer_id)
			made.add_survivor(player_name, peer_id, routes.route_left_by(peer_id), run_seed, arrival_lines, catalog, session.locale, swam)
	made._give_nicknames(session, run_seed)
	var companions := CompanionKeeper.of(session)
	if companions != null:
		made.set_companions(companions.fates())
	made.flags = session.run_record.flags.duplicate()
	# A run that built no raft had none to name.
	made.raft_name = LaBalsa.name_in(session.run_record) if LaBalsa.number(session.run_record) > 0 else ""
	var removed: Array[String] = session.removed_names()
	var causes: Array[StringName] = session.removed_causes()
	for index: int in removed.size():
		var cause: StringName = causes[index] if index < causes.size() else DeathCause.REMOVED
		made._add_dead(removed[index], 0, cause, run_seed, lines, catalog, session.locale)
	return made


## aunque-se-caiga: the run is counted as it stands: whoever is alive is still in it. irse-tambien-cuenta: but for
## player `own_peer`, who left it, and for everybody when it was given up.
func cut_short(by: CutBy = CutBy.LINE, own_peer: int = 0) -> void:
	cut = true
	cut_by = by
	for entry: Dictionary in entries:
		if not entry["dead"]:
			entry["cut"] = true
			entry["left"] = not goes_on() or (by == CutBy.LEAVING and own_peer != 0 and entry["peer"] == own_peer)
			# At sea when it was cut: the way off's line says they arrived.
			entry["line"] = ""
			entry["line_id"] = &""
			entry.erase("route")
			entry.erase("route_id")
	# Whoever travels with them has not been lost.
	for id: StringName in companion_fates:
		if companion_fates[id] == EndingRoleData.NpcEndState.ANY:
			companions_lost -= 1


## irse-tambien-cuenta: whether this run, counted before its end, may still have one, which takes this count's place.
func goes_on() -> bool:
	return cut and not cut_by in [CutBy.GIVING_UP, CutBy.CALLED_OFF]


## aunque-se-caiga: `unread` is this same run counted before as it stood, which nobody has read: what it won is
## told here.
func take_in(unread: RunSummary) -> void:
	prizes.append_array(unread.prizes)
	points_earned += unread.points_earned
	if carried.is_empty():
		carried = unread.carried


## el-premio-en-la-mano: what is left in `perfil`'s bank now, some of it spent since the run ended.
func count_points_left(perfil: Perfil) -> void:
	var had: int = points_banked
	var were_useful: bool = points_useful
	count_points(perfil)
	points_spent = points_spent or had != points_banked or were_useful != points_useful


## los-puntos: what `perfil`'s bank holds and what it is good for.
func count_points(perfil: Perfil) -> void:
	points_banked = perfil.puntos
	points_full = perfil.puntos >= Puntos.tuning().max_banked
	points_useful = Puntos.anything_left(perfil)
	points_open_raft = RaftShop.can_start(perfil)
	var ware: RaftWare = RaftShop.next_name(perfil)
	points_raft_name = ware.name_es if ware != null else ""
	points_raft_gloss = ware.gloss_en if ware != null else ""
	points_short_of = Puntos.cheapest(perfil) if perfil.puntos < Puntos.cheapest(perfil) else 0


## lo-ganado, a-las-claras: `next` is what `perfil`'s player is closest to now.
func name_next(next: Recuerdos.Goal) -> void:
	closest = next.line
	closest_full = next.full


## The names of the prizes of `kind`, in order.
func prize_names(kind: RunPrize.Kind) -> Array[String]:
	var names: Array[String] = []
	for prize: RunPrize in prizes:
		if prize.kind == kind:
			names.append(prize.thing)
	return names


## otra-vez-de-este-lado: whether this peer had read the ending's scene in a run before.
func ending_known() -> bool:
	return not ending_name.is_empty() and not ending_new


## mijo-y-mija: whether the player `peer_id` is a woman, by the look they had when the summary was made.
func is_woman(peer_id: int) -> bool:
	return looks.has(peer_id) and Pinta.is_woman(String(looks[peer_id].get("pinta", "")), int(looks[peer_id].get("slot", 0)))


## mijo-y-mija: whether the ending is said to a woman: the only one who arrived when only one did, whoever
## reads it; else whoever is reading.
func told_to_a_woman() -> bool:
	if ending_id == DataEnums.Ending.SOLO:
		for entry: Dictionary in entries:
			if not entry.get("dead", false):
				return is_woman(entry.get("peer", 0))
	return Habla.woman


## Whether an ending's scene plays for this peer: a landing it lived through, or one of the endings
## that are no landing and have a scene.
func plays_ending() -> bool:
	return ending or (OFF_LAND_ENDINGS.has(ending_id) and not ending_pages.is_empty())


## papo: the companions' fates, and the saved and lost they count to.
func set_companions(fates: Dictionary[StringName, int]) -> void:
	companion_fates = fates.duplicate()
	companions_saved = 0
	companions_lost = 0
	for id: StringName in fates:
		if fates[id] == EndingRoleData.NpcEndState.ARRIVED:
			companions_saved += 1
		elif fates[id] != EndingRoleData.NpcEndState.STAYED:
			companions_lost += 1


# los-nombretes: `nickname` on each entry, from what each player got up to. otro-nombrete: one the host has not read
# before one they have; `nickname_id` is read with the rest of the summary.
func _give_nicknames(session: CoopSession, run_seed: int) -> void:
	var counted: Array[PackedInt32Array] = []
	for entry: Dictionary in entries:
		var counts: PackedInt32Array = Fechorias.of(session.body(entry["peer"])).counts.duplicate()
		# lo-que-acaba-de-pasar: nobody who starved is named after how much they ate.
		if entry["cause"] == DeathCause.HUNGER:
			counts[Fechorias.Deed.ATE] = 0
		counted.append(counts)
	var given: Array[NombreteData] = Nombretes.standard().deal(counted, run_seed, _told)
	for index: int in entries.size():
		entries[index]["nickname"] = given[index].text(given[index].times_in(counted[index]), session.locale, is_woman(entries[index]["peer"]))
		entries[index]["nickname_id"] = given[index].id


# A death: the cause, its label and the line this cause's next player gets.
func _add_dead(player_name: String, peer_id: int, cause: StringName, run_seed: int, lines: DeathLines, catalog: ContentCatalog, locale: String) -> void:
	var nth: int = 0
	for earlier: Dictionary in entries:
		if earlier["cause"] == cause:
			nth += 1
	var line := joke(lines.pool(lines.state_of(cause, catalog)), run_seed + nth)
	entries.append({
		"name": player_name, "dead": true, "cause": cause,
		"cause_label": DeathCause.label(cause, catalog),
		"line": DeathLines.text(line, locale, false, is_woman(peer_id)), "line_id": line.id if line != null else &"",
		"peer": peer_id,
		# que-no-te-pase: the summary says it once, however many died of it.
		"tip": DeathLines.tip_for(cause, run_seed, catalog, locale),
	})


## ese-ya-me-lo-se: a line of `pool` for this summary, the same on every peer: from `start` on, the first that the
## host had not read when the run began and that this summary does not say already, or the one read longest ago.
func joke(pool: Array[DialogueLineData], start: int) -> DialogueLineData:
	var line := DeathLines.least_read(pool, start, _told)
	if line != null:
		_told.append(String(line.id))
	return line


## ese-ya-me-lo-se: the one-liners and nicknames among `read` (Perfil.read_lines), in its order: what a host tells
## its run.
static func jokes_in(read: PackedStringArray, catalog: ContentCatalog) -> PackedStringArray:
	var jokes := PackedStringArray()
	for id: StringName in [DeathLines.CONTENT_ID, DeathLines.SURVIVOR_ID] as Array[StringName]:
		jokes.append_array(DeathLines.from_catalog(catalog, id).line_ids())
	jokes.append_array(Nombretes.standard().ids())
	return PackedStringArray(Array(read).filter(func(id: String) -> bool: return jokes.has(id)))


## la-misma-piedra: `peer_id`, this peer's player, reads for each cause a tip they have not read yet, the first of
## it: `read` holds the ids of the lines their profile read (the last at the end), and `ended_before` how the run
## before this one ended for them, as the log says it. `sent_back`: a cutter took them home, so whoever is alive did
## not arrive: their row says no line, and this peer's player's own the tip for that (lo-prometido-es-deuda).
## Returns the ids of all this summary says: every row's one-liner (ese-ya-me-lo-se) and nickname
## (otro-nombrete), and the tips.
func speak_anew(peer_id: int, read: PackedStringArray, ended_before: String, catalog: ContentCatalog, locale: String = Habla.locale, sent_back: bool = false) -> PackedStringArray:
	var said := PackedStringArray()
	var tips: Dictionary[StringName, DialogueLineData] = {}
	for entry: Dictionary in entries:
		var dead: bool = entry["dead"]
		var joke_id := String(entry.get("line_id", &""))
		if not joke_id.is_empty() and (dead or not sent_back):
			said.append(joke_id)
		var nickname_id := String(entry.get("nickname_id", &""))
		if not nickname_id.is_empty():
			said.append(nickname_id)
		# lo-prometido-es-deuda: being taken back home from the last crossing can be met with, too.
		var returned: bool = sent_back and not dead and entry["peer"] == peer_id
		if peer_id == 0 or not (dead or returned):
			continue
		var cause: StringName = DeathLines.RETURNED if returned else entry["cause"]
		var ended: String = String(cause) if returned else entry["cause_label"]
		if entry["peer"] == peer_id and not ended_before.is_empty() and ended_before == ended:
			entry["again"] = true
		if not tips.has(cause):
			tips[cause] = DeathLines.least_read(DeathLines.tips_of(cause, catalog), 0, read)
			if tips[cause] != null:
				said.append(String(tips[cause].id))
			elif not String(entry.get("tip", "")).is_empty():
				said.append(OWN_TEXT % cause)
		# cuarenta-viajes: they have read this very advice before. A creature's own text is kept as read like a tip.
		entry["told"] = read.has(String(tips[cause].id) if tips[cause] != null else OWN_TEXT % cause)
		if tips[cause] != null:
			entry["tip"] = DeathLines.text(tips[cause], locale)
	return said


## A survivor: the route they left by, if any, and that route's line for the next survivor of it
## under `run_seed` (the same pick as death lines, so every peer shows the same line).
## con-los-brazos: who `swam` in, because what they left on broke under them, gets a WRECKED line instead.
func add_survivor(player_name: String, peer_id: int, left_by: StringName, run_seed: int, arrival_lines: DeathLines, catalog: ContentCatalog, locale: String = Habla.locale, swam: bool = false) -> void:
	var entry: Dictionary = _survivor(player_name, peer_id, left_by, catalog)
	if swam and not left_by.is_empty():
		entry["swam"] = true
	if not left_by.is_empty() and arrival_lines != null:
		var pool: StringName = WRECKED if swam else left_by
		var nth: int = 0
		for earlier: Dictionary in entries:
			if not earlier["dead"] and (WRECKED if earlier.get("swam", false) else earlier.get("route_id", &"")) == pool:
				nth += 1
		var line := joke(arrival_lines.pool(pool), run_seed + nth)
		entry["line"] = DeathLines.text(line, locale, false, is_woman(peer_id))
		entry["line_id"] = line.id if line != null else &""
	entries.append(entry)


static func _survivor(player_name: String, peer_id: int, left_by: StringName, catalog: ContentCatalog) -> Dictionary:
	var entry: Dictionary = {
		"name": player_name, "dead": false, "cause": &"", "cause_label": "",
		"line": "", "line_id": &"", "peer": peer_id,
	}
	if not left_by.is_empty():
		entry["route"] = _route_name(left_by, catalog)
		entry["route_id"] = left_by
	return entry


static func _route_name(route_id: StringName, catalog: ContentCatalog) -> String:
	var route := catalog.get_entry(&"routes", route_id) as RouteData
	return Habla.field(route, "name") if route != null else String(route_id)
