class_name CreatureSounds
extends Node
## la-bulla: one per peer, under the run's HUD beside RunSounds and PatrolCues. Each frame it reads
## state this peer already holds and plays the world's newer cues, placed (louder near the local
## player, from the side they are on, nothing beyond CreatureSoundTuning.hear_tiles):
## - A creature's own voice, from its CreatureData "Sounds" group and its synced fields: a hit as its
##   `hit_serial` grows (its hurt sound, else the tuning's default), a tell as its `windup` starts, a
##   cry as its state turns to one its `state_sound_ids` names (the moray rising, the shark's
##   strike, the jellyfish's sting, the picúas darting, the tiger driven off); el-griterio: a bark as
##   its `voice_serial` grows (the stray dog).
## - la-guardia-y-los-bichos: a loop while its state is one its `state_loop_ids` names (the raid crabs marching, a
##   crocodile's grip), from the nearest that has it.
## - el-ambiente: two knocks as every BuildPuff appears (a build finished; not the half-built raft's, `half`).
## - A swing as every SwingArc appears, and a puff as every DeathPuff of an animal appears (los-rincones: a thing that came apart clatters, or goes
##   with the water in the hurricane); a creature that
##   vanished beside a puff is the one that died there and its death sound plays too.
## - a-su-tiempo: what a swing does is heard when its stroke is seen to land (SwingArc.until_blow), and not on the tick
##   the host counted it: the whoosh as the arm crosses, then the hurt and the death. And what an animal's drawing
##   tells as it is drawn (CreatureLook, FallenLook): jaws that shut, wings that lift or land, a dive's splash, feet
##   that brake, a body that comes down. cuando-toca-el-agua: and a shark's rush at a swimmer (HunterSwim). The one that
##   only stands for a crossing's pass says nothing of that, for the pass does (SeaSigns): it is hurt, and it dies.
## - A boss's sting as its bar first shows for this player, and a roar as it turns enraged. con-el-oido-puesto: the sting
##   once for each boss, and again only after its bar has been away a good while; the roar only from one that can be
##   furious (its bar has a line for it), as the blow that did it is seen to land.
## - con-el-oido-puesto: a creature asleep whose data says so snores now and then (CreatureData.asleep_sound_id).
## - A sighting's call as its carrier shows off the beach, and the turtle's care (the net cut, each
##   fish fed); a raft stove catching. con-el-corazon-en-la-boca: a boat bailed out sounds like a job done and one tied
##   down against the hurricane like its rope, and one the hurricane took is heard to go.
## - la-botija: a noise the host told every peer of (CoopSession.noise_heard), as the sound the
##   tuning's `noise_sound_ids` names for its source (the botija's note).
## The first sight of anything only seeds, so a joiner hears nothing old. It writes nothing to the
## session, adds no synced property or RPC and draws no random number, so it never changes the
## simulation, and it works the same solo and offline.

const TILE_PX: float = 16.0
const LOOK: NodePath = ^"Look"

var session: CoopSession = null
## The peer whose player this is.
var local_peer: int = CoopSession.HOST_ID
var tuning: CreatureSoundTuning = null
## Where the cues go: the AudioManager service unless a test hands each peer its own.
var audio: Node = null
## Cues played, in order (tests and the capture read it): each the id.
var played: Array[StringName] = []

# A sound that waits for what is seen: which, where from (or, as a bar's, from nowhere), and the seconds left.
class Due extends RefCounted:
	var id: StringName = &""
	var at: Vector2 = Vector2.ZERO
	var placed: bool = true
	var left_s: float = 0.0


var _bound: bool = false
var _now_s: float = 0.0
var _due: Array[Due] = []
# Each known creature (instance id -> what was last read of it).
var _creatures: Dictionary[int, Dictionary] = {}
# Creatures that went with no puff yet, and puffs with no creature yet: {at, t, data}.
var _vanished: Array[Dictionary] = []
var _puffs: Array[Dictionary] = []
# Each known sighting (instance id -> [shown, freed, fed, gone]), and since when it is here: what a joiner, or a run gone
# on with, is told of a carrier in its first moments was so before.
var _sightings: Dictionary[int, Array] = {}
var _carriers := ChangeWatch.new()
# Each known raft stove (instance id -> lit).
var _stoves: Dictionary[int, bool] = {}
var _stove_nodes: Array[Node] = []
var _scan_in_s: float = 0.0
# con-el-oido-puesto: by instance id, when each boss's bar was last up, and the seconds to each sleeper's next snore.
var _bars: Dictionary[int, float] = {}
var _snores: Dictionary[int, float] = {}
# cuando-toca-el-agua: by instance id, when each hunter's jaws were last heard, and the seconds left to see them shut
# after a strike.
var _snapped_s: Dictionary[int, float] = {}
var _unbitten_s: Dictionary[int, float] = {}
# The loops creatures were heard with, and the level each was last asked for.
var _loops: Dictionary[StringName, float] = {}


func _init() -> void:
	name = "CreatureSounds"


func _process(delta: float) -> void:
	step(EarClock.s(delta))


func _exit_tree() -> void:
	if is_instance_valid(session) and session.is_inside_tree() and session.get_tree().node_added.is_connected(_on_node_added):
		session.get_tree().node_added.disconnect(_on_node_added)
	if is_instance_valid(session) and session.noise_heard.is_connected(_on_noise_heard):
		session.noise_heard.disconnect(_on_noise_heard)
	for id: StringName in _loops:
		_ask(id, 0.0, 0.0)


## Follows `run_session` from now on as `peer_id`'s player.
func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	if tuning == null:
		tuning = CreatureSoundTuning.standard()
	_carriers.settle_s = tuning.care_settle_s
	if session.is_inside_tree() and not session.get_tree().node_added.is_connected(_on_node_added):
		session.get_tree().node_added.connect(_on_node_added)
	if not session.noise_heard.is_connected(_on_noise_heard):
		session.noise_heard.connect(_on_noise_heard)
	_bound = true
	step(0.0)


## One frame of reading.
func step(delta: float) -> void:
	if not _bound or not is_instance_valid(session) or tuning == null:
		return
	_now_s += delta
	_step_due(delta)
	_step_creatures(delta)
	_step_sightings()
	_scan_in_s -= delta
	if _scan_in_s <= 0.0:
		_scan_in_s = tuning.stove_scan_s
		_stove_nodes = session.find_children(String(RaftStove.NODE_NAME), "", true, false)
	_step_stoves()
	_prune()


# --- creatures -----------------------------------------------------------------------------------

func _step_creatures(delta: float) -> void:
	var seen: Dictionary[int, bool] = {}
	# Loop id -> how it is heard from the nearest creature with it: x the level, y the side.
	var held: Dictionary[StringName, Vector2] = {}
	var from: Variant = ear()
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature == null or creature.data == null or creature.is_queued_for_deletion():
			continue
		var key: int = creature.get_instance_id()
		seen[key] = true
		var bar := creature.get_node_or_null(NodePath(String(BossBar.NODE_NAME))) as BossBar
		var now: Dictionary = {
			"state": state_of(creature),
			"windup": creature.windup > 0.0,
			"hits": creature.hit_serial,
			"voice": creature.voice_serial,
			"at": creature.global_position,
			"data": creature.data,
			"rage": creature.data.bar_lines.has(BossBar.ENRAGED) and TigerHunt.enraged(creature),
		}
		var was: Dictionary = _creatures.get(key, {})
		_creatures[key] = now
		var bar_up: bool = bar != null and bar.shown
		if bar_up and not was.is_empty() and _now_s - float(_bars.get(key, -INF)) > tuning.boss_again_s:
			_play(tuning.boss_sting_id)
		if bar_up:
			_bars[key] = _now_s
		_step_sleeper(creature, was.is_empty(), delta)
		var loop_id: StringName = creature.data.state_loop_ids.get(now["state"], &"")
		if not loop_id.is_empty() and from != null:
			var heard: Variant = tuning.placement(creature.global_position, from)
			if heard != null and db_to_linear(heard.x) > held.get(loop_id, Vector2.ZERO).x:
				held[loop_id] = Vector2(db_to_linear(heard.x), heard.y)
		if was.is_empty():
			_follow_look(creature)
			continue
		var data: CreatureData = creature.data
		var at: Vector2 = creature.global_position
		# What a hit did to it waits for the blow, its next state's sound too (a scorpion's click, a hutía's squeak).
		var struck: bool = int(now["hits"]) > int(was["hits"])
		var blow_s: float = SwingArc.until_blow(session, at) if struck else 0.0
		var turned: bool = now["state"] != was["state"]
		var warns: bool = now["windup"] and not was["windup"]
		if (turned or warns) and not CrossingSharks.stands_in(session, creature):
			if turned:
				var turn := StringName("%s>%s" % [was["state"], now["state"]])
				_place_in(blow_s, data.state_sound_ids.get(turn, data.state_sound_ids.get(now["state"], &"")), at)
				_expect_bite(creature, was["state"], now["state"])
			if warns:
				_place(data.windup_sound_id, at)
		_step_bite(creature, delta)
		if struck:
			_place_in(blow_s, data.hurt_sound_id if not data.hurt_sound_id.is_empty() else tuning.default_hurt_id, at)
		if int(now["voice"]) > int(was["voice"]):
			_place(data.voice_sound_id, at)
		if bar_up and now["rage"] and not was["rage"]:
			# Its health may reach a guest a moment before or after the blow does.
			_play_in(SwingArc.until_blow(session, at), tuning.boss_rage_id)
	for key: int in _creatures.keys():
		if not seen.has(key):
			var gone: Dictionary = _creatures[key]
			_creatures.erase(key)
			_bars.erase(key)
			_snores.erase(key)
			_snapped_s.erase(key)
			_unbitten_s.erase(key)
			_on_vanished(gone["at"], gone["data"])
	for id: StringName in _loops.keys() + held.keys():
		var level: Vector2 = held.get(id, Vector2.ZERO)
		_ask(id, level.x, level.y)


## The name of the state `creature` is drawn and heard in (CreatureBrain.shown_state), or &"" when unknown.
static func state_of(creature: Creature) -> StringName:
	if creature.brain == null:
		return &""
	var names: Array[StringName] = []
	names.assign(creature.brain.names())
	var shown: int = creature.brain.shown_state(creature.state_id, creature.windup)
	return names[shown] if shown >= 0 and shown < names.size() else &""


# con-el-oido-puesto: `creature` asleep snores, soon after it nods off and then every so often, always the same: an old
# animal, and no dice. One found asleep (`first`) is some way into it already.
func _step_sleeper(creature: Creature, first: bool, delta: float) -> void:
	var key: int = creature.get_instance_id()
	if not creature.asleep or creature.data.asleep_sound_id.is_empty():
		_snores.erase(key)
		return
	if not _snores.has(key):
		_snores[key] = tuning.asleep_every_s if first else tuning.asleep_after_s
		return
	_snores[key] -= delta
	if _snores[key] <= 0.0:
		_snores[key] = tuning.asleep_every_s
		_place(creature.data.asleep_sound_id, creature.global_position, tuning.asleep_db, creature.data.asleep_pitch)


# Listens to what the drawing of `creature` tells: this frame's bite, wings, splash or skid.
func _follow_look(creature: Creature) -> void:
	var look := creature.get_node_or_null(LOOK) as CreatureLook
	if look == null or look.snapped.is_connected(_on_snapped):
		return
	look.snapped.connect(_on_snapped.bind(creature))
	look.swim.lunged.connect(_on_lunged.bind(creature))
	var said: Dictionary[Signal, StringName] = {
		look.took_off: tuning.take_off_id,
		look.landed: tuning.touch_down_id,
		look.skidded: creature.data.skid_sound_id,
	}
	for told: Signal in said:
		told.connect(_on_moved.bind(creature, said[told]))
	look.splashed.connect(_on_dived.bind(creature))


func _on_moved(creature: Creature, id: StringName) -> void:
	if is_instance_valid(creature) and is_instance_valid(session) and not creature.is_queued_for_deletion():
		_place(id, creature.global_position)


func _on_snapped(creature: Creature) -> void:
	if not is_instance_valid(creature) or not is_instance_valid(session) or CrossingSharks.stands_in(session, creature):
		return
	_snapped_s[creature.get_instance_id()] = _now_s
	_unbitten_s.erase(creature.get_instance_id())
	_on_moved(creature, creature.data.bite_sound_id)


func _on_lunged(_at: Vector2, creature: Creature) -> void:
	if is_instance_valid(creature) and is_instance_valid(session) and not CrossingSharks.stands_in(session, creature):
		_on_moved(creature, tuning.lunge_id)


# A hunter that turns to its strike has its jaws on somebody (HunterSwim). They are seen to shut in that very frame, or in
# the next look at one that is off the picture; with neither they are heard all the same.
func _expect_bite(creature: Creature, was: StringName, now: StringName) -> void:
	if not HunterSwim.hunts(creature) or not _strikes(now) or _strikes(was):
		return
	if _now_s - float(_snapped_s.get(creature.get_instance_id(), -INF)) >= tuning.bite_late_s:
		_unbitten_s[creature.get_instance_id()] = tuning.bite_late_s


func _step_bite(creature: Creature, delta: float) -> void:
	var key: int = creature.get_instance_id()
	if not _unbitten_s.has(key):
		return
	_unbitten_s[key] -= delta
	if _unbitten_s[key] <= 0.0:
		_unbitten_s.erase(key)
		_place(creature.data.bite_sound_id, creature.global_position)


static func _strikes(state: StringName) -> bool:
	return HunterSwim.STRIKE_STATES.has(StringName(String(state).to_lower()))


# A dive ends in the water, or on the sand with no splash.
func _on_dived(creature: Creature) -> void:
	if is_instance_valid(creature) and BeastFx.over_water(creature):
		_on_moved(creature, tuning.dive_splash_id)


func _on_fell(fallen: FallenLook) -> void:
	# Nothing is seen to fall of the small shark that stood for the tiger: she turns and goes (CrossingSharks).
	if fallen.death == CreatureArtEntry.Death.BIG or not fallen.visible or not is_instance_valid(session):
		return
	_place(tuning.fall_id if fallen.on_ground() else tuning.fall_in_water_id, fallen.global_position)


func _on_vanished(at: Vector2, data: CreatureData) -> void:
	for i: int in _puffs.size():
		if _puffs[i]["at"].distance_to(at) <= tuning.death_match_px:
			_puffs.remove_at(i)
			_place_in(SwingArc.until_blow(session, at), data.death_sound_id, at)
			return
	_vanished.append({"at": at, "t": _now_s, "data": data})


func _on_node_added(node: Node) -> void:
	if not is_instance_valid(session) or not session.is_ancestor_of(node):
		return
	if node is FallenLook:
		(node as FallenLook).fell.connect(_on_fell.bind(node))
	elif node is SwingArc or node is DeathPuff or node is BuildPuff:
		# Its place is set just after it is added (DeathPuff) or follows its parent's. ruido-limpio:
		# held weakly, since it can be freed before the deferred call, and a freed object cannot
		# reach a typed argument.
		_on_drawn.call_deferred(weakref(node))


func _on_drawn(held: WeakRef) -> void:
	var node := held.get_ref() as Node
	if node == null or not node.is_inside_tree():
		return
	var at: Vector2 = (node as Node2D).global_position
	if node is SwingArc:
		var arc := node as SwingArc
		_place_in(arc.stroke_in_s() - tuning.swing_lead_s, tuning.swing_ids.get(int(arc.style), tuning.swing_id), at)
		return
	if node is BuildPuff:
		if not (node as BuildPuff).half:
			_place(tuning.build_done_id, at)
		return
	if (node as DeathPuff).of_thing:
		var weather: WeatherData = session.sky.weather.current if session.sky != null and session.sky.weather != null else null
		_place(tuning.washed_off_id if weather != null and tuning.storm_ids.has(weather.id) else tuning.take_apart_id, at)
		return
	var wait_s: float = SwingArc.until_blow(session, at)
	_place_in(wait_s, tuning.death_puff_id, at)
	for i: int in _vanished.size():
		if _vanished[i]["at"].distance_to(at) <= tuning.death_match_px:
			var data: CreatureData = _vanished[i]["data"]
			_vanished.remove_at(i)
			_place_in(wait_s, data.death_sound_id, at)
			return
	_puffs.append({"at": at, "t": _now_s})


func _prune() -> void:
	var keep_after: float = _now_s - tuning.death_match_s
	var fresh := func(entry: Dictionary) -> bool: return float(entry["t"]) >= keep_after
	_vanished.assign(_vanished.filter(fresh))
	_puffs.assign(_puffs.filter(fresh))


# la-botija: a noise the host told of, as its mapped sound, placed (nothing for a source with none).
func _on_noise_heard(at: Vector2, source: StringName) -> void:
	if tuning != null:
		_place(tuning.noise_sound_ids.get(source, &""), at)


# --- sightings and the raft ------------------------------------------------------------------------

func _step_sightings() -> void:
	var here: Array[int] = []
	for node: Node in session.get_tree().get_nodes_in_group(RouteSighting.SIGHTING_GROUP):
		var sighting := node as RouteSighting
		if sighting == null or sighting.route == null or not session.is_ancestor_of(sighting):
			continue
		var key: int = sighting.get_instance_id()
		here.append(key)
		_carriers.observe(key, 0.0, _now_s)
		var now: Array = [sighting.shown(), sighting.freed, sighting.fed, sighting.gone]
		var was: Array = _sightings.get(key, [])
		_sightings[key] = now
		if was.is_empty():
			continue
		var at: Vector2 = sighting.global_position
		if now[0] and not was[0]:
			_place(tuning.sighting_sound_ids.get(sighting.route.id, &""), at)
		if not _carriers.settled(key, _now_s):
			continue
		if now[1] and not was[1]:
			_place(_freed_id(sighting.route), at)
		if now[3] and not was[3] and sighting.route.storm_tie and not sighting.freed:
			# The hurricane has it: one that sails off with its riders was tied down before. The camp goes at the same
			# moment (its puffs), and one crash may not take the place of the other.
			_place_in(tuning.carrier_lost_after_s, tuning.washed_off_id, at)
		if int(now[2]) > int(was[2]):
			# las-manos-suenan: a step of a repair is a job done, not a mouthful.
			_place(tuning.repair_step_id if sighting.route.care_is_repair else tuning.carrier_fed_id, at)
	_carriers.keep_only(here)
	for key: int in _sightings.keys():
		if not here.has(key):
			_sightings.erase(key)


# con-el-corazon-en-la-boca: what is heard as `route`'s carrier is freed: a rope snaps for the turtle in her net, and
# nothing snaps as a boat is tied down or bailed out, or a car's drive shaft comes free.
func _freed_id(route: RouteData) -> StringName:
	if route.storm_tie:
		return tuning.carrier_tied_id
	return tuning.repair_step_id if route.care_is_repair else tuning.carrier_freed_id


func _step_stoves() -> void:
	for node: Node in _stove_nodes:
		# A stove freed since the last scan (its raft launched and gone) cannot even be cast.
		if not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		var stove := node as RaftStove
		if stove == null:
			continue
		var key: int = stove.get_instance_id()
		var was: Variant = _stoves.get(key)
		_stoves[key] = stove.lit
		if was != null and stove.lit and not bool(was):
			_place(tuning.stove_lit_id, stove.global_position)


# --- out -------------------------------------------------------------------------------------------

## Where this peer listens from: its player, else nowhere (null).
func ear() -> Variant:
	return EarSpot.at(session, local_peer)


# Plays `id` from `at` in `wait_s` seconds, or now.
func _place_in(wait_s: float, id: StringName, at: Vector2) -> void:
	if wait_s <= 0.0:
		_place(id, at)
		return
	var due := Due.new()
	due.id = id
	due.at = at
	due.left_s = wait_s
	_due.append(due)


# The same for what is heard from nowhere in particular.
func _play_in(wait_s: float, id: StringName) -> void:
	if wait_s <= 0.0:
		_play(id)
		return
	_place_in(wait_s, id, Vector2.ZERO)
	(_due.back() as Due).placed = false


func _step_due(delta: float) -> void:
	for due: Due in _due.duplicate():
		due.left_s -= delta
		if due.left_s <= 0.0:
			_due.erase(due)
			if due.placed:
				_place(due.id, due.at)
			else:
				_play(due.id)


func _place(id: StringName, at: Vector2, db_offset: float = 0.0, pitch: float = 1.0) -> void:
	if id.is_empty():
		return
	var from: Variant = ear()
	if from == null:
		return
	var heard: Variant = tuning.placement(at, from)
	if heard == null:
		return
	played.append(id)
	_out().play_sfx_at(id, heard.x + db_offset, heard.y, pitch)


func _play(id: StringName) -> void:
	if id.is_empty():
		return
	played.append(id)
	_out().play_sfx(id)


# Holds the loop `id` at `level` from `side`.
func _ask(id: StringName, level: float, side: float) -> void:
	var out: Node = _out()
	if level > 0.0 and out.has_method(&"set_loop_pan"):
		out.call(&"set_loop_pan", id, side)
	if is_equal_approx(level, _loops.get(id, 0.0)):
		return
	_loops[id] = level
	if out.has_method(&"set_loop_level"):
		out.call(&"set_loop_level", id, level)


func _out() -> Node:
	return audio if audio != null else AudioManager
