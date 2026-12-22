class_name RunSummary
extends RefCounted
## What the run summary shows (endings-progression "Run summary totals" and "Cause of death on
## the run summary"): the totals and one entry per player. Entry keys: `name`, `dead`, `cause`
## (a DeathCause id, empty for a survivor), `cause_label`, `line` (the one-liner), `line_id`,
## `peer` (0 for a removed player), `tip` for a death (what to do next time), with `again` when the run before
## ended the same way for this peer's player (la-misma-piedra), and `route` (its name) and `route_id` only for a survivor who
## left by a route, whose one-liner is that route's (endings-progression "Survivor one-liners"), and
## `swam` only for one of them who came in swimming because what they left on broke (con-los-brazos).
## `nickname` (los-nombretes) is what the run leaves them called, and why.
## Living players come first in peer order, then the removed in removal order.
## It also carries this peer's libreta (la-travesia): see `landed`, `libreta`, `landing`, `ending`.

## The endings that are no landing and still play their scene on the card.
const OFF_LAND_ENDINGS: Array[int] = [DataEnums.Ending.DEVUELTO, DataEnums.Ending.SE_QUEDARON]
## con-los-brazos: the arrival lines of whoever swam in from what broke under them, whatever it was.
const WRECKED: StringName = &"wrecked"

var islands_reached: int = 1
## hasta-donde-llegaste: the furthest mile from Cuba the party got to (-1: not told, as in a summary made by
## hand), and the furthest this install's player had been before it (0: this was the first run).
var mile: int = -1
var best_mile_before: int = 0
var days: int = 1
var length_s: float = 0.0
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
## una-meta-a-tu-alcance: some run of this peer's install has landed, this one included; and whether this
## peer sailed on someone else's boat, whose level the run plays.
var has_landed: bool = false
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
## el-premio-en-la-mano: some were spent on the Recuerdos page since the run ended.
var points_spent: bool = false
var entries: Array[Dictionary] = []
## la-travesia "The story: la libreta", filled by LibretaKeeper.close_run on each peer for itself.
## The party landed at the end of the journey.
var landed: bool = false
## los-que-se-quedan: the party chose to stay with the family on the storm key: no landing and no loss.
var stayed: bool = false
## aunque-se-caiga: the run may go on without this peer's player, who lost its host or left it dead: it is
## counted as it stood, and nothing of it is an ending.
var cut: bool = false
## aunque-se-caiga: the islands of this run paid when it was counted so before, and the rest that count paid
## (Perfil.LOG_PAID); on a run cut short, once it is closed, what the two have paid.
var islands_paid: int = 0
var paid: Dictionary = {}
## la-misma-piedra: what this player's row says, on a run cut short: read once this summary shows.
var unread_lines: PackedStringArray = []
## This peer's libreta so far, one page per island reached: `header` ("Día 2 · Milla 20") and `text`.
var libreta: Array[Dictionary] = []
## After a landing this peer lived through: the line written on land, then the promise's answer
## (a page with an empty header). Empty otherwise.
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
## los-finales: the run's flags when the summary was made (the host's, mirrored to every client:
## coop-networking "Run flags on every peer"), which the ending's lines and roles read.
var flags: Dictionary[StringName, bool] = {}
## las-estampas: each player's look when the summary was made, by peer id: {slot, pinta} (the body's
## look slot and its Pinta). The ending's picture draws the living players in them; drawing only.
var looks: Dictionary[int, Dictionary] = {}


## The summary of `session`'s run, read from its players, their routes and the run seed.
static func collect(session: CoopSession, islands: int, day: int, run_length_s: float, lines: DeathLines, catalog: ContentCatalog, arrival_lines: DeathLines = null) -> RunSummary:
	var made := RunSummary.new()
	made.islands_reached = islands
	made.days = day
	made.length_s = run_length_s
	var run_seed: int = session.world_state["run_seed"] if session.world_state.get("run_seed") is int else 0
	var routes := session.get_node(^"Routes") as IslandRoutes
	var travel := IslandTravel.of(session)
	for peer_id: int in session.peer_ids():
		var body: PlayerBody = session.body(peer_id)
		made.looks[peer_id] = {"slot": body.look_slot, "pinta": body.pinta}
		var meters := body.meters
		var player_name: String = session.player_name(peer_id)
		if meters.dead:
			made._add_dead(player_name, peer_id, DeathCause.of(meters), run_seed, lines, catalog, session.locale)
		else:
			var swam: bool = travel != null and travel.swam_in(peer_id)
			made.add_survivor(player_name, peer_id, routes.route_left_by(peer_id), run_seed, arrival_lines, catalog, session.locale, swam)
	made._give_nicknames(session, run_seed)
	var companions := CompanionKeeper.of(session)
	if companions != null:
		made.set_companions(companions.fates())
	made.flags = session.run_record.flags.duplicate()
	var removed: Array[String] = session.removed_names()
	var causes: Array[StringName] = session.removed_causes()
	for index: int in removed.size():
		var cause: StringName = causes[index] if index < causes.size() else DeathCause.REMOVED
		made._add_dead(removed[index], 0, cause, run_seed, lines, catalog, session.locale)
	return made


## aunque-se-caiga: the run is counted as it stands: whoever is alive is still in it.
func cut_short() -> void:
	cut = true
	for entry: Dictionary in entries:
		if not entry["dead"]:
			entry["cut"] = true
			# At sea when it was cut: the way off's line says they arrived.
			entry["line"] = ""
			entry["line_id"] = &""
			entry.erase("route")
			entry.erase("route_id")


## aunque-se-caiga: `unread` is this same run counted before as it stood, which nobody has read: what it won is
## told here.
func take_in(unread: RunSummary) -> void:
	prizes.append_array(unread.prizes)
	points_earned += unread.points_earned
	if carried.is_empty():
		carried = unread.carried


## el-premio-en-la-mano: what is left in `perfil`'s bank now, some of it spent since the run ended.
func count_points_left(perfil: Perfil) -> void:
	if points_banked == perfil.puntos and points_useful == Puntos.left_to_buy(perfil):
		return
	points_banked = perfil.puntos
	points_full = perfil.puntos >= Puntos.tuning().max_banked
	points_useful = Puntos.left_to_buy(perfil)
	points_spent = true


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


# los-nombretes: `nickname` on each entry, from what each player got up to.
func _give_nicknames(session: CoopSession, run_seed: int) -> void:
	var counted: Array[PackedInt32Array] = []
	for entry: Dictionary in entries:
		counted.append(Fechorias.of(session.body(entry["peer"])).counts)
	var given: PackedStringArray = Nombretes.standard().deal(counted, run_seed, session.locale)
	for index: int in entries.size():
		entries[index]["nickname"] = given[index]


# A death: the cause, its label and the line this cause's next player gets.
func _add_dead(player_name: String, peer_id: int, cause: StringName, run_seed: int, lines: DeathLines, catalog: ContentCatalog, locale: String) -> void:
	var nth: int = 0
	for earlier: Dictionary in entries:
		if earlier["cause"] == cause:
			nth += 1
	var line := lines.line_for(lines.state_of(cause, catalog), run_seed, nth)
	entries.append({
		"name": player_name, "dead": true, "cause": cause,
		"cause_label": DeathCause.label(cause, catalog),
		"line": DeathLines.text(line, locale), "line_id": line.id if line != null else &"",
		"peer": peer_id,
		# que-no-te-pase: the summary says it once, however many died of it.
		"tip": DeathLines.tip_for(cause, run_seed, catalog, locale),
	})


## la-misma-piedra: `peer_id`, this peer's player, reads in their own row what they have not read yet: `read` holds
## the ids of the lines their profile read (the last at the end), and `ended_before` how the run before this one
## ended for them, as the log says it. The tip is the first of their cause they have not read. The one-liner is
## chosen so only for a player alone in the run: with friends the run seed picks it, so every screen shows the
## same one. `sent_back`: a cutter took them home, so whoever is alive did not arrive. Returns the ids of what the
## row says.
func speak_anew(peer_id: int, read: PackedStringArray, ended_before: String, run_seed: int, catalog: ContentCatalog, locale: String = Habla.locale, sent_back: bool = false) -> PackedStringArray:
	var said := PackedStringArray()
	for entry: Dictionary in entries:
		var dead: bool = entry["dead"]
		var about: StringName = entry["cause"] if dead else entry.get("route_id", &"")
		if entry.get("swam", false) and not about.is_empty():
			about = WRECKED
		if peer_id == 0 or entry["peer"] != peer_id or about.is_empty() or (sent_back and not dead):
			continue
		if entries.size() == 1:
			var lines := DeathLines.from_catalog(catalog, DeathLines.CONTENT_ID if dead else DeathLines.SURVIVOR_ID)
			var line := DeathLines.least_read(lines.pool(lines.state_of(about, catalog)), run_seed, read)
			if line != null:
				entry["line"] = DeathLines.text(line, locale)
				entry["line_id"] = line.id
		said.append(String(entry["line_id"]))
		if not dead:
			continue
		if not ended_before.is_empty() and ended_before == entry["cause_label"]:
			entry["again"] = true
		var tip := DeathLines.least_read(DeathLines.tips_of(about, catalog), 0, read)
		if tip != null:
			entry["tip"] = DeathLines.text(tip, locale)
			said.append(String(tip.id))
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
		var line := arrival_lines.line_for(pool, run_seed, nth)
		entry["line"] = DeathLines.text(line, locale)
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
