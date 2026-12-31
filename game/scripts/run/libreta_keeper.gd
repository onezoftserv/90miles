class_name LibretaKeeper
extends Node
## Keeps this peer's libreta through a run (la-travesia "The story: la libreta"). It is a child of
## the run's IslandTravel (which stays when an island's furniture goes) and is local: nothing here is
## sent to another peer and nothing changes the simulation. It shows the promise when the run
## opens, writes and shows one line each time the party reaches an island, writes the landing line
## when the party lands, hands the libreta to the run summary, keeps the run's last line in the
## profile, and stands the note a run before left on the sandbar. Works the same with exactly one
## player offline: it reads only what this peer's game already holds.
## Tests call `arrive`, `land` and `close_run` directly; the game reaches them through
## IslandTravel's `island_loaded` and `journey_landed` and the shell's run end.
## la-ruta-marcada: it follows the island's lookouts and keeps in the libreta the farthest stop a
## top has shown this peer's player (`Libreta.seen_to`), for the libreta page's route.

signal line_written(entry: Dictionary)
## aunque-se-caiga: this guest is in the run and knows which it is.
signal taken_up

const NODE_NAME: StringName = &"Libreta"
const CARD_SCENE: PackedScene = preload("res://scenes/ui/libreta_card.tscn")
## The note a run before left, on the sandbar (island 1), beside the hut note.
const NOTE_NAME: StringName = &"LibretaNote"
## a-la-vista: the last run's note is a page under a stone, as it says (StructureArtData.sign_looks).
const NOTE_LOOK: StringName = &"papel"
const NOTE_OFFSET: Vector2i = Vector2i(2, 0)
const SANDBAR_INDEX: int = 1
## A beached raft under this integrity is badly worn (the launch warning's line).
const WORN_BELOW: float = 50.0
const RAFT_NAME: StringName = &"Raft"
## la-hazana: the note of a feat, by its key.
const FEAT_NOTE: String = "feat_%s"
## letra-fresca: the note of a landing on island number %d for the time number %d.
const BACK_NOTE: String = "de_vuelta_%d_%d"
## lo-prometido-es-deuda: the notes about the guard, one a time.
const CAPTURED_NOTE: String = "captured_%d"
const LANDED_SIGNAL: StringName = &"journey_landed"
const LANDED_FLAG: StringName = &"landed"
## los-que-se-quedan: the travel's word that the party chose to stay.
const STAYED_FLAG: StringName = &"stayed"
## primera-vez: a profile's first this many runs get the "how to play" page after the promise.
const HOW_TO_PLAY_RUNS: int = 2
## primera-vez: the actions the page names, in the order its line takes them.
const HOW_TO_PLAY_ACTIONS: Array[StringName] = [&"run", &"crouch", &"interact", &"use_item", &"attack", &"rest"]
## aunque-se-caiga: a run left with the player alive counts from this island on. A first beach is nothing to look at.
const COUNTS_FROM_ISLAND: int = 2
const MOVE_ACTIONS: Array[StringName] = [&"move_up", &"move_left", &"move_down", &"move_right"]

var travel: IslandTravel
var session: CoopSession
var lines: DeathLines
var perfil: Perfil
## This peer's libreta; made on first use, once the run seed and the player's slot are known.
var libreta: Libreta
## The card on the HUD, or null before `open` and after the HUD goes.
var card: LibretaCard
## aunque-se-caiga: what this same run was worth when its host was lost, while its summary has not been read.
var unread: RunSummary = null
## cada-viaje-su-promesa: what a run gone on with had read before it began, so its card says the promise it opened on
## and not the profile's next one; null for a new run.
var kept_read: Variant = null
var _closed: bool = false
# tu-parte-del-viaje: this peer plays on somebody else's run; the run has begun on this peer's screen; and what
# it held of this player from before has gone back on.
var _guest: bool = false
var _begun: bool = false
var _taken_up: bool = false
# la-pagina-de-hoy: the card has yet to open on the page of a run gone on with.
var _opening: bool = false
# la-cruz: the sign whose note is open, so its visit is written once the note closes.
var _reading: Node = null


## Makes the keeper of `to`'s run. The profile is read from (and later saved to) `profile_path`.
static func attach(to: IslandTravel, profile_path: String = Perfil.DEFAULT_PATH) -> LibretaKeeper:
	var keeper := LibretaKeeper.new()
	keeper.name = NODE_NAME
	keeper.travel = to
	keeper.session = to.session
	keeper.lines = DeathLines.from_catalog(GameState.content, Libreta.CONTENT_ID)
	keeper.perfil = Perfil.load_from(profile_path)
	to.add_child(keeper)
	to.island_loaded.connect(keeper._on_island_loaded)
	if to.has_signal(LANDED_SIGNAL):
		var extra: int = _argument_count(to, LANDED_SIGNAL)
		to.connect(LANDED_SIGNAL, keeper._on_landed.unbind(extra) if extra > 0 else keeper._on_landed)
	keeper._place_note()
	# apuntes: what this peer's player notes down by watching, kept beside the libreta.
	ApuntesKeeper.attach(keeper)
	# el-album: what this peer's player has learned about the creatures, kept between runs.
	AlbumKeeper.attach(keeper)
	# este-lugar: the places told the first time this peer's player comes near them.
	LugaresKeeper.attach(keeper)
	# los-recuerdos: the keepsakes this peer brings, and what it does toward new ones.
	RecuerdosKeeper.attach(keeper)
	# tu-parte-del-viaje: only a guest is told the state of the run. Last, so the island it names is loaded.
	keeper.session.world_state_received.connect(keeper._on_world_state)
	# lo-prometido-es-deuda: what the guard said to this peer's player is written down.
	var capture := keeper.session.get_node_or_null(NodePath(CaptureScene.NODE_NAME)) as CaptureScene
	if capture != null:
		capture.scene_ended.connect(keeper._on_let_go)
	return keeper


# aunque-se-vaya-la-luz: a disk that was full when the profile was last saved may have room by now.
func _exit_tree() -> void:
	if perfil != null and perfil.unsaved:
		perfil.save()


## The keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> LibretaKeeper:
	var keeper_travel := IslandTravel.of(of_session) if of_session != null else null
	if keeper_travel == null:
		return null
	return keeper_travel.get_node_or_null(NodePath(NODE_NAME)) as LibretaKeeper


## The shell's one call at the run's end, before the summary shows: see `close_run`.
static func close(of_session: CoopSession, summary: RunSummary) -> void:
	var keeper := of(of_session)
	if keeper != null:
		keeper.close_run(summary)


## The run's HUD is up: the card goes on it and the promise shows (once this peer's player exists).
func open(hud: Node) -> void:
	_begun = true
	_take_up()
	card = CARD_SCENE.instantiate() as LibretaCard
	hud.add_child(card)
	# One paper note at a time: the card waits under a sign note opened by the player (LibretaCard.held).
	var note := hud.get(&"sign_note") as SignNote
	if note != null:
		# la-cruz: a cross read by the player writes its line once its note is put away.
		note.opened.connect(_on_note_opened.bind(note))
		# letra-fresca: a sign with more than one thing to say says what this peer's player has not read.
		note.opening.connect(Letreros.read.bind(session))
		note.closed.connect(_on_note_closed)
	if _local_body() != null:
		_open_book()
	else:
		session.player_spawned.connect(_on_player_spawned)


## la-pagina-de-hoy: what this peer had of the run before is back on it (a kept run, or a guest who comes
## back): the card opens on the last page written, once the island they are on has its own, and not on the
## promise again. A run left before any page was written still opens on the promise.
func go_on() -> void:
	_opening = true
	if card != null and is_instance_valid(card):
		card.clear()
		_open_again.call_deferred()


func _open_again() -> void:
	if _opening and _local_body() != null:
		_open_book()


## The libreta, made on first use from the run seed and this peer's player slot.
func book() -> Libreta:
	if libreta == null:
		var body := _local_body()
		libreta = Libreta.open(travel.run_seed(), body.look_slot if body != null else 0, lines)
		# te-conozco: what the runs before read is not read again while the pool has others.
		if perfil != null:
			libreta.read_before = perfil.read_lines.duplicate()
			# letra-fresca: the run before ended with this player on land: the first page has something to add.
			if not perfil.run_log.is_empty() and perfil.run_log[0]["landed"] and perfil.run_log[0]["end"] == "":
				libreta.landings_before = perfil.landings_seen()
		if kept_read is PackedStringArray:
			libreta.read_before = (kept_read as PackedStringArray).duplicate()
	return libreta


## The party is on an island: its line is written and shown, unless the island already has one
## (a restart after a capture), it is island 1, or this peer's player is dead. Returns the entry
## written, or an empty Dictionary.
func arrive() -> Dictionary:
	if _local_dead():
		return {}
	var entry: Dictionary = book().write_arrival(travel.history.current_index(), _day(), _facts())
	if entry.is_empty():
		return entry
	if not _opening:
		_show(entry)
	line_written.emit(entry)
	return entry


## first-voices: an extra line about someone met on this island (`key` names who), written once a
## run, shown and kept like an island's line; nothing while this peer's player is dead. Returns
## the entry written, or an empty Dictionary. lo-que-acaba-de-pasar: `aside`, it is one more of several alike and
## stays out of the book at the end.
func note(key: StringName, line: DialogueLineData, aside: bool = false) -> Dictionary:
	if _local_dead():
		return {}
	var entry: Dictionary = book().write_note(key, travel.history.current_index(), _day(), line, _sea_progress(), aside)
	if entry.is_empty():
		return entry
	if not _opening:
		_show(entry)
	line_written.emit(entry)
	return entry


## letra-fresca (libreta "Back on the same cay", "Let go by the coast guard"): what the landing on the island the
## party is on has to say beside its own line, as a note: that the coast guard set the party down on it, letting
## it go, or that this is not the first time here. Returns the entry written, or an empty Dictionary.
func note_landing() -> Dictionary:
	var stays: Array[IslandHistory.Entry] = travel.history.entries
	var here: IslandHistory.Entry = stays.back() if not stays.is_empty() else null
	if here == null or here.off_graph or here.index < Libreta.FIRST_STOP:
		return {}
	# A capture that goes on and not back: they heard the plea, the favour or Marisol, and let the party go.
	if session.run_record.has_flag(CaptureScene.ACTA_FLAG) and stays.size() > 1 and stays[-2].index < here.index:
		return _note_from(Libreta.LET_GO, Libreta.LET_GO)
	# The only way back to a cay is a capture's: it sends the party to the island before, and the raft brings it
	# here again. So every way of the pool may speak of the coast guard.
	var visits: int = stays.filter(func(stay: IslandHistory.Entry) -> bool:
		return not stay.off_graph and stay.index == here.index and stay.layout_id == here.layout_id).size()
	return _note_from(StringName(BACK_NOTE % [here.index, visits]), Libreta.BACK_AGAIN) if visits > 1 else {}


# The note `key` in the way of `pool` this peer's player has not read.
func _note_from(key: StringName, pool: StringName) -> Dictionary:
	var ways: Array[DialogueLineData] = book().lines.pool(pool)
	var ids: Array[StringName] = []
	for line: DialogueLineData in ways:
		ids.append(line.id)
	return note_fresh(key, ids, func(at: int) -> DialogueLineData: return ways[at])


## lo-que-acaba-de-pasar: whoever was pulled out of the sea on the way gets off here, and the libreta says where
## they went: for each encounter this crossing helped that has a note, once a run. Not when the raft broke up, or
## the cutter took it: nobody got off anything.
func note_helped() -> void:
	for result: CrossingResult in travel.landed_results:
		if result.broken or result.caught:
			continue
		for piece: StringName in result.helped:
			var met := EncounterTuning.of(CrossingTuning.standard(), piece)
			var ways: PackedStringArray = met.landed_note if met != null else PackedStringArray()
			var ids: Array[StringName] = []
			for way: int in LineWays.count(ways):
				ids.append(StringName("helped_%s_%d" % [piece, way + 1]))
			note_fresh(StringName("helped_%s" % piece), ids, func(way: int) -> DialogueLineData:
				var line := DialogueLineData.new()
				line.id = ids[way]
				line.text_es = LineWays.way(ways, way, "es")
				line.text_en = LineWays.way(ways, way, "en")
				return line)


## la-hazana: the party did the feat `key`: its line, once a run, otra-vez-en-la-libreta: in the words
## this peer's player has not read, in this run or an earlier one.
func feat(key: StringName) -> void:
	var ids: Array[StringName] = []
	for way: int in FeatLines.standard().ways(key):
		ids.append(FeatLines.standard().line_for(key, way).id)
	note_fresh(StringName(FEAT_NOTE % key), ids, func(way: int) -> DialogueLineData: return FeatLines.standard().line_for(key, way))


## otra-vez-en-la-libreta: the note `key` in one of several ways, whose ids are `ids` and whose lines
## `line_of` gives by place: the first this peer's player has not read, looking from `from` on, else the
## one read longest ago. What is written is remembered with the run. Returns what `note` does.
func note_fresh(key: StringName, ids: Array[StringName], line_of: Callable, from: int = 0) -> Dictionary:
	if ids.is_empty():
		return {}
	var at: int = OtrosOjos.next_of(session, ids, from)
	var entry: Dictionary = note(key, line_of.call(at) as DialogueLineData)
	if not entry.is_empty():
		OtrosOjos.keep(session, ids[at])
	return entry


# lo-prometido-es-deuda: the guard caught the party, talked and let it go. The page lasts longer than the fade to the
# island they are taken to, whose own line, if it has one to write, comes after.
func _on_let_go() -> void:
	var scene := CaptureScene.of(session)
	# que-cuadre: the lieutenant's scene is the whole party's, but whoever Rodríguez had caught ashore was not on her deck.
	var americans: bool = scene != null and scene.backdrop == CaptureScene.Backdrop.AMERICAN_CUTTER \
			and CaptureScene.caught_at_sea(session, session.multiplayer.get_unique_id())
	var pool: Array[DialogueLineData] = lines.pool(Libreta.CAPTURED_US if americans else Libreta.CAPTURED)
	var ids: Array[StringName] = []
	for line: DialogueLineData in pool:
		ids.append(line.id)
	var time: int = 1
	while book().has_note(StringName(CAPTURED_NOTE % time)):
		time += 1
	note_fresh(StringName(CAPTURED_NOTE % time), ids, func(at: int) -> DialogueLineData: return pool[at])


# How much of this peer's crossing has gone by, as the HUD's miles count it; negative ashore.
func _sea_progress() -> float:
	var hud: Node = card.get_parent() if is_instance_valid(card) else null
	return float(hud.call(&"journey_progress")) if hud != null and hud.has_method(&"journey_progress") else -1.0


## The party landed at the end of the journey: the line on land is written (once), unless this
## peer's player is dead. Returns its entry, or an empty Dictionary.
func land() -> Dictionary:
	if _local_dead():
		return {}
	return book().write_landing(_day())


## Whether the party has landed, as IslandTravel says or as this libreta wrote.
func party_landed() -> bool:
	return travel.get(LANDED_FLAG) == true or (libreta != null and libreta.landed())


## tu-parte-del-viaje: a guest's part of the run goes in their profile, so it is theirs if they come back into
## it: as each island is reached, and when they leave the run or lose it. Nothing for solo, the host, a lobby
## or a run already closed. se-acabo-pa-todos: a run its host gave up leaves none.
func put_aside() -> void:
	if not _guest or not _taken_up or _closed or perfil == null:
		return
	# que-viaje-es: a run that does not count leaves where it is the part of another run, which may still be gone back to.
	if RunKind.counts(session) or perfil.guest_run.is_empty() or GuestBook.fits(travel, perfil.guest_run):
		perfil.guest_run = GuestBook.take(travel) if not session.called_off else {}
	give_up()


## el-cuerpo-no-se-repite: the run is given up, or left for later. Nothing of it counts yet, but what was read in it
## was read, so the next one goes on from there.
func give_up() -> void:
	if _closed or perfil == null:
		return
	var recuerdos := RecuerdosKeeper.of(session)
	if recuerdos != null:
		recuerdos.keep_words()
	# que-viaje-es: a run that does not count is never closed as it stood, so its pages are kept here.
	if not RunKind.counts(session) and libreta != null:
		perfil.keep_read(libreta.read_ids())
	perfil.save()


func _on_world_state(_state: Dictionary) -> void:
	_guest = true
	_take_up()


# The guest is in the run and knows which it is: what they had of it before goes back on, once.
func _take_up() -> void:
	if not _guest or not _begun or _taken_up or travel.run_seed() == 0:
		return
	_taken_up = true
	if perfil != null and GuestBook.fits(travel, perfil.guest_run):
		GuestBook.put(travel, perfil.guest_run)
		go_on()
		arrive()
	# aunque-se-caiga: only the host knows whose body this is.
	if perfil != null and session.world_state.get(CoopSession.OWN_BODY_KEY, 0) == 0:
		perfil.forget_counted_body(RunKind.run_id(session))
	taken_up.emit()


## irse-tambien-cuenta: whether the run would count for this peer's player if they left it now.
func counts_now() -> bool:
	return not _closed and RunKind.counts(session) and _local_body() != null and (travel.islands_reached >= COUNTS_FROM_ISLAND or _local_dead())


## The run is over: `summary` gets the libreta (its lines so far; after a landing also the line on
## land and the promise's answer, and whether the ending card plays for this peer), and the run's
## last line goes to the profile for the next run's sandbar. A second call changes nothing.
func close_run(summary: RunSummary) -> void:
	if _closed:
		return
	_closed = true
	# que-viaje-es: a run that does not count writes the words and nothing else.
	var counts: bool = RunKind.counts(session)
	summary.counted = counts
	var counted: Dictionary = {}
	if counts:
		perfil.run_key = RunKind.run_id(session)
		# aunque-se-caiga: a run counted as it stood and closed again now is one run.
		counted = perfil.recount_cut_run()
	summary.paid = counted.get(Perfil.LOG_PAID, {})
	# An entry written before the points were: all its islands.
	summary.points_paid = summary.paid.get(Perfil.PAID_POINTS, counted.get("islands", 0) * Puntos.tuning().points_per_island)
	if not summary.cut and GuestBook.fits(travel, perfil.guest_run):
		perfil.guest_run = {}
	if card != null and is_instance_valid(card):
		card.clear()
	var locale: String = CoopSession.locale_of(session)
	summary.landed = party_landed()
	summary.stayed = travel.get(STAYED_FLAG) == true
	if summary.landed:
		land()
		# el-recomendado: a run that landed opens the hard background on this install, for good.
		if counts and perfil.keep_win():
			summary.prizes.append_array(_opened_backgrounds())
	var kept: Libreta = book()
	# lo-prometido-es-deuda: whoever did not come out of it reads first what they left promised. a-las-claras: so does
	# everybody in a run that was given up; any other run cut short may still go on.
	if (not summary.goes_on()) if summary.cut else _local_dead():
		var owed: Dictionary = kept.promise_owed(locale)
		if not owed.is_empty():
			summary.libreta.append(owed)
	for entry: Dictionary in kept.entries:
		if not entry.get("aside", false):
			summary.libreta.append(_page(entry, locale))
	if kept.landed():
		summary.ending = true
		# otra-vez-de-este-lado: this landing is not counted yet.
		var again := Libreta.landed_again(kept.lines, perfil.landings_seen() + 1)
		if again != null:
			summary.again.append({"header": "", "text": DeathLines.text(again, locale)})
		summary.landing.append(_page(kept.landing, locale))
		var answer := kept.promise_kept()
		if answer != null:
			summary.landing.append({"header": Libreta.KEPT_EN if locale.begins_with("en") else Libreta.KEPT_ES, "text": DeathLines.text(answer, locale)})
	# la-misma-piedra, ese-ya-me-lo-se: what the summary says is remembered with the libreta's lines.
	var before: Dictionary = perfil.run_log[0] if not perfil.run_log.is_empty() else {}
	var ended_before: String = before.get("end", "")
	# lo-prometido-es-deuda: a run a cutter ended has its ending's name.
	if ended_before.is_empty() and before.get("ending", "") == String(EndingScene.IDS[DataEnums.Ending.DEVUELTO]):
		ended_before = DeathLines.RETURNED
	var said: PackedStringArray = summary.speak_anew(_own_peer(), perfil.read_lines, ended_before, GameState.content, locale, travel.devuelto)
	# Nobody may ever see the summary of a run cut short: its row is read when it shows (GameShell).
	if summary.cut:
		summary.unread_lines = said
		said = PackedStringArray()
	# cada-viaje-su-promesa: and the promise it opened on.
	var opened_on: DialogueLineData = kept.promise()
	if opened_on != null:
		said.append(String(opened_on.id))
	perfil.keep_read(kept.read_ids() + said)
	var last: Dictionary = kept.last_told()
	if counts and not last.is_empty():
		perfil.keep_line(last["es"], last["en"])
	if counts:
		# hasta-donde-llegaste: how far it got, against the best run before it.
		summary.best_mile_before = perfil.keep_mile(summary.mile)
		if not summary.paid.is_empty() and summary.best_mile_before == counted.get("mile", -1):
			summary.best_mile_before = summary.paid[Perfil.PAID_BEST]
		# la-experiencia: the run is counted in this peer's profile and the world's level moves.
		summary.experiencia_before = perfil.experiencia_level
		summary.experiencia_after = perfil.keep_run(summary.landed, summary.islands_reached, summary.stayed or summary.cut)
	summary.landings = perfil.landings
	summary.nth_landing = perfil.landings_seen()
	# el-premio-en-la-mano: the album first, so a creature killed this run opens its keepsake tonight.
	var album := AlbumKeeper.of(session)
	if album != null:
		album.close_run(summary)
	var recuerdos := RecuerdosKeeper.of(session)
	if recuerdos != null:
		recuerdos.close_run(summary)
	if not counts:
		perfil.save()
	if unread != null:
		summary.take_in(unread)
		unread = null


# lo-ganado: the backgrounds a first landing opens.
static func _opened_backgrounds() -> Array[RunPrize]:
	var opened: Array[RunPrize] = []
	for id: StringName in GameState.content.list_ids(&"backgrounds"):
		var data := GameState.content.get_entry(&"backgrounds", id) as BackgroundData
		if data != null and data.needs_win:
			opened.append(RunPrize.oficio(data))
	return opened


## The sandbar note's sign, or null when this island has none.
func left_note() -> IslandSign:
	return session.get_node_or_null(NodePath(NOTE_NAME)) as IslandSign


func _on_island_loaded(_loaded: SandbarIsland) -> void:
	_place_note()
	# aunque-se-caiga: a guest coming back has this island's line in what they kept, which goes on in a moment
	# (`_take_up`), and there it says it is read.
	if _taken_up or perfil == null or session.multiplayer.is_server() or not GuestBook.fits(travel, perfil.guest_run):
		arrive()
	# letra-fresca: a guest who has only just come in did not land here with the others.
	if _taken_up or session.multiplayer.is_server():
		note_landing()
		note_helped()
	_follow_lookouts()
	put_aside.call_deferred()


## la-ruta-marcada: the last stop the top of a lookout of `vantage` shows from island `index`: every
## stop left from the lighthouse's, the next from a lesser one; `index` itself (nothing new) from none.
static func seen_from(vantage: PoiData.Vantage, index: int) -> int:
	match vantage:
		PoiData.Vantage.ALL_CHAIN_ISLANDS:
			return maxi(Journey.island_count(), index)
		PoiData.Vantage.NEXT_ISLAND:
			return mini(index + 1, maxi(Journey.island_count(), index))
	return index


# la-ruta-marcada: follows every lookout the island stands (it stands them before it is loaded), as the
# HUD's journey words do, so what a top shows this peer's player is kept in the libreta.
func _follow_lookouts() -> void:
	if session == null or not is_instance_valid(session):
		return
	for child: Node in session.get_children():
		var lookout := child as Lookout
		if lookout != null and not lookout.looked_out.is_connected(_on_looked_out):
			lookout.looked_out.connect(_on_looked_out.bind(lookout))


# la-ruta-marcada: a player reached the top of `lookout`: this peer's player, standing on the island
# (the players the HUD tells what the top shows), now knows the stops it shows, for the run.
func _on_looked_out(_by_peer: int, _found: PackedStringArray, lookout: Lookout) -> void:
	if not is_instance_valid(lookout) or session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return
	if session.off_island(session.multiplayer.get_unique_id()):
		return
	book().see_ahead(seen_from(lookout.vantage, travel.history.current_index()))


func _on_landed() -> void:
	land()


func _on_note_opened(note: SignNote) -> void:
	_reading = note.sign_node if is_instance_valid(note) else null


# la-cruz: the note the player was reading closed; a cross's visit goes in the libreta (and shows).
func _on_note_closed() -> void:
	var read: Node = _reading
	_reading = null
	var entry: Dictionary = AnimoPlaces.visited(self, read)
	if not entry.is_empty():
		_show(entry)
		line_written.emit(entry)


func _on_player_spawned(peer_id: int, _body: PlayerBody) -> void:
	if peer_id == session.multiplayer.get_unique_id():
		session.player_spawned.disconnect(_on_player_spawned)
		_open_book()


# The first page of this peer's run, or the last one written of a run gone on with.
func _open_book() -> void:
	var body := _local_body()
	if not body.meters.died.is_connected(_on_own_death):
		body.meters.died.connect(_on_own_death)
	var last: Dictionary = book().last_entry() if _opening else {}
	_opening = false
	_show(last if not last.is_empty() else book().promise_entry())
	if last.is_empty() and not book().after_landing_entry().is_empty():
		_show(book().after_landing_entry())
	_show_how_to_play()


# al-caido-lo-suyo: a page that waited while they lay on the ground opened as they died ("I'm back. That's good
# manners"). It stays written in the libreta.
func _on_own_death() -> void:
	if card != null and is_instance_valid(card):
		card.clear()


# primera-vez (first-time player review, 2026-12-12): nothing on screen said how to move, hide or
# pick things up; only the title's Controls page did. On this peer's first runs the card's next page
# names the bound keys (the gamepad's when one is plugged in). It waits its turn behind the promise
# and stays its whole reading time (la-primera-pagina: the first sign read threw away the only page with
# the keys). It sits low (lo-de-la-mano): the first minute is when the balsero talks, and at the top it
# covered the bubble over their head.
func _show_how_to_play() -> void:
	if card == null or not is_instance_valid(card) or perfil == null or perfil.runs >= HOW_TO_PLAY_RUNS:
		return
	var text := HudText.load_default()
	var worded: Callable = func() -> String: return how_to_play_text(text, CoopSession.locale_of(session), InputLabels.current)
	var headed: Callable = func() -> String: return text.line(&"controls_header", CoopSession.locale_of(session))
	card.show_page(headed.call() as String, worded.call() as String, -1.0, true, true, worded, headed)


## primera-vez: the "how to play" line with `device`'s keys filled in; walking names the four move
## keys run together ("[W][A][S][D]"), or one name when they share it (a stick). con-ojos-frescos: between brackets,
## so each is drawn as the key it is, as on every sign of the run. On a phone's glass nothing is pressed to run: the
## thumb goes past the ring.
static func how_to_play_text(text: HudText, locale: String, device: InputLabels.Device) -> String:
	var move: PackedStringArray = []
	for action: StringName in MOVE_ACTIONS:
		var label: String = InputLabels.label_for(action, device, text, locale)
		if not label.is_empty() and not move.has(label):
			move.append(label)
	var keys: Array = ["".join(Array(move).map(func(key: String) -> String: return "[%s]" % key)) if move.size() == 4 and move[0].length() == 1 else "[%s]" % "/".join(move)]
	var on_glass: bool = TouchNames.glass()
	for action: StringName in HOW_TO_PLAY_ACTIONS:
		if not (on_glass and action == &"run"):
			keys.append(InputLabels.label_for(action, device, text, locale))
	# al-alcance-del-dedo: a phone is set to "one press" from its first launch, and there letting go stops nothing.
	var page: StringName = &"controls_page"
	if on_glass:
		page = &"controls_page_touch_once" if PlayerInput.one_press else &"controls_page_touch"
	return text.line(page, locale) % keys


func _show(entry: Dictionary) -> void:
	if card == null or not is_instance_valid(card):
		return
	var worded: Callable = func() -> String: return Libreta.text(entry, CoopSession.locale_of(session))
	var headed: Callable = func() -> String: return Libreta.header(entry, CoopSession.locale_of(session))
	card.show_page(headed.call() as String, worded.call() as String, -1.0, false, false, worded, headed)


static func _page(entry: Dictionary, locale: String) -> Dictionary:
	return {"header": Libreta.header(entry, locale), "text": Libreta.text(entry, locale)}


# On the sandbar, two cells east of the hut note: a sign with the line the last run left (this
# peer's profile; the default line before any run). It goes with the island's furniture.
func _place_note() -> void:
	# la-cruz: the cross a run before left stands on its island (the host's profile; AnimoPlaces).
	var places := AnimoPlaces.of(session)
	if places != null:
		places.place_remembered(perfil)
	if travel.history.current_index() != SANDBAR_INDEX or left_note() != null:
		return
	var island: SandbarIsland = travel.island
	if island == null:
		return
	var hut: Vector2i = _hut_sign(island)
	if hut.x < 0:
		return
	var cell: Vector2i = hut + NOTE_OFFSET
	if island.built.terrain.terrain_at(cell) != DataEnums.Terrain.BEACH:
		return
	var marker := IslandSign.new()
	marker.name = NOTE_NAME
	marker.position = IslandLayout.cell_center(cell)
	marker.line_es = Libreta.left_note(lines, "es", perfil.last_line_es, perfil.last_line_en)
	marker.line_en = Libreta.left_note(lines, "en", perfil.last_line_es, perfil.last_line_en)
	marker.look = NOTE_LOOK
	session.add_child(marker)


# la-nota-del-otro: the cell of the hut's own note: the layout's first sign, which its dressing's come after.
# The built island lists them as the map is read, so on a dressed one another may come first.
static func _hut_sign(island: SandbarIsland) -> Vector2i:
	if not island.layout.signs.is_empty():
		for entry: Dictionary in island.built.signs:
			if (entry["sign"] as IslandSignData).glyph == island.layout.signs[0].glyph:
				return entry["cell"]
	return Vector2i(-1, -1)


# What this peer holds on arrival: teammates dead so far, a raft that broke up, a badly worn beached one, the night.
func _facts() -> Dictionary:
	var local: int = session.multiplayer.get_unique_id()
	var deaths: int = 0
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if peer_id != local and body != null and body.meters.dead:
			deaths += 1
	for cause: StringName in session.removed_causes():
		if cause != DeathCause.REMOVED:
			deaths += 1
	var raft := session.get_node_or_null(NodePath(RAFT_NAME)) as Raft
	return {
		"deaths": deaths,
		"isle": LoVisto.key_of(travel.island.layout) if travel.island != null else "",
		"wrecked": travel.came_in_pieces,
		"worn": raft != null and raft.integrity < WORN_BELOW,
		"night": WeatherManager.phase() == DataEnums.DayPhase.NIGHT,
	}


func _day() -> int:
	return WeatherManager.sky.clock.day


func _local_body() -> PlayerBody:
	# aunque-se-caiga: a guest who has lost the host has no peer id to ask by.
	var recuerdos := RecuerdosKeeper.of(session)
	if recuerdos != null and recuerdos.own_body() != null:
		return recuerdos.own_body()
	return session.body(session.multiplayer.get_unique_id())


# The peer id this peer's player is listed under in the summary, 0 for none.
func _own_peer() -> int:
	var body := _local_body()
	return session.peer_of(body) if body != null else 0


func _local_dead() -> bool:
	var body := _local_body()
	return body != null and body.meters.dead


static func _argument_count(of_object: Object, signal_name: StringName) -> int:
	for info: Dictionary in of_object.get_signal_list():
		if info["name"] == signal_name:
			return (info["args"] as Array).size()
	return 0
