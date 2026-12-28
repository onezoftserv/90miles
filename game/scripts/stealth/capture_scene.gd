class_name CaptureScene
extends Node
## guardacostas-capture design.md §2, §7 and §9: the session's capture keeper and the runner of
## `la_captura`. A child named CaptureScene of every CoopSession (added in its _ready, kept across a
## travel), so its RPCs reach the same node on every peer.
## - Host: after every capture, death, removal, drop and downed change it asks CaptureRules whether the
##   whole party is caught. If so, CaptureOutcome routes it: on an island (or a crossing that is not
##   the final one) the scene plays; in the final crossing the run ends with `devuelto` instead, which
##   this change only signals (`run_devuelto`).
## - Host: a squad that rows out with captives while someone is free takes them (CaptureRules.take).
## - The scene: every player is held out of play. The host resolves the scene's states (open, act,
##   plea, outcome) from the DialogueData, each state's highest-priority entry whose conditions hold
##   for the scene's party, sends every line to every peer in order, holds each `hold_s` (art-guardacostas
##   D12: 1 s plus 1 s per 15 characters, never less than its reveal at 40 chars/s plus 2 s), then frees
##   the party, stands a downed player at 30 health and applies the outcome's effects (the flags, the
##   fire sources, the release or the restart).
## - Host (art-guardacostas D13): around the outcome's effects it records what each player lost, item
##   by item kind in slot order, and sends each peer its own list (`show_confiscated`); a release, which
##   takes nothing, sends nothing.
## - otra-planilla: entries of one state with the same priority and the same conditions are ways to say the
##   same; the host plays the one its player has not heard, in this run or an earlier one, else the one heard
##   longest ago, so every peer reads the same scene.
## - Every peer: `current_*` hold the line the scene panel draws; a joiner is sent it on arrival.
## - te-llevan-preso: on an island whoever the scene takes out of play stays in the picture (IslandArrival.keep_in_sight),
##   led to the dinghy and rowed to the launch behind the bars, until the party lands somewhere. So does a friend the
##   squad rows away, in its boat, until that is at the launch.

## Host: a whole-party capture in the final crossing (el-estrecho: the island keeper answers it).
signal run_devuelto
## Every peer (el-estrecho): the host ended the run as `devuelto`.
signal devuelto_reached
## Every peer: the scene began (everyone is out of play) or ended.
signal scene_started
signal scene_ended
## Every peer: a new line is current.
signal line_changed
## Every peer (art-guardacostas D13): the host says what this peer's own player lost to the outcome.
signal confiscation_shown(ids: PackedStringArray)
## Every peer (el-acta "A second capture on one visit"): the outcome sends the party nowhere; the island
## keeper sets every living player down on the island's landing cells.
signal released_here

## en-alta-mar: what the scene stands before: the island (its patrol boat framed), or the open sea with
## the cutter that rammed the vessel.
enum Backdrop { ISLAND, CUBAN_CUTTER, AMERICAN_CUTTER }

const NODE_NAME: StringName = &"CaptureScene"
## el-acta: the run flag the host keeps while the party is on an island visit a whole-party capture
## began (a restart or a release) and no crossing has ended since: `la_captura` reads it to set the
## party down where it was caught instead of sending it back again.
const ACTA_FLAG: StringName = &"ya_hay_acta"
## gente-con-memoria: the run flag the host keeps while the last whole-party capture was a cutter's at sea: the
## party that left the first cay has a cay to go back to, the one caught on it does not.
const SEA_FLAG: StringName = &"captura_en_el_mar"
## que-cuadre: ... while part of that party was on no crossing when the cutter rammed the rest.
const APART_FLAG: StringName = &"captura_por_separado"
const DEFAULT_SCENE_ID: StringName = &"beat_la_captura"
const REVEAL_CHARS_PER_S: float = 40.0
const LINE_HOLD_S: float = 2.0
## art-guardacostas D12: a line stays at least 1 s plus 1 s per READ_CHARS_PER_S characters.
const READ_BASE_S: float = 1.0
const READ_CHARS_PER_S: float = 15.0
## The most item ids a confiscation report keeps.
const MAX_CONFISCATED: int = 16
## The speaker id of a line a player says (the plea).
const PLAYER_SPEAKER: StringName = &"player"
const START_STATE: StringName = &"open"
## por-que-vinieron: the state after which the act states how the party was found: the state
## `found_<cause>` of the scene, when it has one.
const ACT_STATE: StringName = &"act"
const FOUND_PREFIX: String = "found_"
## A sanity bound on a host message.
const MAX_LINES: int = 64

## Every peer: true while the scene plays (from the host's begin and end calls).
var playing: bool = false
## Every peer: the current line: its serial (1 for the first), the dialogue file, the line's id, its
## speaker id and, for a player's line, the speaking peer.
var current_serial: int = 0
var current_scene_id: StringName = &""
var current_line_id: StringName = &""
var current_speaker_id: StringName = &""
var current_speaker_peer: int = 0
## en-alta-mar: every peer: the scene's Backdrop, from the host's begin call.
var backdrop: int = Backdrop.ISLAND
## This peer's own player's losses to the last outcome, as the host reported them (art-guardacostas D13).
var confiscated: PackedStringArray = []
## Host: every player's losses to the last outcome, by peer (art-guardacostas D13).
var last_report: Dictionary[int, PackedStringArray] = {}
## Host: the final-crossing seam, `func() -> bool` (el-estrecho: IslandTravel.caught_on_final).
var in_final_crossing: Callable = Callable()
## Host (el-trato D8): whether an island follows the one the party is on, `func() -> bool` (IslandTravel:
## it names a next island). Unset reads true. An outcome that sends the party on with no island ahead
## sets it down where it was caught instead.
var has_next_island: Callable = Callable()
## otra-planilla: `(line id) -> int`, how lately this peer's player heard a line, 0 for never (RecuerdosKeeper, which
## keeps it with the run: a scene can not name it, as CoopSession loads this one). Unset, the body's row is asked.
var heard_place: Callable = Callable()
## Every peer (el-estrecho): the run ended as `devuelto`; nothing more is checked or held.
var returned: bool = false

var _session: CoopSession = null
var _scene_id: StringName = DEFAULT_SCENE_ID
var _next_backdrop: int = Backdrop.ISLAND
# por-que-vinieron: what brought the boat of the last capture (a PatrolData.ALERT_CAUSES id), or none.
var _brought_by: StringName = &""
var _lines: Array[Dictionary] = []
var _index: int = -1
var _left_s: float = 0.0
var _outcome: DialogueStateData = null
var _party: Array[PlayerBody] = []
var _check_queued: bool = false


## The keeper of the session `node` belongs to, or null.
static func of(node: Node) -> CaptureScene:
	var session := CoopSession.of(node)
	if session == null:
		return null
	return session.get_node_or_null(NodePath(NODE_NAME)) as CaptureScene


func _ready() -> void:
	_session = CoopSession.of(self)
	if _session == null:
		return
	_session.player_spawned.connect(_watch_body)
	_session.removal_recorded.connect(func(_peer: int, _name: String) -> void: queue_check())
	_session.player_disconnected.connect(func(_peer: int) -> void: queue_check())
	_session.join_state_sent.connect(_tell_joiner)


## hasta-la-lancha: whether it plays before the island, with the launch that made the capture in the picture.
func plays_ashore() -> bool:
	return playing and backdrop == Backdrop.ISLAND


## Whether the island's travel must wait: the scene plays, or (on the host) the whole party is caught
## and the scene is about to begin. IslandTravel.check asks first.
func holds_travel() -> bool:
	if playing:
		return true
	if returned:
		return false
	if not _is_host():
		return false
	if CaptureRules.is_whole_party(CaptureRules.members_of(_session)):
		queue_check()
		return true
	return false


## Host: check for a whole-party capture after this frame (never from inside the signal that asked).
func queue_check() -> void:
	if not _is_host() or _check_queued:
		return
	_check_queued = true
	_check.call_deferred()


## Host, from a patrol boat: `body` was captured by `boat` (its squad or a haul).
func on_captured(body: PlayerBody, boat: Creature) -> void:
	_mark_caught()
	if boat != null and boat.data != null and boat.data.patrol != null and not boat.data.patrol.capture_dialogue_id.is_empty():
		_scene_id = boat.data.patrol.capture_dialogue_id
	if boat != null and boat.brain is PatrolRoute:
		_brought_by = (boat.brain as PatrolRoute).brought_by
	queue_check()


## Host (la-avioneta), from a crossing's cutter (whose boat no island alert brought): the next whole-party capture plays `scene_id` (empty:
## `la_captura`), en-alta-mar: before `at` (a Backdrop).
func play_next(scene_id: StringName, at: Backdrop = Backdrop.ISLAND) -> void:
	_next_backdrop = at
	_brought_by = &""
	_scene_id = scene_id if not scene_id.is_empty() else DEFAULT_SCENE_ID


## Host, from a patrol boat: its squad rowed out (or the boat left sight) with `captives`, whose secret
## items go on `landing_px` (session coordinates). While someone is free they are taken; otherwise the
## whole-party capture plays with them.
func on_rowed_out(captives: Array[PlayerBody], landing_px: Vector2) -> void:
	if not _is_host() or playing:
		return
	# A ram at sea takes its riders with no `on_captured`.
	if not captives.is_empty():
		_mark_caught()
	var members := CaptureRules.members_of(_session)
	if CaptureRules.taken_on_leaving(captives.size(), members) > 0:
		for body: PlayerBody in captives:
			if is_instance_valid(body) and body.captive:
				var bag: Dictionary[StringName, int] = body.inventory.totals()
				var in_boat: bool = BoatRider.sits(body)
				CaptureRules.take(_session, body, landing_px)
				if in_boat:
					IslandArrival.keep_in_sight(body)
				take_out_of_play.rpc(_session.peer_of(body))
				_session.bag_taken.emit(_session.peer_of(body), bag)
	_session.capture_state_changed.emit()
	queue_check()


## que-cuadre: whether `peer_id`, in a party a cutter caught whole, was aboard what it rammed: whoever was tied up,
## down or rowed away on the island comes to the same scene by another road.
static func caught_at_sea(session: CoopSession, peer_id: int) -> bool:
	var body := session.body(peer_id)
	return body != null and session.has_left(peer_id) and not body.taken


# Host (lo-vivido-cuenta): the run remembers that the coast guard took somebody, freed later or not.
func _mark_caught() -> void:
	if _session != null and _is_host():
		_session.run_record.set_flag(RunRecord.CAUGHT_FLAG)


func _check() -> void:
	_check_queued = false
	if not _is_host() or playing or returned or not is_inside_tree():
		return
	if not CaptureRules.is_whole_party(CaptureRules.members_of(_session)):
		return
	_mark_caught()
	var final: bool = in_final_crossing.is_valid() and in_final_crossing.call()
	match CaptureOutcome.resolve(final):
		CaptureOutcome.Route.DEVUELTO:
			# Emitted first, so a listener that answers it (the island keeper) ends the run once.
			run_devuelto.emit()
		CaptureOutcome.Route.SCENE:
			_begin()


# --- the scene (host) ------------------------------------------------------------------------------

func _begin() -> void:
	_party = _scene_party()
	var scene := GameState.content.get_entry(&"dialogue", _scene_id) as DialogueData
	if scene == null or _party.is_empty():
		return
	if _next_backdrop == Backdrop.ISLAND:
		_session.run_record.clear_flag(SEA_FLAG)
	else:
		_session.run_record.set_flag(SEA_FLAG)
	if _next_backdrop != Backdrop.ISLAND and _party.any(func(body: PlayerBody) -> bool: return not caught_at_sea(_session, _session.peer_of(body))):
		_session.run_record.set_flag(APART_FLAG)
	else:
		_session.run_record.clear_flag(APART_FLAG)
	_lines = _resolve(scene)
	_index = -1
	begin_scene.rpc(_next_backdrop)
	_next_line()


## Host: skip the current line (in solo, the player).
func skip() -> void:
	if _is_host() and playing:
		_next_line()


func _physics_process(delta: float) -> void:
	if plays_ashore() and not _is_host():
		_keep_the_captives_in_sight()
	if not playing or not _is_host() or _index < 0:
		return
	_left_s -= delta
	if _left_s <= 0.0:
		_next_line()


func _next_line() -> void:
	_index += 1
	if _index >= _lines.size():
		_finish()
		return
	var line: Dictionary = _lines[_index]
	_left_s = hold_s(String(line["text"]))
	show_line.rpc(_index + 1, String(_scene_id), String(line["id"]), String(line["speaker"]), int(line["peer"]))


## el-acta: whether `outcome`'s effects move the party to another island (a release or a restart).
static func travels(outcome: DialogueStateData) -> bool:
	for effect: EffectData in outcome.on_enter_effects:
		if effect.kind == EffectData.Kind.TRAVEL_NEXT_ISLAND or effect.kind == EffectData.Kind.TRAVEL_PREVIOUS_ISLAND:
			return true
	return false


## el-trato D8: whether `outcome` sends the party on to the next island (a release).
static func goes_on(outcome: DialogueStateData) -> bool:
	for effect: EffectData in outcome.on_enter_effects:
		if effect.kind == EffectData.Kind.TRAVEL_NEXT_ISLAND:
			return true
	return false


## agua-con-azucar: whether `outcome` sends the party back to the island before (a restart).
static func goes_back(outcome: DialogueStateData) -> bool:
	for effect: EffectData in outcome.on_enter_effects:
		if effect.kind == EffectData.Kind.TRAVEL_PREVIOUS_ISLAND:
			return true
	return false


## Host (el-trato D8): whether `outcome` would send the party on although no island follows this one (the
## journey's last island): then the party is set down where it was caught.
func stays_for_want_of_an_island(outcome: DialogueStateData) -> bool:
	return outcome != null and goes_on(outcome) and has_next_island.is_valid() and not has_next_island.call()


## Seconds a line of `text` stays (art-guardacostas D12): 1 s plus 1 s per 15 characters, never less than
## its reveal at 40 chars/s plus 2 s.
static func hold_s(text: String) -> float:
	var length: float = float(text.length())
	return maxf(length / REVEAL_CHARS_PER_S + LINE_HOLD_S, READ_BASE_S + length / READ_CHARS_PER_S)


## Each item id `inventory` holds with its count, in slot order (art-guardacostas D13).
static func item_counts(inventory: Inventory) -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	for slot: InventorySlot in inventory.slots:
		if slot.is_empty():
			continue
		counts[slot.item_id] = counts.get(slot.item_id, 0) + slot.count
	return counts


## The ids whose count fell from `before` to `after`, in `before`'s order, one entry per item kind.
static func losses(before: Dictionary[StringName, int], after: Dictionary[StringName, int]) -> PackedStringArray:
	var lost := PackedStringArray()
	for id: StringName in before:
		if after.get(id, 0) < before[id]:
			lost.append(String(id))
	return lost


# The scene ends: the party is free and in play again, a downed player stands at 30 health, and the
# outcome's effects run (the flags, the fire sources, then the release or the restart). el-acta: an
# outcome that sends the party nowhere sets it down on this island's landing cells before the scene
# ends, so no check ever sees everyone held and nobody playing in between. el-trato D8: so does a
# release with no island ahead, which then runs every effect but the travel and gives the visit its acta,
# as a capture's travel does.
func _finish() -> void:
	var outcome := _outcome
	var party := _party.duplicate()
	# agua-con-azucar: only Rodríguez takes them by the station; the Americans feed them aboard.
	var by_the_station: bool = outcome != null and _scene_id == DEFAULT_SCENE_ID and goes_back(outcome)
	# la-avioneta: a scene of the cutter's own plays once.
	_scene_id = DEFAULT_SCENE_ID
	_next_backdrop = Backdrop.ISLAND
	_brought_by = &""
	var stays: bool = stays_for_want_of_an_island(outcome)
	var here: bool = outcome == null or not travels(outcome) or stays
	if stays:
		_session.run_record.set_flag(ACTA_FLAG)
	if not here:
		end_scene.rpc()
	for body: PlayerBody in party:
		if not is_instance_valid(body):
			continue
		body.set_captive(false)
		body.taken = false
		var peer: int = _session.peer_of(body)
		if body.meters.downed and not body.meters.dead and not _session.is_dropped(peer):
			body.meters.revive()
	if here:
		release_here.rpc()
		end_scene.rpc()
	if outcome == null:
		return
	var before: Dictionary[PlayerBody, Dictionary] = {}
	for body: PlayerBody in party:
		if is_instance_valid(body):
			before[body] = item_counts(body.inventory)
	var actor: PlayerBody = party[0] if not party.is_empty() else null
	# agua-con-azucar: before the travel, so that a kept run lands with it in the bag.
	var station := SinGasolina.of(_session)
	var no_room: Dictionary[PlayerBody, Dictionary] = {}
	if by_the_station:
		no_room = station.share_with_the_party()
	for effect: EffectData in outcome.on_enter_effects:
		if stays and effect.kind == EffectData.Kind.TRAVEL_NEXT_ISLAND:
			continue
		if actor != null:
			EffectApplier.apply(effect, actor, actor)
	_report(before)
	if by_the_station:
		station.on_party_sent_back(no_room)


# Host: each player's losses to the outcome, sent to that player's peer after the travel's own message
# (the same reliable channel), so a client has landed when it shows them. Nothing for no loss.
func _report(before: Dictionary[PlayerBody, Dictionary]) -> void:
	last_report.clear()
	for body: PlayerBody in before:
		if not is_instance_valid(body):
			continue
		var counts: Dictionary[StringName, int] = {}
		counts.assign(before[body])
		var lost: PackedStringArray = losses(counts, item_counts(body.inventory))
		if lost.is_empty():
			continue
		var peer: int = _session.peer_of(body)
		last_report[peer] = lost
		if peer == multiplayer.get_unique_id():
			show_confiscated(lost)
		elif not _session.is_dropped(peer) and _session.peer_ids().has(peer):
			show_confiscated.rpc_id(peer, lost)


# Every player of the run in peer order but the dead: the captive, the taken, the downed and the
# dropped all go with the party (owner decision 9).
func _scene_party() -> Array[PlayerBody]:
	var party: Array[PlayerBody] = []
	for peer_id: int in _session.peer_ids():
		var body := _session.body(peer_id)
		if body != null and not body.meters.dead:
			party.append(body)
	return party


# The scene's lines in order: each state's highest-priority entry whose conditions hold for the party,
# its lines filtered by their own conditions; the plea's speaker is the standing player who passes it,
# the higher morale first, then peer order. Remembers the outcome entry for its effects.
func _resolve(scene: DialogueData) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	_outcome = null
	var actor: PlayerBody = _party[0]
	var state: StringName = START_STATE
	var guard: int = 0
	while not state.is_empty() and guard < 8:
		guard += 1
		var entry := _entry(scene, state, actor)
		if entry == null:
			break
		var speaker_peer: int = 0
		var speaker := _speaker(entry)
		if speaker != null:
			speaker_peer = _session.peer_of(speaker)
		for line: DialogueLineData in entry.lines:
			if not ConditionCheck.all_hold(line.conditions, actor, _party):
				continue
			var speaker_id: StringName = line.speaker_id if not line.speaker_id.is_empty() else scene.npc_id
			lines.append({"id": line.id, "speaker": speaker_id, "peer": speaker_peer if speaker_id == PLAYER_SPEAKER else 0, "text": Habla.said(line.text_es, false)})
			if lines.size() >= MAX_LINES:
				return lines
		if state == ACT_STATE and not _brought_by.is_empty():
			var found := _entry(scene, StringName(FOUND_PREFIX + String(_brought_by)), actor)
			if found != null:
				for line: DialogueLineData in found.lines:
					lines.append({"id": line.id, "speaker": scene.npc_id, "peer": 0, "text": Habla.said(line.text_es, false)})
		if entry.next_state.is_empty():
			_outcome = entry
		state = entry.next_state
	return lines


func _entry(scene: DialogueData, state: StringName, actor: PlayerBody) -> DialogueStateData:
	var best: DialogueStateData = null
	for entry: DialogueStateData in scene.states:
		if entry.state != state or not ConditionCheck.all_hold(entry.conditions, actor, _party):
			continue
		if best == null or entry.priority > best.priority or _fresher(entry, best, actor):
			best = entry
	return best


# otra-planilla: whether `entry` says what `best` would in words the host's player heard less lately.
func _fresher(entry: DialogueStateData, best: DialogueStateData, actor: PlayerBody) -> bool:
	if entry.priority != best.priority or entry.conditions != best.conditions or entry.lines.is_empty() or best.lines.is_empty():
		return false
	return _place(_first_line(entry, actor)) < _place(_first_line(best, actor))


# The id of the first line of `entry` this party hears: a way is known by it.
func _first_line(entry: DialogueStateData, actor: PlayerBody) -> StringName:
	for line: DialogueLineData in entry.lines:
		if ConditionCheck.all_hold(line.conditions, actor, _party):
			return line.id
	return &""


# How lately the host's player heard line `id`: 0 for never, this run's after every other run's.
func _place(id: StringName) -> int:
	if heard_place.is_valid():
		return heard_place.call(id)
	var host := _session.body(CoopSession.HOST_ID)
	return YaDicho.place_for(host.get_instance_id(), id) if host != null else 0


# The standing player who passes the entry's ANY_PLAYER condition (the plea's speaker), or null.
func _speaker(entry: DialogueStateData) -> PlayerBody:
	for condition: ConditionData in entry.conditions:
		if condition.scope != ConditionData.Scope.ANY_PLAYER:
			continue
		return pick_speaker(ConditionCheck.passing_players(condition, _party))
	return null


## Who of `passing` (in join order) speaks: the higher morale, then the earlier join; null for none.
static func pick_speaker(passing: Array[PlayerBody]) -> PlayerBody:
	if passing.is_empty():
		return null
	var best: PlayerBody = passing[0]
	for player: PlayerBody in passing:
		if player.meters.morale > best.meters.morale:
			best = player
	return best


# --- every peer ------------------------------------------------------------------------------------

## Every peer, from the host: the scene begins before `at` (a Backdrop); every player is held out of play.
@rpc("authority", "call_local", "reliable")
func begin_scene(at: int = Backdrop.ISLAND) -> void:
	if not _from_host() or at < 0 or at >= Backdrop.size():
		return
	backdrop = at
	playing = true
	for peer_id: int in _session.peer_ids():
		var body := _session.body(peer_id)
		if body != null and not body.meters.dead:
			# te-llevan-preso: whoever already waited unseen (a rider on the next shore) was not caught here. A joiner
			# hears that everybody waits before it hears of the scene, and knows them by their ropes
			# (_keep_the_captives_in_sight).
			var here: bool = at == Backdrop.ISLAND and (body.led_away or body.captive or not body.left_island)
			IslandArrival.hold(body)
			if here:
				IslandArrival.keep_in_sight(body)
	scene_started.emit()


# hasta-la-lancha: who joins in the middle hears that everybody waits, and that the captain speaks, before the bodies and
# their ropes have come. Whoever turns out to be a captive was caught here.
func _keep_the_captives_in_sight() -> void:
	for peer_id: int in _session.peer_ids():
		var body := _session.body(peer_id)
		if body != null and body.captive and body.left_island and not body.led_away:
			IslandArrival.keep_in_sight(body)


## Every peer, from the host: line number `serial` of `scene_id` is `line_id`, said by `speaker_id`
## (`speaker_peer`'s player for a player's line).
@rpc("authority", "call_local", "reliable")
func show_line(serial: int, scene_id: String, line_id: String, speaker_id: String, speaker_peer: int) -> void:
	if not _from_host() or serial < 1 or serial > MAX_LINES:
		return
	playing = true
	current_serial = serial
	current_scene_id = StringName(scene_id)
	current_line_id = StringName(line_id)
	current_speaker_id = StringName(speaker_id)
	current_speaker_peer = speaker_peer
	line_changed.emit()


## Every peer, from the host: the scene ended (the travel that follows lands everyone).
@rpc("authority", "call_local", "reliable")
func end_scene() -> void:
	if not _from_host():
		return
	playing = false
	current_serial = 0
	current_line_id = &""
	scene_ended.emit()


## Every peer, from the host (el-acta "A second capture on one visit"): the outcome sends the party
## nowhere, so the island keeper sets it down where it was caught (before `end_scene`).
@rpc("authority", "call_local", "reliable")
func release_here() -> void:
	if not _from_host():
		return
	released_here.emit()


## Every peer, from the host: what this peer's own player lost to the outcome (art-guardacostas D13). At
## most MAX_CONFISCATED ids are kept and ids that are not items are dropped.
@rpc("authority", "call_local", "reliable")
func show_confiscated(ids: PackedStringArray) -> void:
	if not _from_host():
		return
	var kept := PackedStringArray()
	for id: String in ids:
		if kept.size() >= MAX_CONFISCATED:
			break
		if GameState.content.get_entry(&"items", StringName(id)) is ItemData:
			kept.append(id)
	confiscated = kept
	confiscation_shown.emit(kept)


## Every peer, from the host (el-estrecho): the run ends as `devuelto`. Nothing is checked or held
## after it; the island keeper ends the run (`devuelto_reached`).
@rpc("authority", "call_local", "reliable")
func end_devuelto() -> void:
	if not _from_host() or returned:
		return
	returned = true
	devuelto_reached.emit()


## Every peer, from the host: `peer_id`'s player was taken; it waits out of play here too.
@rpc("authority", "call_remote", "reliable")
func take_out_of_play(peer_id: int) -> void:
	if not _from_host():
		return
	var body := _session.body(peer_id)
	if body != null:
		# te-llevan-preso: the last one to the boat is still a step from it on their own screen when it pushes off. Nobody
		# whom the cutter took out at sea sits in a dinghy that lies here.
		var in_boat: bool = BoatRider.sits(body) or (not body.captive_aboard and not _session.has_left(peer_id) and SquadLook.is_out(body))
		body.taken = true
		IslandArrival.hold(body)
		if in_boat:
			IslandArrival.keep_in_sight(body)


## The current line's text in `locale`, and its speaker's name (the NPC's, or the player's).
func current_text(locale: String) -> String:
	var line := _line(current_scene_id, current_line_id)
	if line == null:
		return ""
	# mijo-y-mija: a player's plea is their own; the officers speak to whoever is reading.
	return line.text_in(locale, false, _session.is_woman(current_speaker_peer) if current_speaker_peer != 0 else Habla.woman)


## How long the current line holds: its Spanish as said to a man, so every screen gives it the same time.
func current_hold_s() -> float:
	var line := _line(current_scene_id, current_line_id)
	return hold_s(Habla.said(line.text_es, false) if line != null else "")


## la-habladera: how the current line is said.
func current_emotion() -> DataEnums.Emotion:
	var line := _line(current_scene_id, current_line_id)
	return line.emotion if line != null else DataEnums.Emotion.NEUTRAL


func current_speaker_name(locale: String) -> String:
	if current_speaker_id == PLAYER_SPEAKER:
		return _session.player_name(current_speaker_peer) if _session != null else ""
	var npc := GameState.content.get_entry(&"npcs", current_speaker_id)
	return npc.get_display_name(locale) if npc != null else String(current_speaker_id)


static func _line(scene_id: StringName, line_id: StringName) -> DialogueLineData:
	var scene := GameState.content.get_entry(&"dialogue", scene_id) as DialogueData
	if scene == null:
		return null
	for entry: DialogueStateData in scene.states:
		for line: DialogueLineData in entry.lines:
			if line.id == line_id:
				return line
	return null


# Host: a joiner (or a rejoined player) arriving during the scene is held and sees its current line.
func _tell_joiner(peer_id: int) -> void:
	if not _is_host() or not playing:
		return
	begin_scene.rpc_id(peer_id, backdrop)
	show_line.rpc_id(peer_id, current_serial, String(current_scene_id), String(current_line_id), String(current_speaker_id), current_speaker_peer)


func _watch_body(_peer_id: int, body: PlayerBody) -> void:
	if playing and _is_host():
		IslandArrival.hold(body)
		if not _party.has(body):
			_party.append(body)
	body.meters.died.connect(queue_check)
	body.meters.downed_changed.connect(func(_value: bool) -> void: queue_check())
	body.meters.last_stand_changed.connect(func(_value: bool) -> void: queue_check())


func _is_host() -> bool:
	return _session != null and is_inside_tree() and multiplayer.is_server()


func _from_host() -> bool:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender == CoopSession.HOST_ID or (sender == 0 and multiplayer.is_server())
