class_name SetPieceSite
extends Node2D
## la-balsa-en-la-sala (island-generation "Set pieces on a drawn island", ui-shell "The set-piece
## panel", coop-networking "Set pieces on every peer"): a set piece with choices standing on a drawn
## island, under the session at `SetPiece_<id>`, the same path on every peer (SetPieceSites places
## it). Its interactable has a thing's priority (0), so within reach the nearest wins: a player on the
## site's cell gets the site, one on the pick-up or the sign beside it gets that; a press opens the
## set-piece panel on the HUD of the one who pressed (InteractPrompt.set_piece_pressed).
## - A pick is an ask to the host (`send_ask`), taken only from a player who can act within
##   REACH_TILES of the site, while the piece is open, for one of its choices whose `needs` hold for
##   them with the living players within the piece's `party_radius_tiles` of them as the party
##   (`party_of`). Anything else changes nothing and is not answered.
## - The host then rolls the choice's effects (EffectApplier.rolled) and does each in order: a
##   GIVE_ITEM to POSITION lies at the site, flung from its door; ALERT_PATROL reports the party
##   (InformerKeeper.hurry); LAY_VESSEL lays the vessel (VesselLay); every other effect goes to
##   EffectApplier with the picker as actor; an effect whose own conditions fail for the picker is
##   skipped (el-ahogado). It sets the run flag (SetPieceSites.flag_of) and tells
##   every peer the piece closed by that choice: each draws it as that choice left it (its look) and
##   reads the choice's line, with the vessel's and the report's. A joiner, or a body taken back,
##   hears the state with no line once the world state that loads its island has gone
##   (CoopSession.join_state_sent), so its own site is there to hear it.
## - la-cola (island-generation "A choice that takes time"): a choice with `after_s` starts a wait instead:
##   every peer is told when it is due on the island's clock (sleeping makes it pass sooner), and once it
##   is, the first player who can act and stands within reach takes it, as if they had just picked it.
##   While it runs the piece stays open, its other choices too: one of them picked calls the wait off.
## - la-cola: a piece may hold the drinking spots near it (`holds_water_tiles`) while it is open.
## One player offline: the ask is a local call and nothing is sent.

## Every peer: the piece closed by choice `choice_id`.
signal closed(choice_id: StringName)
## Every peer, lo-callado: `picked` was taken just now, not a joiner told of it nor a piece taken earlier in the run.
signal outcome_seen(picked: ChoiceData)

const NAME_FORMAT: String = "SetPiece_%s"
const INTERACTABLE_NAME: StringName = &"Interactable"
const LOOK_NAME: StringName = &"Look"
const PROMPT_ID: StringName = &"look_set_piece"
## A thing's priority (Interactable.priority): within reach, the nearest of the site and the house's
## pick-ups and sign is offered.
const PRIORITY: int = 0
## How near the site a player must stand to choose, and to keep the panel open.
const REACH_TILES: float = 3.0
const HOST_ID: int = 1
## A sanity bound on a client's message.
const MAX_ID_LENGTH: int = 64
## Where the things a choice lays land, from the site, in tiles: on the floor in front of the door,
## spread so no two stacks lie on one spot.
const LAY_SPOTS: Array[Vector2] = [Vector2(0.0, 0.6), Vector2(-0.6, 0.7), Vector2(0.6, 0.7), Vector2(-0.3, 1.2), Vector2(0.3, 1.2), Vector2(0.0, 1.6)]
## HUD text keys of the lines a choice may add.
const VESSEL_LAID_LINE: StringName = &"set_piece_vessel_laid"
const VESSEL_PARTS_LINE: StringName = &"set_piece_vessel_parts"
const REPORTED_LINE: StringName = &"set_piece_reported"
## la-cola: the prompt's words after the target while a choice waits, and once due. con-quien-hablas: what is
## left in the hours the clock beside it counts, and in its last hour that it is close.
const WAIT_LINE: StringName = &"set_piece_wait"
const SOON_LINE: StringName = &"set_piece_soon"
const DUE_LINE: StringName = &"set_piece_due"
## A sanity bound on a client's message.
const MAX_CLOCK_S: float = 1.0e7

var piece: SetPieceData = null
var cell: Vector2i = Vector2i(-1, -1)
## The building drawn over the site's cell (its look changes its picture), or null.
var house: Node2D = null
## The choice that closed the piece, or empty while it is open.
var choice_id: StringName = &""
var interactable: Interactable = Interactable.new()
## Its look (the piece's `scene`), or null.
var look: Node = null
## Host (tests): what the last choice did: whether it reported the party, and VesselLay's result.
var last_reported: bool = false
var last_vessel: int = VesselLay.Result.NONE
## la-cola: the choice waiting for its time, or empty, and when it is due on the run's clock (`clock_s`):
## every peer.
var waiting_id: StringName = &""
var due_s: float = 0.0
# Host: the players were told the wait is over.
var _called: bool = false
var _laid: int = 0
# Every peer: drawn closed already (`closed` is said once).
var _shut: bool = false


func _init() -> void:
	interactable.name = INTERACTABLE_NAME
	interactable.prompt_id = PROMPT_ID
	interactable.priority = PRIORITY
	interactable.hold_time_s = 0.0
	add_child(interactable)


## Every peer, before it enters the session: the piece, its cell and the building drawn there.
func setup(of_piece: SetPieceData, at_cell: Vector2i, over: Node2D) -> void:
	piece = of_piece
	cell = at_cell
	house = over
	name = NAME_FORMAT % (piece.id if piece != null else &"none")
	position = IslandLayout.cell_center(cell)
	# cada-cayo-suena: what it sounds like while it is open, or for good.
	if piece != null and piece.voice != null:
		add_child(PlaceSpeaker.make(piece.voice, func() -> bool: return is_open() or piece.voice.when_closed))
	if piece != null and piece.scene != null:
		look = piece.scene.instantiate()
		look.name = LOOK_NAME
		add_child(look)
		if look.has_method(&"bind"):
			look.call(&"bind", house)
		_show_look()


func _ready() -> void:
	var session := CoopSession.of(self)
	if session != null and not session.join_state_sent.is_connected(_send_to):
		session.join_state_sent.connect(_send_to)
	_hold_water()


## la-cola: the run's clock in seconds, from the climate every peer has.
func clock_s() -> float:
	var session := CoopSession.of(self)
	return (session.climate.day * DayClock.DAY_S + session.climate.time_of_day_s) if session != null else 0.0


## la-cola: the seconds left of the wait under way, 0 with none or once due.
func wait_left_s() -> float:
	return maxf(due_s - clock_s(), 0.0) if not waiting_id.is_empty() else 0.0


func _physics_process(_delta: float) -> void:
	step()


## la-cola: host, one step: a wait that is due is taken by the nearest player who can act within reach;
## with nobody there every player is told once, and it keeps.
func step() -> void:
	if waiting_id.is_empty() or not is_open() or not is_inside_tree() or not _is_host() or wait_left_s() > 0.0:
		return
	var session := CoopSession.of(self)
	var picked := choice(waiting_id)
	var taker: PlayerBody = null
	for peer: int in session.peer_ids():
		var player := session.body(peer)
		if not NpcRole.can_act(player) or player.captive or not in_reach(player) or not needs_hold(picked, player):
			continue
		if taker == null or player.global_position.distance_to(global_position) < taker.global_position.distance_to(global_position):
			taker = player
	if taker != null:
		_take(picked, taker, session)
	elif not _called:
		_called = true
		for peer: int in CoopSession.run_peers(self):
			receive_due.rpc_id(peer)
		_say_due()


# Whether this peer decides: never a client whose link to the host is gone.
func _is_host() -> bool:
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()


# Host: choice `picked` waits its time from now, told to every peer.
func _start_wait(picked: ChoiceData) -> void:
	_called = false
	var due: float = clock_s() + picked.after_s
	for peer: int in CoopSession.run_peers(self):
		receive_wait.rpc_id(peer, String(picked.id), due, true)
	_apply_wait(picked, due, true)


## Clients, la-cola: the host says choice `id` waits until `due` on the run's clock; `live`: from now.
@rpc("authority", "call_remote", "reliable")
func receive_wait(id: String, due: float, live: bool) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or id.length() > MAX_ID_LENGTH or not is_finite(due) or absf(due) > MAX_CLOCK_S:
		return
	var picked := choice(StringName(id))
	if picked != null and is_open():
		_apply_wait(picked, due, live)


## Clients, la-cola: the wait is over and nobody is at the site.
@rpc("authority", "call_remote", "reliable")
func receive_due() -> void:
	if multiplayer.get_remote_sender_id() == HOST_ID and not waiting_id.is_empty():
		_say_due()


func _apply_wait(picked: ChoiceData, due: float, live: bool) -> void:
	waiting_id = picked.id
	due_s = due
	if live and not picked.waiting_es.is_empty():
		NoteLabel.show_in(CoopSession.of(self), picked.waiting_es, picked.waiting_en)


func _say_due() -> void:
	var picked := choice(waiting_id)
	if picked != null and not picked.ready_es.is_empty():
		NoteLabel.show_in(CoopSession.of(self), picked.ready_es, picked.ready_en)


# la-cola, every peer: the drinking spots this piece holds are shut while it is open.
func _hold_water() -> void:
	if piece == null or piece.holds_water_tiles <= 0.0 or get_parent() == null:
		return
	for node: Node in get_parent().get_children():
		var spot := node as DrinkSpot
		if spot != null and spot.position.distance_to(position) <= piece.holds_water_tiles * IslandLayout.TILE:
			spot.enabled = not is_open()


## Every peer: a piece taken earlier in the run (its run flag) stands closed, with no line.
func close_if_taken(record: RunRecord) -> void:
	var taken: StringName = SetPieceSites.taken(record, piece)
	if not taken.is_empty():
		_close(taken)


func is_open() -> bool:
	return choice_id.is_empty() and piece != null


## The prompt's target: the HUD words `look_set_piece.<piece id>` when the piece has its own (the
## living-room raft: "adentro de la casa", so the prompt does not give it away), else its name.
func prompt_target(_by: Node, locale: String) -> String:
	if piece == null:
		return ""
	var own: String = HudText.load_default().prompt_label(StringName("%s.%s" % [PROMPT_ID, piece.id]), locale)
	if own.is_empty():
		own = piece.get_display_name(locale)
	if waiting_id.is_empty():
		return own
	return own + " " + wait_words(wait_left_s(), HudText.load_default(), locale)


## con-quien-hablas: what the prompt says of a wait with `left` seconds of the clock to go: its hours (the
## conversion of the row that counts the day), its last one, or that it is time.
static func wait_words(left: float, words: HudText, locale: String) -> String:
	if left <= 0.0:
		return words.line(DUE_LINE, locale)
	if left <= DayClock.HOUR_S:
		return words.line(SOON_LINE, locale)
	return words.line(WAIT_LINE, locale) % DayStrip.hours_left(left)


## The piece's choice `id`, or null.
func choice(id: StringName) -> ChoiceData:
	if piece == null:
		return null
	for candidate: ChoiceData in piece.choices:
		if candidate != null and candidate.id == id:
			return candidate
	return null


## The choices the panel shows `player`: those whose `conditions` hold (as in a talk, a failing one
## is hidden; `needs` only dim a row), without the one already waiting.
func shown_choices(player: PlayerBody) -> Array[ChoiceData]:
	var shown: Array[ChoiceData] = []
	if piece == null:
		return shown
	for candidate: ChoiceData in piece.choices:
		if candidate != null and candidate.id != waiting_id and (candidate.conditions.is_empty() or (player != null and ConditionCheck.all_hold(candidate.conditions, player))):
			shown.append(candidate)
	return shown


## The party a choice's `needs` read for `player`: `player` first, then the players on the island within
## the piece's party radius of them who could lend a hand now (alive, standing, not captive): a
## teammate down on the sand turns no raft on its edge.
func party_of(player: PlayerBody) -> Array[PlayerBody]:
	var party: Array[PlayerBody] = []
	for near: PlayerBody in EffectApplier.players_nearby(player, piece.party_radius_tiles if piece != null else 0.0):
		if near == player or (NpcRole.can_act(near) and not near.captive):
			party.append(near)
	return party


## Whether `candidate`'s needs hold for `player` now.
func needs_hold(candidate: ChoiceData, player: PlayerBody) -> bool:
	if candidate == null or player == null:
		return false
	return candidate.needs.is_empty() or ConditionCheck.all_hold(candidate.needs, player, party_of(player))


## Whether `player` stands near enough to choose.
func in_reach(player: Node2D) -> bool:
	return player != null and player.global_position.distance_to(global_position) <= REACH_TILES * IslandLayout.TILE


## This peer's player asks the host for choice `id` (the panel's pick).
func send_ask(id: StringName) -> void:
	if String(id).length() <= MAX_ID_LENGTH:
		ask.rpc_id(HOST_ID, String(id))


## Host, from any peer: its player picks choice `id`.
@rpc("any_peer", "call_local", "reliable")
func ask(id: String) -> void:
	if not multiplayer.is_server() or id.length() > MAX_ID_LENGTH:
		return
	var sender: int = multiplayer.get_remote_sender_id()
	decide(sender if sender != 0 else multiplayer.get_unique_id(), StringName(id))


## Host: the whole pick of the player of `peer` (see the class comment). Returns whether it was taken.
func decide(peer: int, id: StringName) -> bool:
	if not multiplayer.is_server() or not is_open():
		return false
	var session := CoopSession.of(self)
	var player: PlayerBody = session.body(peer) if session != null else null
	if not NpcRole.can_act(player) or player.captive or not in_reach(player):
		return false
	var picked := choice(id)
	if picked == null or not shown_choices(player).has(picked) or not needs_hold(picked, player):
		return false
	if picked.after_s > 0.0:
		_start_wait(picked)
	else:
		_take(picked, player, session)
	return true


# Host: choice `picked` closes the piece for `player`: its effects, the run flag, every peer told.
func _take(picked: ChoiceData, player: PlayerBody, session: CoopSession) -> void:
	choice_id = picked.id
	interactable.enabled = false
	last_reported = false
	last_vessel = VesselLay.Result.NONE
	if session != null:
		session.run_record.set_flag(SetPieceSites.flag_of(piece.id, picked.id))
	for effect: EffectData in EffectApplier.rolled(picked.effects, player, piece.id):
		# el-ahogado: an effect that names conditions is done only while they hold for the picker, as a
		# favour's reward is (NpcKeeper._pay); a nearby-players one is read for each of them by the applier.
		if not EffectApplier.reaches_players_nearby(effect) and not ConditionCheck.all_hold(effect.conditions, player):
			continue
		match effect.kind:
			EffectData.Kind.GIVE_ITEM:
				if effect.target == EffectData.Target.POSITION:
					lay(effect.ref_id, effect.count)
				else:
					EffectApplier.apply(effect, player, player, piece.id)
			EffectData.Kind.ALERT_PATROL:
				last_reported = true
				InformerKeeper.hurry(session)
			EffectData.Kind.LAY_VESSEL:
				last_vessel = VesselLay.lay(session, effect, lay)
			_:
				EffectApplier.apply(effect, player, player, piece.id)
	# To the clients in the run (one still joining has no island yet and hears it once it has), then
	# here: straight, not through receive_state, whose sender check would read the asker of the RPC
	# this pick came in on.
	for peer: int in CoopSession.run_peers(self):
		receive_state.rpc_id(peer, String(picked.id), true, last_reported, last_vessel)
	_apply_state(picked, true, last_reported, last_vessel)


## Host: `count` of `item_id` lie on the floor in front of the site, flung from its door.
func lay(item_id: StringName, count: int) -> void:
	var session := CoopSession.of(self)
	if session == null or count <= 0:
		return
	var spot: Vector2 = LAY_SPOTS[_laid % LAY_SPOTS.size()] * IslandLayout.TILE
	_laid += 1
	session.spawn_pickup(item_id, count, position + spot, 0.0, position)


## Clients: the host says the piece closed by choice `id`. `live`: it was taken just now, so this
## peer reads its line (with the vessel's, `vessel` a VesselLay.Result, and the report's when
## `reported`); a joiner hears it with `live` false and reads nothing.
@rpc("authority", "call_remote", "reliable")
func receive_state(id: String, live: bool, reported: bool, vessel: int) -> void:
	if multiplayer.get_remote_sender_id() != HOST_ID or id.length() > MAX_ID_LENGTH:
		return
	var picked := choice(StringName(id))
	if picked != null:
		_apply_state(picked, live, reported, vessel)


# Every peer: the piece closed by `picked`, drawn so, and its line read when `live`.
func _apply_state(picked: ChoiceData, live: bool, reported: bool, vessel: int) -> void:
	_close(picked.id)
	if not live and look != null and look.has_method(&"settle"):
		look.call(&"settle")
	if live:
		var words: Array[String] = lines(picked, reported, vessel)
		NoteLabel.show_in(CoopSession.of(self), words[0], words[1])
		outcome_seen.emit(picked)


## The line every player reads for `picked` (Spanish, English): its outcome, then the vessel's and the
## report's when they came.
static func lines(picked: ChoiceData, reported: bool, vessel: int) -> Array[String]:
	var text := HudText.load_default()
	var es: PackedStringArray = []
	var en: PackedStringArray = []
	if picked != null and not picked.outcome_es.is_empty():
		es.append(picked.outcome_es)
		en.append(picked.outcome_en if not picked.outcome_en.is_empty() else picked.outcome_es)
	var vessel_key: StringName = &""
	if vessel == VesselLay.Result.WHOLE:
		vessel_key = VESSEL_LAID_LINE
	elif vessel == VesselLay.Result.PARTS:
		vessel_key = VESSEL_PARTS_LINE
	if not vessel_key.is_empty():
		es.append(text.line(vessel_key, "es"))
		en.append(text.line(vessel_key, "en"))
	if reported:
		es.append(text.line(REPORTED_LINE, "es"))
		en.append(text.line(REPORTED_LINE, "en"))
	var out: Array[String] = [" ".join(es), " ".join(en)]
	return out


# Every peer: the piece is closed by `id` and drawn as that choice left it.
func _close(id: StringName) -> void:
	choice_id = id
	waiting_id = &""
	interactable.enabled = false
	_show_look()
	_hold_water()
	if not _shut:
		_shut = true
		closed.emit(id)


func _show_look() -> void:
	if look != null and look.has_method(&"show_state"):
		look.call(&"show_state", choice_id)


# Host: a player who joins, or takes back its body, after the piece closed sees it closed, after the
# world state that loads its island (and with it this site).
func _send_to(peer: int) -> void:
	if not waiting_id.is_empty() and is_inside_tree() and multiplayer.is_server() and peer != HOST_ID and multiplayer.get_peers().has(peer):
		receive_wait.rpc_id(peer, String(waiting_id), due_s, false)
	if not choice_id.is_empty() and is_inside_tree() and multiplayer.is_server() and peer != HOST_ID and multiplayer.get_peers().has(peer):
		receive_state.rpc_id(peer, String(choice_id), false, false, VesselLay.Result.NONE)
