class_name PlayerNet
extends Node
## A player's networking component (coop-networking "Host authority"), a child of PlayerBody.
## Inert until the session attaches it; then it steps, predicts or draws the body by role:
## - HOST (every body on the host): steps the body once per queued intent, with the intent's
##   own time step, and writes the shadow fields the StateSync synchronizer sends at 20 Hz. The bag is
##   most of the bytes and seldom changes, so BagSync sends it apart, at SyncPace (la-jaba-aparte).
## - PREDICTED (a client's own body): steps the body from local input at once (no
##   interactions), sends each intent to the host together with the unacknowledged ones before
##   it (intent-delivery: a lost message costs nothing while a later one arrives; after a cut, all of
##   them: donde-ibas), and on each host state resets to it and replays the intents the host has not
##   processed yet.
## - REMOTE (other bodies on a client): never simulates; draws the body between the host's states, a
##   moment behind them (NetMotion): the host's own player at the session's HostClock, another friend at
##   the pace of their own steps (camina-parejo).
## A friend's body on the host stands where their steps have come to; its figure is drawn (`drawn_off`) at
## the pace the steps were made, not at the one the line brings them.
## A downed body is never predicted: its owner draws it like a remote one and sends nothing.

enum Role {
	INACTIVE,
	HOST,
	PREDICTED,
	REMOTE,
}

const HOST_PEER: int = 1
## Intents the host steps for one body in one physics frame; the rest wait for the next frame.
const MAX_STEPS_PER_FRAME: int = 8
## Intents the host holds for one body; older ones are dropped. As many as a client keeps, so a backlog
## after a host hitch or a cut is never cut short.
const MAX_QUEUED: int = PredictionBuffer.MAX_PENDING
## Runs of equal intents (IntentRuns) in one message: the newest unacknowledged ones. A player on the
## keys makes a few a second, so this is all of them; a stick that turns makes one a frame, and 15 lost
## messages in a row still lose no movement.
const RUNS_A_MESSAGE: int = 16
## donde-ibas: the runs in one message once the host has acknowledged nothing for QUIET_S, until it has
## caught up with what was walked meanwhile: everything. The way there may be dead while the way back is
## not, so what counts is that it has the steps, not that it is heard. Such a message goes out every
## WHOLE_EVERY frames if it is longer than the usual one, and nothing in between, because a short one that
## overtook it would leave a hole the host never fills.
const RUNS_A_WHOLE: int = PredictionBuffer.MAX_PENDING
const QUIET_S: float = 0.1
const WHOLE_EVERY: int = 3
## vuelve-a-entrar: seconds without a word from the host after which this peer's player stands still. The
## host writes every frame, so this is a line that has stopped, not a slow one; and it is what
## PredictionBuffer can replay, so a player who walks on past it would be thrown back.
const SILENCE_S: float = 2.0
## donde-ibas: how many numbers this peer and the host leave out when a player is set down on an island. A
## client never has more than this untold, so the host takes none of the steps made before, however late the
## client hears that it landed, and all of those made after.
const LANDING_SKIP: int = PredictionBuffer.MAX_PENDING
## donde-ibas: how long a player with no room for one more untold step stands still while the host is heard.
## Then this peer gives those steps up and starts afresh where the host has its player: whatever the host
## thinks of them, nobody stands there for good.
const GIVE_UP_S: float = 10.0
## No press of the interact button is known yet: the first count heard is only that.
const NO_PRESSES: int = -1
## camina-parejo: the least a friend's figure is drawn behind their body on the host, which hears of their
## steps every frame.
const HOST_LEAST_S: float = 0.02
## camina-parejo: a friend whose steps have stopped coming for this long is drawn where their body is, and so
## they are while the host runs through what they walked meanwhile.
const STOPPED_S: float = 0.4
## camina-parejo: the quickest of a friend's steps is looked for in spans this long (HostClock.span_s). Their
## game may lose steps for good (a phone that hitches), and until the clock has seen it the figure is ahead.
const OWN_SPAN_S: float = 1.0
## camina-parejo: a client takes a friend to have caught up when a state brings no more steps than the host
## has made since the last one, and this many.
const CAUGHT_UP_STEPS: int = 4

var role: Role = Role.INACTIVE
## The peer whose player this is.
var owner_peer: int = 1
## Local time in seconds, used to time host states for drawing. Tests replace it.
var clock: Callable
## sin-brincos: what time it is on the host; the session gives every body it draws its own one.
var host_clock: HostClock = HostClock.new()
## camina-parejo: what time it is in this player's own game, told by the number of the last step of theirs
## the host has taken: a friend in another house is drawn by it, on the host and on every other peer.
var own_clock: HostClock = HostClock.new()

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
## uno-se-apura: this player has done nothing at all for IdleWatch.IDLE_S. The session writes it on the host; every
## peer reads it.
var net_idle: bool = false
## The player's inventory as Inventory.to_net() writes it: the host's, shown on every peer. BagSync sends it.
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
## lo-esquivaste (HOST): how late this player's answer to what they see comes; 0 for the host's own.
var line: ReactionLine = ReactionLine.new()

## por-donde-viene-la-ola (clients): what the place this player is in does with each step this peer makes or draws ahead
## of the host's word, as the host does with its own: keep(body, from), the body where the step has taken it. A
## crossing's, for its hulls.
var keep: Callable = Callable()

## vuelve-a-entrar (PREDICTED): seconds since the host's last word on this player.
var silent_s: float = 0.0
# donde-ibas (PREDICTED): seconds since the host last acknowledged something new.
var _untold_s: float = 0.0
# donde-ibas (PREDICTED): seconds this player has stood still with no room for another step.
var _full_s: float = 0.0
# donde-ibas (PREDICTED): the newest intent made while the host acknowledged nothing; until the host has it,
# messages are whole.
var _whole_until_seq: int = 0
# donde-ibas (PREDICTED): the frames left before the next message that is whole and long.
var _next_whole: int = 0
# camina-parejo: whether `motion` holds states in the player's own time (else in the host's), and when the
# host took the last new step (on the host by `clock`, on a client by the host's steps).
var _by_steps: bool = false
var _stepped_at_s: float = -INF
# camina-parejo: whether the steps of a cut are being run through, many a frame: they tell no time. On a
# client, the friend's step and the host's in the last state.
var _catching_up: bool = false
var _ack_before: int = 0
var _host_step_before: int = 0
# camina-parejo: when the host last drew the figure.
var _drew_at_s: float = 0.0
# hasta-el-borde: how many seconds of steps the body has run through with its figure, after a cut.
var _ran_s: float = 0.0

# la-jaba-aparte: the synchronizer the bag goes in, and how often the host sends it.
var _bag_sync: MultiplayerSynchronizer
var _bag_pace: SyncPace = SyncPace.new()

# send_intents(intents: Array[PendingIntent]): hands one message to the session, oldest first,
# numbered in a row, of one time step.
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
	# Before anything draws the body, so the figure and what hangs over it have this frame's place.
	process_priority = -5
	clock = _ticks_s


func _ready() -> void:
	var sync := get_parent().get_node_or_null(^"StateSync") as MultiplayerSynchronizer
	if sync != null:
		sync.synchronized.connect(apply_host_state)
	_bag_sync = get_parent().get_node_or_null(^"BagSync") as MultiplayerSynchronizer
	if _bag_sync != null:
		_bag_sync.synchronized.connect(_take_bag)


## Which role a body gets on this peer.
static func role_for(is_server: bool, local_peer: int, owner: int) -> Role:
	if is_server:
		return Role.HOST
	if owner == local_peer:
		return Role.PREDICTED
	return Role.REMOTE


## Hands the body to the network. Call on every peer before the body enters the tree: the
## body belongs to `peer_id` (so is_multiplayer_authority() means "my player"), while its
## StateSync and BagSync stay with the host. `send` is the session's send_intents.
func attach(peer_id: int, net_role: Role, send: Callable) -> void:
	owner_peer = peer_id
	role = net_role
	_forget_motion()
	_send = send
	var body := _body()
	body.work_shown.clock = func() -> float: return float(clock.call())
	body.auto_advance = false
	# A fresh body's state, so a host state sent before the host's first frame is right.
	net_position = body.position
	body.set_multiplayer_authority(peer_id)
	for path: NodePath in [^"StateSync", ^"BagSync"]:
		var sync := body.get_node_or_null(path) as MultiplayerSynchronizer
		if sync != null:
			sync.set_multiplayer_authority(HOST_PEER, false)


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
	_untold_s = 0.0
	_full_s = 0.0
	_whole_until_seq = 0
	buffer.clear()
	line.clear()


## donde-ibas: the body has been set down at `at` on an island (IslandArrival.land, on every peer). Its steps
## up to now went somewhere else: this peer forgets them, and the host takes none that is still on its way,
## nor a press of the button among them.
func landed(at: Vector2) -> void:
	net_position = at
	motion.clear()
	buffer.clear()
	buffer.skip(LANDING_SKIP)
	if role == Role.HOST and owner_peer != MultiplayerPeer.TARGET_PEER_SERVER:
		_queue.clear()
		_last_queued_seq += LANDING_SKIP
		_presses_seen = NO_PRESSES


## vuelve-a-entrar: whether this peer waits for a host that has gone silent. Never on the host nor solo.
func waits_for_host() -> bool:
	return role == Role.PREDICTED and silent_s >= SILENCE_S


## hasta-el-borde: how many seconds of the world this body's figure has been drawn through so far, for who wants to know what
## the wind has done with it meanwhile: more than the frame's where this machine stopped. It stays as it is for a body
## that this peer steps itself, which goes by the frame.
func gone_s() -> float:
	return motion.gone_s + _ran_s


## donde-ibas: whether this peer's player stands still because the line is cut, one way or both: nothing comes
## from the host, or nothing gets there. Never on the host nor solo.
func is_cut_off() -> bool:
	return waits_for_host() or (role == Role.PREDICTED and buffer.is_full())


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
	_take_bag()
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
					_forget_motion()
				_reconcile()
		Role.REMOTE:
			_take_drawn_state()


## Client: moves a drawn body to where the host states put it at local time `now_s`.
func update_drawn_position(now_s: float) -> void:
	var body := _body()
	var from: Vector2 = body.global_position
	body.position = motion.drawn(own_clock if _by_steps else host_clock, now_s, body.position)
	# por-donde-viene-la-ola: past the host's last word it is drawn going on as it went, and a hull may lie that way.
	if role == Role.REMOTE and keep.is_valid():
		keep.call(body, from)


func _physics_process(delta: float) -> void:
	match role:
		Role.HOST:
			if owner_peer == multiplayer.get_unique_id():
				_sent_seq += 1
				var own: Array[PendingIntent] = [PendingIntent.create(_sent_seq, _body().intent, delta, _count_press(_body().intent))]
				_send_intents(own)
			_step_host(delta)
			_write_shadow()
			if _bag_sync != null:
				_bag_sync.replication_interval = _bag_pace.step(net_inventory, delta)
		Role.PREDICTED:
			silent_s += delta
			# A downed body or a captive is never predicted: its owner draws it as the host has it.
			if not _body().downed and not _body().captive:
				_predict(delta)


func _process(_delta: float) -> void:
	if role == Role.REMOTE or (role == Role.PREDICTED and (_body().downed or _body().captive)):
		update_drawn_position(clock.call())
	elif role == Role.HOST and owner_peer != multiplayer.get_unique_id():
		_draw_off(clock.call())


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
	var ran_s: float = 0.0
	while not _queue.is_empty() and steps < MAX_STEPS_PER_FRAME:
		var pending: PendingIntent = _queue.pop_front()
		_recover_press(pending, body)
		body.intent = pending.intent
		body.advance(pending.delta)
		net_ack_seq = pending.seq
		steps += 1
		ran_s += pending.delta
	if steps > 0 and owner_peer != multiplayer.get_unique_id():
		_stepped(clock.call(), _queue.is_empty())
		if _catching_up:
			_ran_s += ran_s
		else:
			_take_step(body.position)


# camina-parejo: the host took new steps of the player's at `at_s`; `caught_up` when none is left to run
# through. After a cut their count starts a new time: some were never made, or are lost for good.
func _stepped(at_s: float, caught_up: bool) -> void:
	var cut: bool = at_s - _stepped_at_s > STOPPED_S
	var ran: bool = _catching_up
	_catching_up = not caught_up and (ran or cut)
	_stepped_at_s = at_s
	if cut or (ran and not _catching_up):
		own_clock.start_again()


# camina-parejo: the body has come to `at` with the player's step `net_ack_seq`, in their own time.
func _take_step(at: Vector2) -> void:
	var made_s: float = HostClock.seconds(net_ack_seq)
	var newest_s: float = motion.states.newest_s()
	# A player who came back counts their steps from 1 again: far before the newest is a new count.
	if made_s <= newest_s and made_s > newest_s - HostClock.RESTART_S:
		return
	var first: bool = motion.states.is_empty()
	own_clock.hear(owner_peer, made_s, clock.call())
	motion.take(made_s, at)
	if first and role == Role.HOST:
		motion.settle_from(own_clock, clock.call(), at + _body().drawn_off)


# Host: a friend's figure goes along their steps at the pace they were made. While they make none (down, a
# captive, their line cut), and while they run through a cut's, it is where the body is. The camera of
# whoever watches them goes with the figure.
func _draw_off(now_s: float) -> void:
	var body := _body()
	var stopped: bool = now_s - _stepped_at_s > STOPPED_S
	if body.downed or body.captive or _catching_up or stopped:
		motion.clear()
		var before: Vector2 = body.drawn_off
		body.drawn_off *= exp(-maxf(now_s - _drew_at_s, 0.0) / NetMotion.SETTLE_S)
		if body.drawn_off.length() < NetMotion.SETTLED_PX:
			body.drawn_off = Vector2.ZERO
		motion.let_go += body.drawn_off - before
	else:
		var off: Vector2 = motion.drawn(own_clock, now_s, body.position) - body.position
		body.drawn_off = off if off.length() <= SnapshotInterpolator.JUMP_PX else Vector2.ZERO
	_drew_at_s = now_s
	body.camera.position = body.drawn_off


func _forget_motion() -> void:
	motion.clear()
	own_clock = HostClock.new()
	own_clock.least_s = HOST_LEAST_S if role == Role.HOST else HostClock.DELAY_MIN_S
	own_clock.span_s = OWN_SPAN_S
	_by_steps = false
	_catching_up = false
	_stepped_at_s = -INF
	_ack_before = 0
	_host_step_before = 0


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
	var first: bool = _presses_seen == NO_PRESSES
	_presses_seen = pending.presses
	if first:
		return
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
	if work.is_empty():
		work = WorkShown.craft_to_net(body.crafter)
	if work != net_work:
		net_work = work
	var inventory_state: Array = body.inventory.to_net()
	if inventory_state != net_inventory:
		net_inventory = inventory_state


func _predict(delta: float) -> void:
	if waits_for_host():
		return
	var body := _body()
	_untold_s += delta
	if buffer.is_full():
		# The host answers, but nothing of this player's gets there: they stand still until it does. A press
		# of the button meanwhile is counted, and goes with their next step (la-tecla-que-no-se-pierde).
		_count_press(body.intent)
		_full_s = 0.0 if net_silent else _full_s + delta
		if _full_s >= GIVE_UP_S:
			_full_s = 0.0
			landed(net_position)
			return
		_whole_until_seq = buffer.last_seq
		_send_intents(_next_message())
		return
	_full_s = 0.0
	# telefono-humilde: a phone that takes the world 30 times a second walks two steps in each.
	var steps: int = mini(HostClock.in_one(), PredictionBuffer.MAX_PENDING - buffer.size())
	var step_s: float = delta / HostClock.in_one()
	for step: int in steps:
		buffer.push(body.intent, step_s, _count_press(body.intent))
	if _untold_s >= QUIET_S:
		_whole_until_seq = buffer.last_seq
	_send_intents(_next_message())
	for step: int in steps:
		_step_ahead(body, step_s)


# The intents this frame's message carries; none for a frame that sends nothing.
func _next_message() -> Array[PendingIntent]:
	var usual: Array[PendingIntent] = IntentRuns.newest(buffer.pending(), RUNS_A_MESSAGE)
	if buffer.acked_seq >= _whole_until_seq or usual.size() == buffer.size():
		return usual
	_next_whole = (_next_whole + WHOLE_EVERY - 1) % WHOLE_EVERY
	if _next_whole != WHOLE_EVERY - 1:
		return []
	return IntentRuns.newest(buffer.pending(), RUNS_A_WHOLE)


# Client: what the host says this player carries.
func _take_bag() -> void:
	_body().inventory.from_net(net_inventory)


func _reconcile() -> void:
	var body := _body()
	if net_ack_seq > buffer.acked_seq:
		_untold_s = 0.0
	buffer.acknowledge(net_ack_seq)
	var current := body.intent
	body.position = net_position
	body.meters.energy = net_energy
	body.model.set_state(net_model_state)
	for pending: PendingIntent in buffer.pending():
		body.intent = pending.intent
		_step_ahead(body, pending.delta)
	body.intent = current


# Client: one step of this peer's own player, before the host has made it.
func _step_ahead(body: PlayerBody, step_s: float) -> void:
	var from: Vector2 = body.global_position
	body.advance(step_s, false)
	if keep.is_valid():
		keep.call(body, from)


func _take_drawn_state() -> void:
	var body := _body()
	if body.downed != net_downed:
		body.set_downed(net_downed)
	_take_drawn_place()
	body.meters.energy = net_energy
	body.movement_state = net_movement as MovementStep.Move
	body.stealth_state = net_stealth as MovementStep.Stealth


# Client: the host's place for a body it draws. A friend who walks by their own steps is drawn by them; the
# host's player, whoever is carried, led or cut off, and whoever runs through a cut's steps, by the host's.
func _take_drawn_place() -> void:
	var host_s: float = HostClock.seconds(net_step)
	if net_ack_seq != _ack_before:
		_stepped(host_s, net_ack_seq - _ack_before <= net_step - _host_step_before + CAUGHT_UP_STEPS)
	_ack_before = net_ack_seq
	_host_step_before = net_step
	var stopped: bool = host_s - _stepped_at_s > STOPPED_S
	var carried: bool = net_downed or net_dropped or _body().captive
	var by_steps: bool = role == Role.REMOTE and owner_peer != HOST_PEER and not carried and not stopped \
		and not _catching_up and net_ack_seq > 0
	var changed: bool = by_steps != _by_steps and not motion.states.is_empty()
	if changed:
		motion.clear()
	_by_steps = by_steps
	if by_steps:
		_take_step(net_position)
	else:
		motion.take(host_s, net_position)
	if changed:
		motion.settle_from(own_clock if by_steps else host_clock, clock.call(), _body().position)


func _send_intents(intents: Array[PendingIntent]) -> void:
	if _send.is_valid() and not intents.is_empty():
		_send.call(intents)


func _body() -> PlayerBody:
	return get_parent() as PlayerBody


func _ticks_s() -> float:
	return Time.get_ticks_usec() / 1000000.0
