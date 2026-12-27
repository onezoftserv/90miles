class_name HandSounds
extends Node
## las-manos-suenan: one per peer, under the run's HUD beside IslandSounds. Each frame it reads what every peer
## already holds of the players in this peer's run, and plays what their hands do, from where they are:
## - Holds that throw no chips (WorkFx plays the ones that do): as they start, while they last and as they are
##   done (HandSoundTuning.holds, by the prompt's id). A teammate's is read off the row the host sends (WorkShown).
## - This peer's own player eating, drinking, bandaging (by the action of what they use), fishing from the shore,
##   setting things down (materials in a build too), breaking a tool, losing a hat, and pressing for what will not fit
##   in the bag.
## - a-su-tiempo: anybody's float as it dips and as the line leaves the water, when it is drawn (FishingLook).
## - Anybody going under and coming up for air, lying down to sleep, or lifting, dragging and dropping a heavy find.
## - al-lado: anybody getting up again, a body dragged over the ground, a fish that reaches a friend's hands, and this
##   peer's own player pulling at what grips them.
## - A thing handed over, a branch cut in the mangrove, a flare thrown, a net over an animal, and the dominoes lock.
## - lo-callado: what did not fit in somebody's bag as it lands at their feet, a flare that burns out, a lamp that runs
##   dry on the ground or in this player's own hand, and the no to a player who asks to lie down.
## - recien-llegao: the heavy find beside a raft that sails, lifted aboard (HeavyLoads.went_aboard).
## - con-el-oido-puesto: what this player hands an animal, as it eats it; and a weapon that breaks does so as its blow is
##   seen to land (SwingArc), not at the press.
## - quien-toca-se-oye: what a friend puts in a build or in a job on the raft, as every peer's copy of it fills up; and a
##   heavy find that goes in one, or that a boatman takes for his motor, falls with its weight, once, whoever brought it.
## - cuando-toca-el-agua: anybody who goes off a cliff into the sea, as they are seen to reach it (BodyWater.plunged).
##   Whoever steps off the sand or a rock makes no splash, and on a crossing SeaSounds has it. That splash is the whole
##   of it for one who goes over with crouch held: no dive is heard with it.
## - un-no-tambien-se-oye: a no to this player's press, when the screen says one or the thing beside them only waits, and to
##   what they ask for once dead; and a drink from a friend's hand, which is a swallow and no hand-over.
## Solo and on the host a tap has done its work before this looks: the physics of a frame come first. So a press is
## judged by what the prompt offered just before it (Offer), and before the bag is read.
## The first sight of anything only seeds, and so does what changes in a player's first moments (`settle_s`): whoever
## joins, or goes on with a run, learns how everybody is a moment after seeing them. It writes nothing to the session, adds no synced property or RPC and
## draws no random number, so it never changes the simulation, and it works the same solo and offline.

const LOOK: NodePath = ^"Look"

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: HandSoundTuning = null
## Plays what this notices, around this peer's player.
var out := CueOut.new()
## This peer's interact prompt and pockets, or null (a test, a peer with no HUD).
var prompt: InteractPrompt = null
var strip: InventoryStrip = null

# One player's hold under way: its prompt, where, how long it has lasted and takes.
class Held extends RefCounted:
	var prompt_id: StringName = &""
	var at: Vector2 = Vector2.ZERO
	var lasted_s: float = 0.0
	var takes_s: float = 0.0
	var next_tick_s: float = 0.0


# What the prompt offered, as last seen with the button up: on what, its prompt, how long it asks for, the row of a bag
# with no room (BagRoom.row_key), and where. con-el-oido-puesto: and for an animal that takes what is in the hand, which
# it is, what it takes and how much of that the bag held.
# un-no-tambien-se-oye: and whether a press on it does nothing: it only says what it lacks or waits for.
class Offer extends RefCounted:
	var target: Interactable = null
	var idle: bool = false
	var prompt_id: StringName = &""
	var hold_s: float = 0.0
	var room_key: StringName = &""
	var at: Vector2 = Vector2.ZERO
	var eater: Creature = null
	var food_id: StringName = &""
	var food_count: int = 0


# quien-toca-se-oye: how many units a build holds that came out of bags, and how many heavy finds; for how many players
# it asks (0: not known yet); since when it is watched; and when what has just gone in is to be heard (INF: nothing
# has), and whether with weight.
class Build extends RefCounted:
	var bagged: int = 0
	var heavy: int = 0
	var party: int = 0
	var since_s: float = 0.0
	var due_s: float = INF
	var with_weight: bool = false

	# A raft without a job: the next one opens with nothing in it, for however many players.
	func empty() -> void:
		bagged = 0
		heavy = 0
		party = 0
		due_s = INF
		with_weight = false


# By peer: the hold under way, the way they last moved (MovementStep.Move) and rested (RestKeeper.State).
var _held: Dictionary[int, Held] = {}
var _moves: Dictionary[int, int] = {}
var _rests: Dictionary[int, int] = {}
# By peer: their health as last seen and when a blow last took some, and where a dragged body was and how far it came.
var _healths: Dictionary[int, float] = {}
var _struck_s: Dictionary[int, float] = {}
# By peer: when they stopped resting, until it is known whether they got up by themselves.
var _woke_s: Dictionary[int, float] = {}
var _hauled: Dictionary[int, Vector3] = {}
# cuando-toca-el-agua: by peer: when they were last heard to hit the water under a cliff, and when one who went off one
# (PlayerBody.fell) is heard to if their drawing has not said so by then.
var _splashed_s: Dictionary[int, float] = {}
var _splash_due_s: Dictionary[int, float] = {}
# Since when each player is here.
var _seen := ChangeWatch.new()
# The own bag as last seen: each slot's item and uses, how many fish it held, and what is due to leave it by hand.
var _slots: Array[Array] = []
var _fish: int = -1
# By peer: when a hold that fishes was last done.
var _fished_s: Dictionary[int, float] = {}
var _left_hand_s: float = -INF
var _pressed: bool = false
var _offer: Offer = null
# The press under way did its work at a tap.
var _tapped: bool = false
# con-el-oido-puesto: what was handed to an animal and may still be refused (null: nothing), and until when; and the
# seconds until a broken weapon is heard (below 0: none is).
var _handed: Offer = null
var _handed_until_s: float = -INF
var _break_in_s: float = -1.0
# Each heavy find's carriers and place, and how far it has been dragged since its last scrape; and the ones that have just
# gone aboard. quien-toca-se-oye: and since when it is seen, and when it was used up (INF: it is not; -INF: it was before).
var _loads: Dictionary[int, Dictionary] = {}
# quien-toca-se-oye: by build, or by raft for the jobs on her: what is in it. And when this player's own hands last put
# in materials, and a heavy find, and when a friend's materials were last heard.
var _builds: Dictionary[int, Build] = {}
var _own_fed_s: float = -INF
var _own_heavy_s: float = -INF
var _mate_fed_s: float = -INF
var _cuts: int = -1
# Where each flare burns, by its serial.
var _flares: Dictionary[int, Vector2] = {}
var _seen_flares: bool = false
# lo-callado: where each lamp or torch burns on the ground, and when it was last seen to.
var _lamps: Dictionary[Vector2, float] = {}
# lo-callado: what was laid on the ground since the last look, and what is falling: [the thing, held weakly, and the
# peer at whose feet]. And when this player's own fish last flopped on the sand.
var _laid: Array[WeakRef] = []
var _falling: Array[Array] = []
var _landed_s: float = -INF
# un-no-tambien-se-oye: when the last no was heard; what this dead player has asked for (Anima.Act) and by when it must be
# answered; and who drinks what a friend holds out to them, on its way there, and how much softer that is heard.
var _no_s: float = -INF
var _asked: Dictionary[int, float] = {}
var _drinker: PlayerBody = null
var _drink_db: float = 0.0
var _rest: RestKeeper = null
var _tangled: Dictionary[int, bool] = {}
var _dials: PackedInt32Array = PackedInt32Array()
var _box_open: int = -1
var _locks: DominoKeeper = null
var _body: PlayerBody = null
var _now_s: float = 0.0
var _bound: bool = false


func _init() -> void:
	name = "HandSounds"


func _process(delta: float) -> void:
	step(delta)


## Follows `run_session` from now on as `peer_id`'s player, with that peer's prompt and pockets if it has them.
func bind(run_session: CoopSession, peer_id: int, hud_prompt: InteractPrompt = null, hud_strip: InventoryStrip = null) -> void:
	session = run_session
	local_peer = peer_id
	prompt = hud_prompt
	strip = hud_strip
	if tuning == null:
		tuning = HandSoundTuning.standard()
	out.bind(run_session, peer_id)
	_seen.settle_s = tuning.settle_s
	if strip != null:
		strip.use_sent.connect(_on_use_sent)
		strip.set_down_sent.connect(_on_set_down)
		strip.give_sent.connect(_on_give_sent)
		strip.toss_sent.connect(_on_give_sent)
	session.item_handed.connect(_on_handed)
	session.item_sipped.connect(_on_sipped)
	session.anima_shown.connect(_on_answered)
	session.child_entered_tree.connect(_on_child)
	session.island_travel_requested.connect(_on_travel)
	session.pickups.child_entered_tree.connect(_on_laid)
	_bound = true
	step(0.0)


## The hat (`WornWatch.blown_off`): the wind took something this peer's player wore.
func hat_gone(_item_id: StringName) -> void:
	out.play(tuning.hat_id)


## un-no-tambien-se-oye: a press was told no (`RunHud.said_no`): heard once in `no_gap_s`, however often they press.
func refused(db_offset: float = 0.0) -> void:
	if _now_s - _no_s >= tuning.no_gap_s:
		_no_s = _now_s
		out.play(tuning.no_id, db_offset)


## un-no-tambien-se-oye: the player, dead or waiting on the next shore, has just asked the host for `act`
## (`AnimaControl.asks`).
func anima_asked(act: int) -> void:
	if not _asked.has(act):
		_asked[act] = _now_s + tuning.asked_wait_s


## One frame of reading, `delta` seconds after the last.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session):
		return
	# A hold follows its bar; what is only heard keeps the listener's time.
	_now_s += EarClock.s(delta)
	_follow_body()
	_step_press()
	_step_asked()
	var here: Dictionary[int, bool] = {}
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if not is_instance_valid(body):
			continue
		here[peer] = true
		_step_hold(peer, body, delta)
		_follow_fishing(peer, body)
		_follow_water(body)
		_step_splash(peer, body)
		_seen.observe(peer, 0.0, _now_s)
		_step_moves(peer, body)
		_step_rest(peer, body)
		_step_hauled(peer, body)
	for marks: Dictionary in [_held, _moves, _rests, _healths, _struck_s, _woke_s, _hauled, _fished_s, _splashed_s, _splash_due_s]:
		for peer: int in marks.keys():
			if not here.has(peer):
				marks.erase(peer)
	_seen.keep_only(here.keys())
	_follow_rest()
	_step_break(EarClock.s(delta))
	_step_bag()
	_step_fed()
	_step_lamps()
	_step_falls()
	_step_loads()
	_step_builds()
	_step_trail()
	_step_flares()
	_step_nets()
	_step_lock()


# How far below this player's own a sound of `peer`'s is.
func _of(peer: int) -> float:
	return 0.0 if peer == local_peer else tuning.mate_db


# What `id` is counted under when it is `peer`'s.
func _guard(peer: int, id: StringName) -> StringName:
	return &"" if peer == local_peer else CueOut.others(id)


# --- holds ----------------------------------------------------------------------------------------

func _step_hold(peer: int, body: PlayerBody, delta: float) -> void:
	var row: Array = _row_of(peer, body)
	var was: Held = _held.get(peer)
	if row.is_empty() or (was != null and was.prompt_id != StringName(row[0])):
		if was != null:
			_held.erase(peer)
			_end_hold(peer, was)
		if row.is_empty():
			return
		was = null
	var sound: HoldSound = tuning.hold_for(row[0])
	if was == null:
		was = Held.new()
		was.prompt_id = row[0]
		_held[peer] = was
		if sound != null:
			was.next_tick_s = sound.tick_every_s
			out.place(sound.start_id, row[1], _of(peer))
	was.at = row[1]
	was.takes_s = row[3]
	was.lasted_s = maxf(was.lasted_s + delta, float(row[2]))
	if sound != null and not sound.tick_id.is_empty() and was.lasted_s >= was.next_tick_s and was.lasted_s < was.takes_s:
		was.next_tick_s += sound.tick_every_s
		out.place(sound.tick_id, was.at, _of(peer))


# The hold of `peer`'s player: [prompt id, where, seconds held, seconds it takes], or [].
func _row_of(peer: int, body: PlayerBody) -> Array:
	# After a tap the prompt may time a hold of what the tap left, as the knot of a bundle: nobody is at it.
	if peer == local_peer and is_instance_valid(prompt) and not _tapped:
		var held: Interactable = prompt.held_target()
		if held != null and held.hold_time_for(body) > 0.0:
			return [held.prompt_id_for(body), held.global_position, 0.0, held.hold_time_for(body)]
	var row: Array = WorkShown.to_net(body.interaction_hold, body)
	if row.is_empty() and peer != local_peer and body.work_shown.active():
		var shown: WorkShown = body.work_shown
		return [shown.prompt_id, shown.at, shown.fraction() * shown.duration_s, shown.duration_s]
	return row


func _end_hold(peer: int, held: Held) -> void:
	var near_s: float = tuning.done_within_s if peer == local_peer else tuning.mate_done_within_s
	if held.takes_s - held.lasted_s > near_s:
		return
	var sound: HoldSound = tuning.hold_for(held.prompt_id)
	if sound != null:
		out.place(sound.done_id, held.at, _of(peer))
	if tuning.fishing_prompts.has(held.prompt_id):
		_fished_s[peer] = _now_s
	else:
		_fished_s.erase(peer)


# Listens to what the drawing of this player's line tells.
func _follow_fishing(peer: int, body: PlayerBody) -> void:
	var look := body.get_node_or_null(LOOK) as PlayerLook
	if look == null or look.hands.fishing.float_dipped.is_connected(_on_dipped):
		return
	look.hands.fishing.float_dipped.connect(_on_dipped.bind(peer))
	look.hands.fishing.splashed.connect(_on_line_splashed.bind(peer, look.hands.fishing))


func _on_dipped(at: Vector2, peer: int) -> void:
	out.place(tuning.dip_id, at, _of(peer))


# The cast has its own plop (the hold's start), and so do the net and the spear: this is the line coming back.
func _on_line_splashed(at: Vector2, peer: int, fishing: FishingLook) -> void:
	if fishing.kind == FishingLook.Kind.LINE and fishing.ended_s >= 0.0:
		out.place(tuning.line_out_id, at, _of(peer))


# --- bodies ---------------------------------------------------------------------------------------

# cuando-toca-el-agua: listens to how this player is drawn to go into the water, and to the word that they fell.
func _follow_water(body: PlayerBody) -> void:
	var water: BodyWater = BodyWater.of(body)
	if water != null and not water.plunged.is_connected(_on_plunged):
		water.plunged.connect(_on_plunged.bind(body))
	if not body.fell.is_connected(_on_fell):
		body.fell.connect(_on_fell.bind(body))


func _on_plunged(_at: Vector2, hard: bool, body: PlayerBody) -> void:
	if hard and is_instance_valid(session) and is_instance_valid(body):
		_splash(session.peer_of(body), body)


# A guest may be told that somebody fell after they were seen to.
func _on_fell(body: PlayerBody) -> void:
	var peer: int = session.peer_of(body) if is_instance_valid(session) and is_instance_valid(body) else 0
	if peer > 0 and _now_s - float(_splashed_s.get(peer, -INF)) > tuning.splash_late_s:
		_splash_due_s[peer] = _now_s + tuning.splash_late_s


# The fall may be their last: whoever goes down is heard to (AlarmSounds), and nothing splashes over that.
func _step_splash(peer: int, body: PlayerBody) -> void:
	if not _splash_due_s.has(peer) or _now_s < _splash_due_s[peer]:
		return
	if body.downed or body.meters.dead:
		_splash_due_s.erase(peer)
	else:
		_splash(peer, body)


func _splash(peer: int, body: PlayerBody) -> void:
	_splash_due_s.erase(peer)
	if peer <= 0 or body.left_island or Crossing.ridden_by(session, peer) != null:
		return
	_splashed_s[peer] = _now_s
	out.place(tuning.fall_in_id, body.global_position, _of(peer), 0.0, 1.0, _guard(peer, tuning.fall_in_id))


func _step_moves(peer: int, body: PlayerBody) -> void:
	var now: int = int(body.movement_state)
	var was: int = _moves.get(peer, now)
	_moves[peer] = now
	if now == was or body.left_island or not _seen.settled(peer, _now_s) or _falls_in(peer, body):
		return
	if now == MovementStep.Move.DIVE:
		out.place(tuning.dive_id, body.global_position, _of(peer))
	elif was == MovementStep.Move.DIVE:
		out.place(tuning.surface_id, body.global_position, _of(peer))


# cuando-toca-el-agua: whether this player is in the air on the way to a splash that is heard. With crouch held they are
# under the water to the rules already, and one splash says both.
func _falls_in(peer: int, body: PlayerBody) -> bool:
	var water: BodyWater = BodyWater.of(body)
	return _splash_due_s.has(peer) or (water != null and water.passage.aloft() and water.passage.hard)


func _step_rest(peer: int, body: PlayerBody) -> void:
	var now: int = body.rest_state
	var was: int = _rests.get(peer, now)
	_rests[peer] = now
	var health: float = body.meters.health
	if _healths.get(peer, health) - health >= HurtCues.tuning().change_margin:
		_struck_s[peer] = _now_s
	_healths[peer] = health
	if now != RestKeeper.State.AWAKE:
		_woke_s.erase(peer)
	if now != was and _seen.settled(peer, _now_s):
		if was == RestKeeper.State.AWAKE and now != RestKeeper.State.DOMINO:
			out.place(tuning.lie_down_id, body.global_position, _of(peer))
		elif now == RestKeeper.State.AWAKE and was != RestKeeper.State.DOMINO:
			_woke_s[peer] = _now_s
	# A guest is told at once that somebody is up, and with the next state of the host's what woke them.
	if _woke_s.has(peer) and _now_s - _woke_s[peer] >= tuning.get_up_after_s:
		if _gets_up(peer, body):
			out.place(tuning.get_up_id, body.global_position, _of(peer), 0.0, 1.0, _guard(peer, tuning.get_up_id))
		_woke_s.erase(peer)


# Whether whoever has just woken got up on their own feet, and not under a blow, which is heard already.
func _gets_up(peer: int, body: PlayerBody) -> bool:
	# A body is down that has fallen, is dead or was given up.
	if body.left_island or body.captive or body.taken or body.downed:
		return false
	return float(_struck_s.get(peer, -INF)) < _woke_s[peer] - tuning.struck_within_s


# A friend who is down, or a player who is gone, pulled over the ground by the arms. A soldier leads a captive by the
# same handle: that one walks. Over water, and on a deck, there is nothing for the body to slide on.
func _step_hauled(peer: int, body: PlayerBody) -> void:
	if body.movement_state != MovementStep.Move.DRAGGED or body.captive or body.taken or body.left_island:
		_hauled.erase(peer)
		return
	var at: Vector2 = body.global_position
	# The first pull is heard as it starts.
	var was: Vector3 = _hauled.get(peer, Vector3(at.x, at.y, tuning.haul_step_px))
	var moved: float = at.distance_to(Vector2(was.x, was.y))
	var far: float = was.z + (moved if moved < tuning.drag_jump_px else 0.0)
	if moved > 0.0 and moved < tuning.drag_jump_px and far >= tuning.haul_step_px and _seen.settled(peer, _now_s):
		far = 0.0
		if _on_ground(peer, body):
			out.place(tuning.haul_id, at)
	_hauled[peer] = Vector3(at.x, at.y, far)


func _on_ground(peer: int, body: PlayerBody) -> bool:
	if Crossing.ridden_by(session, peer) != null:
		return false
	return body.terrain == null or not TerrainQuery.is_water(body.terrain.terrain_at(body.cell()))


# --- a friend's catch -----------------------------------------------------------------------------

# A fish on its way to somebody's hands (TakeFly): heard as it gets there. un-no-tambien-se-oye: and so is a drink.
func _on_child(node: Node) -> void:
	var fly := node as TakeFly
	if fly == null:
		return
	if fly.fished:
		fly.arrived.connect(_on_caught)
	elif _drinker != null and fly.target == _drinker:
		fly.arrived.connect(_on_drunk.bind(_drink_db))
		_drinker = null


# This peer's own catch is told by the bag it goes into. A cup dipped in the sea flies the same way and is no fish:
# only somebody who has just fished has caught one.
func _on_caught(target: Node2D) -> void:
	var body := target as PlayerBody
	var peer: int = session.peer_of(body) if body != null and is_instance_valid(session) else 0
	if peer <= 0 or peer == local_peer or not _has_fished(peer):
		return
	_fished_s.erase(peer)
	out.place(tuning.landed_id, body.global_position, _of(peer), 0.0, 1.0, _guard(peer, tuning.landed_id))


# Whether the last hold `peer`'s player finished was a fishing one, just now. It may still be shown for a moment when
# the fish is already there: the two come over the network apart.
func _has_fished(peer: int) -> bool:
	var held: Held = _held.get(peer)
	if held != null and held.takes_s - held.lasted_s <= tuning.mate_done_within_s:
		return tuning.fishing_prompts.has(held.prompt_id)
	return _now_s - float(_fished_s.get(peer, -INF)) <= tuning.landed_within_s


func _follow_rest() -> void:
	var rest := session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	if rest != _rest:
		_rest = rest
		if rest != null:
			rest.noted.connect(_on_rest_noted)


# lo-callado: a line that says no is the answer to a press. The same line can also get a sleeper up (thirst), and
# they are still lying down when they are told: that one is no refusal.
func _on_rest_noted(note: int) -> void:
	if tuning.no_rest_notes.has(note) and is_instance_valid(_body) and _body.rest_state == RestKeeper.State.AWAKE:
		out.play(tuning.no_rest_id)


# --- this player's bag ----------------------------------------------------------------------------

func _follow_body() -> void:
	var body: PlayerBody = session.body(local_peer)
	if body == _body:
		return
	if is_instance_valid(_body) and _body.fished.is_connected(_on_fished):
		_body.fished.disconnect(_on_fished)
	if is_instance_valid(_body) and _body.fed_site.is_connected(_on_fed_site):
		_body.fed_site.disconnect(_on_fed_site)
	_body = body
	_slots.clear()
	_fish = -1
	_handed = null
	_break_in_s = -1.0
	if is_instance_valid(_body):
		_body.fished.connect(_on_fished)
		_body.fed_site.connect(_on_fed_site)


func _step_bag() -> void:
	if not is_instance_valid(_body) or _body.inventory == null:
		return
	var bag: Inventory = _body.inventory
	var fish: int = bag.count_id(Spoilage.tuning().cast_item_id)
	if _fish >= 0 and fish > _fish and _now_s - float(_fished_s.get(local_peer, -INF)) <= tuning.landed_within_s:
		_fished_s.erase(local_peer)
		_landed_s = _now_s
		out.play(tuning.landed_id)
	_fish = fish
	if _may_leave_whole():
		_left_hand_s = _now_s
	var now: Array[Array] = []
	for slot: InventorySlot in bag.slots:
		now.append([slot.item_id, slot.uses_left])
	if _slots.size() == now.size() and _slots != now and _now_s - _left_hand_s > 1.0:
		for i: int in now.size():
			if _worn_out(bag, _slots[i], now):
				_break_in_s = _blow_in_s()
				if _break_in_s <= 0.0:
					_crack()
				break
			if _burnt_out(bag, _slots[i], now):
				out.play(tuning.light_out_id)
				break
	_slots = now


# con-el-oido-puesto: how long the blow this player is striking still takes to land, as it is drawn: what breaks in the
# hand breaks on what it struck. 0 with none: a tool worn out at work, or a guest told of it after the stroke.
func _blow_in_s() -> float:
	var left_s: float = 0.0
	for node: Node in _body.get_children():
		var arc := node as SwingArc
		if arc != null and not arc.is_queued_for_deletion():
			left_s = maxf(left_s, arc.blow_in_s())
	return left_s


func _step_break(delta: float) -> void:
	if _break_in_s < 0.0:
		return
	_break_in_s -= delta
	if _break_in_s <= 0.0:
		_crack()


func _crack() -> void:
	_break_in_s = -1.0
	out.play(tuning.broke_id)


# con-el-oido-puesto: an animal eats what it was handed once that has left the bag, on the host at once and for a guest
# when the host's word comes. One that would not have it (the old crocodile just driven off) says nothing, nor does it
# when the player then does something else with the food: eats it, sets it down, gives it to a friend.
func _step_fed() -> void:
	if _handed == null:
		return
	if _now_s > _handed_until_s or not is_instance_valid(_handed.eater) or not is_instance_valid(_body) or _body.inventory == null:
		_handed = null
	elif _body.inventory.count_id(_handed.food_id) < _handed.food_count:
		var data: CreatureData = _handed.eater.data
		out.place(data.fed_sound_id, _handed.eater.global_position, 0.0, 0.0, data.fed_pitch)
		_handed = null
	elif local_peer == CoopSession.HOST_ID:
		# Here the press has been answered by now: what leaves the bag later goes somewhere else.
		_handed = null


# Whether a tool can go from this player's bag now without wearing out: at a window (the raft's locker, a trade), in
# the guards' hands, down, dead or overboard.
func _may_leave_whole() -> bool:
	if _body.captive or _body.taken or _body.meters.downed or _body.meters.dead or get_tree().get_node_count_in_group(HudHoldPanel.OPEN_GROUP) > 0:
		return true
	var crossing: Crossing = Crossing.ridden_by(session, local_peer)
	return crossing != null and crossing.rider_state(local_peer) == Crossing.Rider.IN_WATER


# Whether the tool that was in a slot, on its last use, is nowhere in the bag any more.
func _worn_out(bag: Inventory, was: Array, now: Array[Array]) -> bool:
	if StringName(was[0]).is_empty() or int(was[1]) != 1:
		return false
	var item: ItemData = bag.item_for(was[0])
	if item == null or item.durability <= 1 or (item.capabilities.is_empty() and item.weapon_class == ItemData.WeaponClass.NONE):
		return false
	return not now.has(was)


# lo-callado: whether the light that was in a slot, on its last use, has burnt it. A lamp leaves an empty one behind:
# one that went into something built, as the raft's own light, does not.
func _burnt_out(bag: Inventory, was: Array, now: Array[Array]) -> bool:
	if int(was[1]) != 1 or LightTuning.standard().kind_of(was[0]) == null or now.has(was):
		return false
	var empty: StringName = bag.item_for(was[0]).remainder_item_id
	return empty.is_empty() or _slots_of(now, empty) > _slots_of(_slots, empty)


static func _slots_of(seen: Array[Array], id: StringName) -> int:
	return seen.filter(func(slot: Array) -> bool: return slot[0] == id).size()


func _on_fished(line_key: StringName) -> void:
	_fished_s.erase(local_peer)
	if line_key == HandWork.NO_ROOM:
		_landed_s = _now_s
	out.play(tuning.landed_id if line_key == HandWork.NO_ROOM else tuning.nothing_id)


func _on_use_sent(slot: int, use_index: int, _target_peer: int) -> void:
	_handed = null
	if not is_instance_valid(_body) or slot < 0 or slot >= _slots.size():
		return
	# The host may have spent it already: what was in the slot is what was used.
	var item: ItemData = _body.inventory.item_for(_slots[slot][0]) if not StringName(_slots[slot][0]).is_empty() else null
	if item == null or use_index < 0 or use_index >= item.uses.size():
		return
	# All a light is used for is to be set down: it leaves the hand burning, once the use is over.
	if LightTuning.standard().kind_of(item.id) != null:
		_left_hand_s = _now_s + item.uses[use_index].time_s
	out.play(tuning.use_ids.get(int(item.uses[use_index].action), &""))


func _on_set_down(_slot: int) -> void:
	_left_hand_s = _now_s
	_handed = null
	# bota-algo: at sea it falls in the water, which SeaSigns plays for everybody.
	if not strip.at_sea():
		out.play(tuning.set_down_id)


# primero-el-remiendo: materials going in a build are set down like anything else that leaves the bag. quien-toca-se-oye:
# a heavy find among them is the one that is heard.
func _on_fed_site(units: Dictionary[StringName, int]) -> void:
	if units.is_empty():
		return
	_left_hand_s = _now_s
	_own_fed_s = _now_s
	if units.keys().any(HeavyLoads.is_heavy):
		_own_heavy_s = _now_s
		out.play(tuning.drop_id)
	else:
		out.play(tuning.set_down_id)


func _on_give_sent(_slot: int, _target_peer: int) -> void:
	_left_hand_s = _now_s
	_handed = null


# Every peer: one player handed something to another.
func _on_handed(from_peer: int, to_peer: int, _item_id: StringName) -> void:
	var giver: PlayerBody = session.body(from_peer)
	if is_instance_valid(giver):
		out.place(tuning.hand_over_id, giver.global_position, 0.0 if to_peer == local_peer else _of(from_peer))


# un-no-tambien-se-oye: every peer: one player drinks what another holds out, or throws from further than a hand reaches.
# Nothing changes hands: the swallow is heard when the cup is there (`_on_child`, told in the same breath).
func _on_sipped(from_peer: int, to_peer: int, _item_id: StringName) -> void:
	var giver: PlayerBody = session.body(from_peer)
	_drinker = session.body(to_peer)
	if not is_instance_valid(giver) or not is_instance_valid(_drinker):
		_drinker = null
		return
	_drink_db = 0.0 if from_peer == local_peer or to_peer == local_peer else tuning.mate_db
	if giver.global_position.distance_to(_drinker.global_position) > PlayerBody.HOLD_REACH_PX:
		out.place(tuning.thrown_id, giver.global_position, _drink_db)


func _on_drunk(target: Node2D, db_offset: float) -> void:
	out.place(tuning.sip_id, target.global_position, db_offset)


# The own player's press: a thing done at a tap is heard at once, and so is one the bag has no room for. What is on
# offer once the press is seen may be what the tap has left: the way to take the thing back.
func _step_press() -> void:
	var down: bool = is_instance_valid(_body) and _body.intent != null and _body.intent.interact_held
	var fresh: bool = down and not _pressed
	_pressed = down
	if not down:
		_tapped = false
		_offer = _offer_now()
		return
	# The prompt names no thing while something holds them: each pull is an answer to the press alone.
	if fresh and _body.gripped:
		if not _body.meters.downed and not _body.meters.dead:
			out.play(tuning.tug_id)
		return
	if not fresh or _offer == null or not is_instance_valid(prompt):
		return
	if _offer.eater != null:
		_handed = _offer
		_handed_until_s = _now_s + tuning.fed_within_s
	# It may be gone with the press, but it is not another thing.
	if is_instance_valid(prompt.target) and prompt.target != _offer.target:
		return
	_tapped = _offer.hold_s <= 0.0
	# What goes into the dug pit is in the pit, and so it is with an open bundle and the cooler.
	if tuning.stow_prompts.has(_offer.prompt_id):
		_left_hand_s = _now_s
	if _offer.idle:
		refused()
		return
	if not _offer.room_key.is_empty() and _offer.room_key != BagRoom.SIP_KEY:
		out.play(tuning.no_room_id)
		return
	if not _tapped:
		return
	var sound: HoldSound = tuning.hold_for(_offer.prompt_id)
	if sound != null:
		out.place(sound.done_id if not sound.done_id.is_empty() else sound.tick_id, _offer.at)


# un-no-tambien-se-oye: what the dead ask for is seen by all, or by nobody: then it was too soon, too far or for nothing.
func _step_asked() -> void:
	for act: int in _asked.keys():
		if _now_s >= _asked[act]:
			_asked.erase(act)
			refused(tuning.asked_no_db)


func _on_answered(peer_id: int, act: int, _at: Vector2, _to: Vector2) -> void:
	if peer_id == local_peer:
		_asked.erase(act)


func _offer_now() -> Offer:
	if not is_instance_valid(_body) or not is_instance_valid(prompt):
		return null
	var offer := Offer.new()
	if not is_instance_valid(prompt.target):
		offer.idle = prompt.only_waits()
		return offer if offer.idle else null
	offer.target = prompt.target
	offer.prompt_id = offer.target.prompt_id_for(_body)
	offer.hold_s = offer.target.hold_time_for(_body)
	offer.room_key = BagRoom.row_key(offer.target, _body)
	offer.at = offer.target.global_position
	offer.idle = _is_idle(offer)
	var food: ItemData = ToolVerbs.held_item(_body) if tuning.fed_prompts.has(offer.prompt_id) else null
	if food != null:
		offer.eater = offer.target.get_parent() as Creature
		offer.food_id = food.id
		offer.food_count = _body.inventory.count_id(food.id)
	return offer


# un-no-tambien-se-oye: whether a press on what is offered does nothing now: its words only say what is missing, or why
# the animal would take no notice (Creature.wait_key). A bucket that comes up while they hold on gives its cup.
func _is_idle(offer: Offer) -> bool:
	if tuning.idle_prompts.has(offer.prompt_id):
		var well := offer.target as Well
		return well == null or offer.prompt_id != Well.PROMPT_WAIT or well.wait_s > offer.hold_s
	var animal := offer.target.get_parent() as Creature
	return animal != null and not animal.wait_key(_body).is_empty()


# --- heavy finds ----------------------------------------------------------------------------------

func _step_loads() -> void:
	var keeper: HeavyLoads = HeavyLoads.of(session)
	if keeper != null and not keeper.went_aboard.is_connected(_on_aboard):
		keeper.went_aboard.connect(_on_aboard)
	var npcs: NpcKeeper = NpcKeeper.of(session)
	if npcs != null and npcs.boatmen != null and not npcs.boatmen.job_changed.is_connected(_on_boatmans_parts):
		npcs.boatmen.job_changed.connect(_on_boatmans_parts.bind(npcs.boatmen))
	var seen: Dictionary[int, bool] = {}
	for find: HeavyLoad in keeper.loads if keeper != null else []:
		if not is_instance_valid(find):
			continue
		var key: int = find.get_instance_id()
		seen[key] = true
		var at: Vector2 = find.global_position
		var was: Dictionary = _loads.get(key, {})
		var held: bool = not find.carriers.is_empty()
		if was.is_empty():
			_loads[key] = {"held": held, "at": at, "far": 0.0, "since": _now_s, "used": -INF if find.consumed else INF}
			continue
		if find.consumed and float(was["used"]) == INF:
			was["used"] = _now_s
		if held != bool(was["held"]):
			# One that went in a build is heard as what it went into fills up (`_step_builds`), and one that a boatman took
			# as he is said to have it (`_on_boatmans_parts`).
			if held or not find.consumed or was.has("aboard"):
				out.place(tuning.lift_id if held else tuning.drop_id, at)
			was["far"] = 0.0
		elif held:
			var moved: float = at.distance_to(was["at"])
			was["far"] = float(was["far"]) + (moved if moved < tuning.drag_jump_px else 0.0)
			if float(was["far"]) >= tuning.drag_step_px:
				was["far"] = 0.0
				out.place(tuning.drag_id, at)
		was["held"] = held
		was["at"] = at
	_prune(_loads, seen)


# recien-llegao: a heavy find beside a raft that sails is lifted aboard. One still in somebody's hands is put down
# there instead, which is heard as it is.
func _on_aboard(find: HeavyLoad) -> void:
	if find.carriers.is_empty():
		out.place(tuning.lift_id, find.global_position)
	elif _loads.has(find.get_instance_id()):
		_loads[find.get_instance_id()]["aboard"] = true


# quien-toca-se-oye: a boatman has been given parts. A heavy find that has just been used up is among them, off the ground or
# out of somebody's hands (BoatmanKeeper.talk): every peer is told that first. When it makes his motor run, the motor is what
# is heard (WorldSounds). Whoever has just come is told of both too, a moment after they first see the find.
func _on_boatmans_parts(npc_id: StringName, boatmen: BoatmanKeeper) -> void:
	var keeper: HeavyLoads = HeavyLoads.of(session)
	if keeper == null or boatmen.fixed_of(npc_id):
		return
	for find: HeavyLoad in keeper.loads:
		var was: Dictionary = _loads.get(find.get_instance_id(), {})
		if not find.consumed or was.is_empty() or _now_s - float(was["since"]) < tuning.settle_s:
			continue
		# The look after it was told may have come first (INF: it has not).
		if _now_s - float(was["used"]) <= tuning.fed_after_s:
			out.place(tuning.drop_id, find.global_position)
			return


# --- builds ---------------------------------------------------------------------------------------

# quien-toca-se-oye: a build with more in it than a look ago was fed. The first look at one only seeds, and on a guest that
# is the host's first word of it. A raft is watched from before there is a job on her: what a friend opens one with is news,
# and what lay in it for whoever has just come is not.
func _step_builds() -> void:
	var seen: Dictionary[int, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site == null or site.recipe == null or site.is_queued_for_deletion() or site.multiplayer != session.multiplayer:
			continue
		var job := site as RaftJob
		var on_raft: bool = job != null and is_instance_valid(job.raft)
		var key: int = job.raft.get_instance_id() if on_raft else site.get_instance_id()
		seen[key] = true
		if site.built or not site.holds_state():
			continue
		var fresh: bool = not _builds.has(key)
		var build: Build = _build(key)
		if _fills(build, site):
			if fresh or (on_raft and _now_s - build.since_s < tuning.settle_s):
				build.with_weight = false
			else:
				build.due_s = minf(build.due_s, _now_s + (0.0 if local_peer == CoopSession.HOST_ID else tuning.fed_after_s))
		if _now_s >= build.due_s:
			_tell_fed(build, site.global_position)
	var raft := session.get_node_or_null(Objective.RAFT_NAME) as Raft
	if raft != null and raft.job == null:
		seen[raft.get_instance_id()] = true
		_build(raft.get_instance_id()).empty()
	_prune(_builds, seen)


func _build(key: int) -> Build:
	if not _builds.has(key):
		_builds[key] = Build.new()
		_builds[key].since_s = _now_s
	return _builds[key]


# `build` holds what `site` does from here on: whether somebody has put more in it.
func _fills(build: Build, site: BuildSite) -> bool:
	var bagged: int = 0
	var heavy: int = 0
	for id: StringName in site.deposited:
		if HeavyLoads.is_heavy(id):
			heavy += site.deposited[id]
		else:
			bagged += site.deposited[id]
	for tag: int in site.tags_deposited:
		bagged += site.tags_deposited[tag]
	# For another number of players a guest's copy shows another share of what is in it, and nobody put that in.
	var fuller: bool = (build.party == 0 or site.party == build.party) and (bagged > build.bagged or heavy > build.heavy)
	build.with_weight = build.with_weight or (fuller and heavy > build.heavy)
	build.bagged = bagged
	build.heavy = heavy
	build.party = site.party
	return fuller


# A friend's hands put it in, unless this player's own have just done the same.
func _tell_fed(build: Build, at: Vector2) -> void:
	var with_weight: bool = build.with_weight
	build.due_s = INF
	build.with_weight = false
	if _now_s - (_own_heavy_s if with_weight else _own_fed_s) <= tuning.own_fed_s:
		return
	if with_weight:
		out.place(tuning.drop_id, at, 0.0, 0.0, 1.0, CueOut.others(tuning.drop_id))
	elif _now_s - _mate_fed_s >= tuning.fed_gap_s:
		_mate_fed_s = _now_s
		out.place(tuning.set_down_id, at, tuning.mate_db, 0.0, 1.0, CueOut.others(tuning.set_down_id))


# --- around ---------------------------------------------------------------------------------------

func _step_trail() -> void:
	var trail: TrochaKeeper = TrochaKeeper.of(session)
	var now: int = trail.cut_cells.size() if trail != null else -1
	# One more is a branch cut just now; many at once are a joiner told of the whole trail.
	if _cuts >= 0 and now > _cuts and now - _cuts <= 3:
		var cell: Vector2i = trail.cut_cells.keys()[now - 1]
		out.place(tuning.cut_id, session.to_global(IslandLayout.cell_center(cell)))
	_cuts = now


func _step_flares() -> void:
	var keeper: LightKeeper = LightKeeper.of(session)
	if keeper == null:
		_seen_flares = false
		return
	var burning: Dictionary[int, Vector2] = {}
	for mark: Array in keeper.flare_marks():
		var serial: int = mark[0]
		burning[serial] = session.to_global(mark[1])
		if _seen_flares and not _flares.has(serial):
			out.place(tuning.flare_id, burning[serial])
	if _seen_flares:
		for serial: int in _flares:
			if not burning.has(serial):
				out.place(tuning.light_out_id, _flares[serial])
	_flares = burning
	_seen_flares = true


# An island left behind takes its flares and all that was falling there in silence.
func _on_travel(_island_id: StringName, _arrivals: Dictionary, _raft_integrity: float, _index: int, _island_hash: String) -> void:
	_seen_flares = false
	_lamps.clear()
	_laid.clear()
	_falling.clear()


func _on_laid(node: Node) -> void:
	if node is WorldItem:
		_laid.append(weakref(node))


# lo-callado: a lamp that runs dry on the ground is gone, and the empty one lies in its place: every peer sees that. A
# torch leaves nothing behind, as if somebody had picked it up, so it is not told.
func _step_lamps() -> void:
	for ref: WeakRef in _laid:
		var item := ref.get_ref() as WorldItem
		if item == null or item.fly_from.is_finite() or not _is_spent_light(item.item_id):
			continue
		for at: Vector2 in _lamps.keys():
			if at.distance_to(item.global_position) < 1.0:
				_lamps.erase(at)
				out.place(tuning.light_out_id, at)
	for at: Vector2 in _lamps.keys():
		if _now_s - _lamps[at] > tuning.lamp_gone_s:
			_lamps.erase(at)
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == LightSpot.Source.GROUND:
			_lamps[spot.global_position] = _now_s


# Whether `id` is what a light of the ground leaves behind.
func _is_spent_light(id: StringName) -> bool:
	for kind: LightKind in LightTuning.standard().kinds:
		var light := GameState.content.get_entry(&"items", kind.item_id) as ItemData if kind.burns_on_ground else null
		if light != null and light.remainder_item_id == id:
			return true
	return false


# lo-callado: what is dropped for want of room (Inventory.overflowed, on the host) is laid at the player's own feet,
# out of their own hands (PlayerBody). A thing set down flies from there too, to the very feet where there is no free
# spot (SetDown), but it says so, and was heard as it left the hand. Several at once are one thump.
func _step_falls() -> void:
	for ref: WeakRef in _laid:
		var item := ref.get_ref() as WorldItem
		if item != null and _seen.settled(local_peer, _now_s) and _slipped(item):
			_falling.append([ref, _whose_feet(item.global_position)])
	_laid.clear()
	var heard: bool = false
	for i: int in range(_falling.size() - 1, -1, -1):
		var item := (_falling[i][0] as WeakRef).get_ref() as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.fly_left_s > 0.0:
			continue
		var peer: int = _falling[i][1]
		_falling.remove_at(i)
		# Picked up before it was down; or this player's own fish, whose flop was heard as it came out.
		if item == null or item.is_queued_for_deletion() or heard or (peer == local_peer and _is_fresh_fish(item)):
			continue
		heard = true
		out.place(tuning.set_down_id, item.global_position, _of(peer) + tuning.fell_db)


func _slipped(item: WorldItem) -> bool:
	return item.fly_left_s > 0.0 and not item.set_down and not item.thrown and item.fly_from.is_equal_approx(item.position + PlayerBody.HANDS_PX)


func _is_fresh_fish(item: WorldItem) -> bool:
	return item.item_id == Spoilage.tuning().cast_item_id and _now_s - _landed_s <= tuning.landed_within_s


# The peer whose player stands nearest `at`.
func _whose_feet(at: Vector2) -> int:
	var nearest: int = local_peer
	var least: float = INF
	for peer: int in session.peer_ids():
		var body: PlayerBody = session.body(peer)
		if is_instance_valid(body) and body.global_position.distance_to(at) < least:
			least = body.global_position.distance_to(at)
			nearest = peer
	return nearest


func _step_nets() -> void:
	var seen: Dictionary[int, bool] = {}
	var fell: bool = false
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.is_queued_for_deletion():
			continue
		var key: int = creature.get_instance_id()
		seen[key] = true
		# One net over three thieves is one net.
		if creature.tangled and not _tangled.get(key, creature.tangled) and not fell:
			fell = true
			out.place(tuning.net_id, creature.global_position)
		_tangled[key] = creature.tangled
	_prune(_tangled, seen)


func _step_lock() -> void:
	var npcs: NpcKeeper = NpcKeeper.of(session)
	var locks: DominoKeeper = npcs.locks if npcs != null else null
	if locks != _locks:
		if is_instance_valid(_locks) and _locks.scored.is_connected(_on_scored):
			_locks.scored.disconnect(_on_scored)
		_locks = locks
		_box_open = -1
		if _locks != null:
			_locks.scored.connect(_on_scored)
	if _locks == null:
		return
	var box: DominoBox = _locks.box()
	var open: int = (1 if box.opened else 0) if box != null else -1
	if _box_open == 0 and open == 1:
		out.place(tuning.open_id, box.global_position)
	_box_open = open
	if _locks.panel == null or not is_instance_valid(_locks.panel) or not _locks.panel.is_open():
		# Opened again it starts from nought: nobody turned it back.
		_dials.clear()
		return
	var dials: PackedInt32Array = _locks.panel.dials
	if dials != _dials and dials.size() == _dials.size():
		out.play(tuning.dial_id)
	_dials = dials.duplicate()


func _on_scored(in_place: int, _out_of_place: int) -> void:
	var dials: int = _locks.panel.dials.size() if is_instance_valid(_locks) and is_instance_valid(_locks.panel) else 0
	if dials == 0 or in_place < dials:
		out.play(tuning.wrong_id)


func _prune(marks: Dictionary, seen: Dictionary[int, bool]) -> void:
	for key: int in marks.keys():
		if not seen.has(key):
			marks.erase(key)
