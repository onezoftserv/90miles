class_name PlayerNet
extends Node
## A player's networking component (coop-networking "Host authority"), a child of PlayerBody.
## Inert until the session attaches it; then it steps, predicts or draws the body by role:
## - HOST (every body on the host): steps the body once per queued intent, with the intent's
##   own time step, and writes the shadow fields the StateSync synchronizer sends at 20 Hz.
## - PREDICTED (a client's own body): steps the body from local input at once (no
##   interactions), sends each intent to the host together with the unacknowledged ones before
##   it (intent-delivery: a lost message costs nothing while a later one arrives), and on each
##   host state resets to it and replays the intents the host has not processed yet.
## - REMOTE (other bodies on a client): never simulates; draws the body between the host's states, a
##   moment behind them (NetMotion, at the session's HostClock).
## A downed body is never predicted: its owner draws it like a remote one and sends nothing.

enum Role {
	INACTIVE,
	HOST,
	PREDICTED,
	REMOTE,
}

## Intents the host steps for one body in one physics frame; the rest wait for the next frame.
const MAX_STEPS_PER_FRAME: int = 8
## Intents the host holds for one body; older ones are dropped. The rate limits admit at most
## 75 at once (1.25 s of slack), so a backlog after a host hitch is never cut.
const MAX_QUEUED: int = 90
## Intents in one message: the newest and up to 7 unacknowledged ones before it, so 7 lost
## messages in a row lose no movement (intent-delivery design D2).
const MAX_INTENTS_PER_SEND: int = 8
## vuelve-a-entrar: seconds without a word from the host after which this peer's player stands still. The
## host writes every frame, so this is a line that has stopped, not a slow one; and it is what
## PredictionBuffer can replay, so a player who walks on past it would be thrown back.
const SILENCE_S: float = 2.0

var role: Role = Role.INACTIVE
## The peer whose player this is.
var owner_peer: int = 1
## Local time in seconds, used to time host states for drawing. Tests replace it.
var clock: Callable
## sin-brincos: what time it is on the host; the session gives every body it draws its own one.
var host_clock: HostClock = HostClock.new()

# Shadow fields: written on the host, replicated by StateSync, read on clients.
var net_position: Vector2 = Vector2.ZERO
## sin-brincos: the host's physics step this state was true at (HostClock.step_now).
var net_step: int = 0
var net_energy: float = SurvivalMeters.MAX_ENERGY
var net_ack_seq: int = 0
var net_model_state: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0])
var net_movement: int = MovementStep.Move.WALK
var net_stealth: int = MovementStep.Stealth.VISIBLE
var net_downed: bool = false
## guardacostas-stealth: this player's spot meter as a fraction of the spot time, 0 to 1. The host writes it
## (`spot_fraction()`); every peer shows it as the open eye (`PlayerBody.spot_shown`).
var net_spot: float = 0.0
## coop-networking "Disconnect handling": this player's client dropped and the body waits for it.
## The session writes it on the host (at the drop and at a reclaim), never `_write_shadow`: the body
## does not know it was dropped. Every peer reads it, late joiners with the spawn state.
var net_dropped: bool = false
## amigo-sin-senal: nothing has come from this player's client for SILENCE_S and it is not given up yet.
## The session writes it on the host; every peer reads it.
var net_silent: bool = false
## me-estan-llamando: dropped because this player's phone said that it was leaving the game. The session writes
## it on the host; every peer reads it.
var net_away: bool = false
## The player's inventory as Inventory.to_net() writes it: the host's, shown on every peer.
var net_inventory: Array = []
## guardacostas-capture: the player's capture state as PlayerBody.capture_code() writes it (none, a
## captive, a captive aboard the boat, taken). The host writes it; every peer applies it, late joiners
## with the spawn state.
var net_capture: int = 0
## faena-ajena (coop-networking "A teammate's work is shown"): the player's timed hold as
## WorkShown.to_net() writes it, [] when none is under way. The host writes it; clients show it as a
## teammate's ring and their work landing, never as a use.
var net_work: Array = []

## The client's unacknowledged intents (PREDICTED).
var buffer: PredictionBuffer = PredictionBuffer.new()
## Host states of this body, for drawing it (REMOTE, or PREDICTED while downed).
var motion: NetMotion = NetMotion.new()

## vuelve-a-entrar (PREDICTED): seconds since the host's last word on this player.
var silent_s: float = 0.0

# send_intents(intents: Array[PendingIntent]): hands one message to the session, oldest first,
# numbered in a row.
var _send: Callable
var _queue: Array[PendingIntent] = []
var _last_queued_seq: int = 0
var _sent_seq: int = 0
# la-tecla-que-no-se-pierde: this peer's own presses of the interact button so far, and whether it was
# down in the last intent; on the host, the press count of the last intent it stepped.
var _presses: int = 0
var _was_down: bool = false
var _presses_seen: int = 0


func _init() -> void:
	# After PlayerInput (-10), so the intent is this frame's; before the body (0).
	process_physics_priority = -5
	clock = _ticks_s


func _ready() -> void:
	var sync := get_parent().get_node_or_null(^"StateSync") as MultiplayerSynchronizer
	if sync != null:
		sync.synchronized.connect(apply_host_state)


## Which role a body gets on this peer.
static func role_for(is_server: bool, local_peer: int, owner: int) -> Role:
	if is_server:
		return Role.HOST
	if owner == local_peer:
		return Role.PREDICTED
	return Role.REMOTE


## Hands the body to the network. Call on every peer before the body enters the tree: the
## body belongs to `peer_id` (so is_multiplayer_authority() means "my player"), while its
## StateSync stays with the host. `send` is the session's send_intents.
func attach(peer_id: int, net_role: Role, send: Callable) -> void:
	owner_peer = peer_id
	role = net_role
	_send = send
	var body := _body()
	body.work_shown.clock = func() -> float: return float(clock.call())
	body.auto_advance = false
	# A fresh body's state, so a host state sent before the host's first frame is right.
	net_position = body.position
	body.set_multiplayer_authority(peer_id)
	var sync := body.get_node_or_null(^"StateSync") as MultiplayerSynchronizer
	if sync != null:
		sync.set_multiplayer_authority(1, false)


## coop-reconnect: hands the body to a rejoined player's new peer and starts its intent stream
## afresh, since the new client numbers its intents from 1.
func rebind(peer_id: int, net_role: Role, send: Callable) -> void:
	attach(peer_id, net_role, send)
	_queue.clear()
	_last_queued_seq = 0
	_sent_seq = 0
	_presses = 0
	_was_down = false
	_presses_seen = 0
	net_ack_seq = 0
	silent_s = 0.0
	buffer.clear()
	motion.clear()


## vuelve-a-entrar: whether this peer waits for a host that has gone silent. Never on the host nor solo.
func waits_for_host() -> bool:
	return role == Role.PREDICTED and silent_s >= SILENCE_S


## Host: queues an intent from this body's peer. Refuses one that is not newer than the last.
func enqueue(seq: int, intent: MoveIntent, delta: float, presses: int = 0) -> bool:
	if role != Role.HOST or seq <= _last_queued_seq:
		return false
	_last_queued_seq = seq
	_queue.append(PendingIntent.create(seq, intent, delta, presses))
	while _queue.size() > MAX_QUEUED:
		_queue.pop_front()
	return true


## Host: the newest intent number queued for this body (0 before the first and after a rebind).
func last_queued_seq() -> int:
	return _last_queued_seq


## Client: takes the host state just received (StateSync.synchronized). A state that is not
## finite is ignored.
func apply_host_state() -> void:
	if not net_position.is_finite() or not is_finite(net_energy):
		return
	silent_s = 0.0
	host_clock.hear(owner_peer, HostClock.seconds(net_step), clock.call())
	_body().inventory.from_net(net_inventory)
	_body().spot_shown = clampf(net_spot, 0.0, 1.0) if is_finite(net_spot) else 0.0
	_body().apply_capture_code(net_capture)
	_body().work_shown.take(net_work)
	match role:
		Role.PREDICTED:
			if net_downed or _body().captive:
				# Nothing to replay once the player is down: the host acks only what it queued.
				buffer.clear()
				_take_drawn_state()
			else:
				if _body().downed:
					_body().set_downed(false)
					motion.clear()
				_reconcile()
		Role.REMOTE:
			_take_drawn_state()


## Client: moves a drawn body to where the host states put it at local time `now_s`.
func update_drawn_position(now_s: float) -> void:
	var body := _body()
	body.position = motion.drawn(host_clock, now_s, body.position)


func _physics_process(delta: float) -> void:
	match role:
		Role.HOST:
			if owner_peer == multiplayer.get_unique_id():
				_sent_seq += 1
				var own: Array[PendingIntent] = [PendingIntent.create(_sent_seq, _body().intent, delta, _count_press(_body().intent))]
				_send_intents(own)
			_step_host(delta)
			_write_shadow()
		Role.PREDICTED:
			silent_s += delta
			# A downed body or a captive is never predicted: its owner draws it as the host has it.
			if not _body().downed and not _body().captive:
				_predict(delta)


func _process(_delta: float) -> void:
	if role == Role.REMOTE or (role == Role.PREDICTED and (_body().downed or _body().captive)):
		update_drawn_position(clock.call())


func _step_host(delta: float) -> void:
	var body := _body()
	if body.downed or body.captive:
		# Intents are acknowledged but not applied; the body still moves when dragged (a captive by its
		# soldier) and a captive's handle is refreshed by its own step.
		if not _queue.is_empty():
			net_ack_seq = _queue[_queue.size() - 1].seq
			_presses_seen = _queue[_queue.size() - 1].presses
			_queue.clear()
		body.advance(delta)
		return
	var steps: int = 0
	while not _queue.is_empty() and steps < MAX_STEPS_PER_FRAME:
		var pending: PendingIntent = _queue.pop_front()
		_recover_press(pending, body)
		body.intent = pending.intent
		body.advance(pending.delta)
		net_ack_seq = pending.seq
		steps += 1


# la-tecla-que-no-se-pierde: the press count of `intent`, this peer's next one.
func _count_press(intent: MoveIntent) -> int:
	if intent.interact_held and not _was_down:
		_presses = (_presses + 1) % PendingIntent.PRESS_CYCLE
	_was_down = intent.interact_held
	return _presses


# Host (la-tecla-que-no-se-pierde): intents between the last one stepped and `pending` may never have
# been applied (over the rate limits after a freeze of the host, or lost on the way). The press count
# tells a press that began in them: whatever press the host still had was let go before it, and
# `pending` begins the new one, even with the button up again by then (a tap). Several lost presses
# count as one.
func _recover_press(pending: PendingIntent, body: PlayerBody) -> void:
	if pending.presses == _presses_seen:
		return
	_presses_seen = pending.presses
	body.let_go()
	pending.intent.interact_held = true


func _write_shadow() -> void:
	var body := _body()
	net_position = body.position
	net_step = HostClock.step_now()
	net_energy = body.meters.energy
	net_model_state = body.model.get_state()
	net_movement = body.movement_state
	net_stealth = body.stealth_state
	net_downed = body.downed
	net_capture = body.capture_code()
	net_spot = body.spot_fraction()
	body.spot_shown = net_spot
	var work: Array = WorkShown.to_net(body.interaction_hold, body)
	if work != net_work:
		net_work = work
	var inventory_state: Array = body.inventory.to_net()
	if inventory_state != net_inventory:
		net_inventory = inventory_state


func _predict(delta: float) -> void:
	if waits_for_host():
		return
	var body := _body()
	buffer.push(body.intent, delta, _count_press(body.intent))
	_send_intents(buffer.newest(MAX_INTENTS_PER_SEND))
	body.advance(delta, false)


func _reconcile() -> void:
	var body := _body()
	buffer.acknowledge(net_ack_seq)
	var current := body.intent
	body.position = net_position
	body.meters.energy = net_energy
	body.model.set_state(net_model_state)
	for pending: PendingIntent in buffer.pending():
		body.intent = pending.intent
		body.advance(pending.delta, false)
	body.intent = current


func _take_drawn_state() -> void:
	var body := _body()
	if body.downed != net_downed:
		body.set_downed(net_downed)
	motion.take(HostClock.seconds(net_step), net_position)
	body.meters.energy = net_energy
	body.movement_state = net_movement as MovementStep.Move
	body.stealth_state = net_stealth as MovementStep.Stealth


func _send_intents(intents: Array[PendingIntent]) -> void:
	if _send.is_valid():
		_send.call(intents)


func _body() -> PlayerBody:
	return get_parent() as PlayerBody


func _ticks_s() -> float:
	return Time.get_ticks_usec() / 1000000.0
