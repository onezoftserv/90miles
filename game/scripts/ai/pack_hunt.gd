class_name PackHunt
extends CreatureBrain
## la-jauria: the resort's feral dogs (creatures-ai "The feral dog", "The den by day", "The night
## hunt", "The pack's bite cap", "Shelter from the pack", "Meat draws the pack", "A song calms a
## creature", "A struck dog backs off", "A broken pack keeps to its den", "The pack keeps to its den
## in the hurricane"). Every number is the creature file's ("Pack hunt" and the usual fields); the
## constants below are only the machine's shape. Host only.
## - DEN: it lies at its den (the cell it was posted on, `Creature.nest`) by day, at dusk and dawn,
##   while one of its `den_weather_ids` blows, once its `bite_cap` is spent (until dawn) and while it
##   rests after a give-up. GROWL: a player within `den_warn_tiles` of the den is faced and growled
##   at. One within `den_guard_tiles` presses the den: it and the dogs it calls hunt them until they
##   are past `den_warn_tiles` of that den, then walk HOME.
## - PROWL: in its `lair_leave_phases` (the night) it roams within `prowl_tiles` of its den, the
##   pack round its leader, and looks within its sight for meat on the ground (FETCH) or an
##   unsheltered player on their feet: the one with the fewest teammates within
##   `alone_radius_tiles`, then the nearest. It hunts them and calls its pack.
## - The hunt: STALK on a ring `circle_tiles` round the quarry, each hunter at its own place; SET,
##   the crouch (its windup, the drawn tell), once its pause has run and no dog of its kind near
##   crouches or darts; DART at DART_SHARE of its speed for at most DART_MAX_S; within its reach a
##   bite (health only, its id the cause), or one unit of meat from the quarry's hand instead; then
##   BACK for its attack cooldown. The end of every dart restarts the pause (`circle_time_s`) of the
##   dogs of its kind near, so the pack bites one at a time, a pause apart.
## - A quarry in shelter (`CreatureWorld.is_sheltered`: water, a beached raft, a fire's or a
##   holding lamp's light) or past the leash is given up: GIVE_UP, HOME, the rest. A downed, captive
##   or taken one (a solo player's last stand counts as down) is dropped.
## - FEAST: meat it took (off the ground, out of a hand, handed over) is eaten where it took it for
##   its meat counter's time; the dogs of its kind near drop what they were at and lie round it.
## - CALM: a Músico's song heard where it stands (its SONG counter): it lies down facing him while
##   it is heard and the counter's time after, then walks home.
## - A blow it survives: BACK from the striker for `retreat_time_s`, its crouch or dart cancelled;
##   its pack turns on the striker unless they are sheltered.
## - COWED: once `flee_after_group_deaths` of its kind have died on the island since it came, it
##   keeps to its den for the stay: it growls, never hunts, bites or fetches, and still takes meat
##   handed to it. The break is told as a feat (`break_<id>`).
## - LIGHT_FLEE: lit round, it runs out of the light. It never steps into water, a fire's light, a
##   holding lamp's radius or a beached raft.
##
## Borrowed (la-jauria design.md): Don't Starve Together's hounds (the pause round a bite, meat as
## a target, a mound's range), SPD's Mob states and Thief, Brogue CE's jackal hordes, DCSS's bands.

enum State {
	DEN,
	GROWL,
	PROWL,
	STALK,
	SET,
	DART,
	BACK,
	FETCH,
	FEAST,
	CALM,
	COWED,
	LIGHT_FLEE,
	GIVE_UP,
	HOME,
}

## A dart runs at this share of its speed, for at most DART_MAX_S.
const DART_SHARE: float = 1.6
const DART_MAX_S: float = 1.5
## It crouches only when its quarry is within its ring plus this many tiles.
const SET_SLACK_TILES: float = 2.0
## Prowling and walking to a meal, as shares of its speed.
const PROWL_SHARE: float = 0.5
const STROLL_SHARE: float = 0.7
## The ring turns this many radians a second of the island's stay, so the pack circles.
const RING_TURN_PER_S: float = 0.25
## A prowler picks a new spot this often; the pack's followers keep within this many tiles of the leader.
const PROWL_STEP_S: float = 3.0
const FOLLOW_TILES: int = 2
## A meal is reached within this many tiles; the pack lies this far round the one that eats.
const FETCH_TILES: float = 1.0
const FEAST_RING_TILES: float = 1.5
## Within this many tiles of its den it is home. One that cannot get home in HOME_MAX_S (a den
## under a light, past a channel) makes its den where it stands.
const DEN_TILES: float = 0.75
## A meal it has walked to this long without reaching is passed over for the stay.
const FETCH_MAX_S: float = 12.0
const BUSY: Array[State] = [State.FEAST, State.CALM, State.LIGHT_FLEE, State.BACK]

## Host: bites landed since the last dawn, and whether that spent its cap (until dawn).
var bites: int = 0
var sated: bool = false
## Host: the pack it belongs to is broken (it keeps to its den for the stay).
var cowed: bool = false
## Host: darts it has made (bites, meals and misses), and meals it has had.
var darts: int = 0
var meals: int = 0

var _defending: bool = false
var _guard_at: Vector2 = Vector2.INF
var _pause_s: float = 0.0
var _set_s: float = 0.0
var _dart_s: float = 0.0
var _back_s: float = 0.0
var _back_from: Vector2 = Vector2.ZERO
var _feast_left_s: float = 0.0
var _feast_at: Vector2 = Vector2.INF
var _calm_left_s: float = 0.0
var _homing: bool = false
var _fetching: WorldItem = null
var _fetch_s: float = 0.0
var _passed_over: Dictionary[int, bool] = {}
var _home_s: float = 0.0
var _ticks: int = 0
var _home_tick: int = -2
var _prowl_goal: Vector2 = Vector2.INF
var _prowl_left_s: float = 0.0
var _kills_at_start: int = -1
var _last_phase: int = -1


func names() -> Array[StringName]:
	return [&"DEN", &"GROWL", &"PROWL", &"STALK", &"SET", &"DART", &"BACK", &"FETCH", &"FEAST", &"CALM", &"COWED", &"LIGHT_FLEE", &"GIVE_UP", &"HOME"]


## Dry land only; never into (or deeper into) a fire's light or a holding lamp's radius, nor onto a beached raft
## (one that was there as she was finished walks off her).
func can_stand(creature: Creature, world: CreatureWorld, position: Vector2) -> bool:
	if not CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(position)):
		return false
	for fire: Node2D in world.lit_fires():
		var next: float = fire.global_position.distance_to(position)
		if next < world.light_radius_px() and next <= fire.global_position.distance_to(creature.position):
			return false
	if RaidLights.blocks(world, creature.position, position):
		return false
	return not world.on_raft(position) or world.on_raft(creature.position)


# la-balsa-es-refugio: round a beached raft, not up to her edge and no farther.
func _guarded(_creature: Creature, world: CreatureWorld, grid: AStarGrid2D) -> Array[Vector2i]:
	return raft_cells(world, grid)


func tick(creature: Creature, world: CreatureWorld, delta: float) -> void:
	# Killed earlier this frame (it is freed at the frame's end): nothing more of it runs.
	if creature.slain:
		return
	_ticks += 1
	_clock(creature, world)
	if not cowed and broken(creature, world):
		_break(creature, world)
	_pause_s = maxf(_pause_s - delta, 0.0)
	if _light_at(world, creature.position) != null:
		_flee_light(creature, world, delta)
		return
	if _song(creature, world, delta):
		return
	if _back_s > 0.0:
		_back(creature, world, delta)
		return
	if _feast_left_s > 0.0:
		_feast(creature, world, delta)
		return
	if give_up_step(creature, world, delta, creature.nest, world.nav.dry(), State.GIVE_UP, State.HOME):
		if give_up_phase == GiveUp.REST:
			enter(State.DEN)
		return
	if chase_target != null and _hunt(creature, world, delta):
		return
	if _homing:
		if _walk_home(creature, world, delta):
			return
		_homing = false
	if cowed or sated or not hunting_hours(creature, world):
		_keep_den(creature, world, delta)
		return
	_prowl(creature, world, delta)


## Whether it is out hunting now: one of its `lair_leave_phases` (the night) with none of its den
## weathers blowing.
func hunting_hours(creature: Creature, world: CreatureWorld) -> bool:
	if not creature.data.lair_leave_phases.has(world.phase):
		return false
	var weather: WeatherData = world.weather()
	return weather == null or not creature.data.den_weather_ids.has(weather.id)


## Whether its pack is broken: `flee_after_group_deaths` of its kind have died on the island since it
## came (0 in its data: never).
func broken(creature: Creature, world: CreatureWorld) -> bool:
	var limit: int = creature.data.flee_after_group_deaths
	if limit <= 0 or world.record == null:
		return false
	if _kills_at_start < 0:
		_kills_at_start = world.record.kill_count(creature.data.id)
	return world.record.kill_count(creature.data.id) - _kills_at_start >= limit


## Whether it is crouching or darting (the pack lets one at a time).
func springing() -> bool:
	return state == State.SET or state == State.DART


## Whether it hunts `body` now (stalking, crouching, darting or backing off from them).
func hunts(body: PlayerBody) -> bool:
	return chase_target == body and give_up_phase == GiveUp.NONE and [State.STALK, State.SET, State.DART, State.BACK].has(state)


## Whether it could join a hunt or a meal now.
func free_to_join() -> bool:
	return not cowed and not sated and give_up_phase == GiveUp.NONE and not BUSY.has(state) and chase_target == null and not _homing


## A hand-over is offered unless it is eating or running from a light (every peer: the synced state).
func can_interact(_creature: Creature) -> bool:
	return state != State.FEAST and state != State.LIGHT_FLEE


## Fed by hand: meat its ITEM_FED counter takes (Feeding, the hand-over); true if it took it. A dog
## on its way to lie by another's meal eats its own where it stands.
func fed(creature: Creature, by: PlayerBody, counter: CreatureCounterData) -> bool:
	if counter.response != CreatureCounterData.Response.DECOY or not can_interact(creature):
		return false
	var item: ItemData = ToolVerbs.held_item(by)
	if item == null or creature.world == null:
		return false
	var stack: InventorySlot = by.inventory.slots[ToolVerbs.held_slot(by)]
	creature.carry(item.id, 1, stack.uses_left, stack.spoil_left_s, by)
	_begin_feast(creature, creature.world, counter.duration_s)
	return true


## A blow it survives: it backs off from the striker, its crouch or dart cancelled, and its pack
## turns on the striker unless they are sheltered.
func on_struck(creature: Creature, world: CreatureWorld, by: PlayerBody) -> void:
	if by == null or not is_instance_valid(by):
		return
	if springing():
		_restart_pause(creature, world)
	creature.windup = 0.0
	_set_s = 0.0
	_back_s = maxf(creature.data.retreat_time_s, 0.1)
	_back_from = by.global_position
	give_up_phase = GiveUp.NONE
	forget_path()
	enter(State.BACK)
	if cowed or _down(by) or world.is_sheltered(by) or not world.prey().has(by):
		return
	if chase_target == by:
		return
	var defending: bool = not hunting_hours(creature, world)
	if sated or _feast_left_s > 0.0:
		_call_pack(creature, world, by, defending, creature.nest)
		return
	_start_hunt(creature, world, by, defending, creature.nest)


## A same-kind dog called this one to hunt `target` (CreatureBrain's pack call).
func join_chase(creature: Creature, world: CreatureWorld, target: PlayerBody) -> bool:
	return _join(creature, world, target, not hunting_hours(creature, world), creature.nest)


# Dawn: the bites are counted afresh and every hunt of the night ends at home.
func _clock(creature: Creature, world: CreatureWorld) -> void:
	var phase: int = world.phase
	if _last_phase >= 0 and phase != _last_phase and phase == DataEnums.DayPhase.DAWN:
		bites = 0
		sated = false
		if chase_target != null and not _defending:
			_end_hunt(creature)
			_homing = true
	_last_phase = phase
	# A den weather comes in: the night's hunt ends at home too.
	if chase_target != null and not _defending and not hunting_hours(creature, world):
		_end_hunt(creature)
		_homing = true


func _break(creature: Creature, world: CreatureWorld) -> void:
	cowed = true
	_end_hunt(creature)
	_feast_left_s = 0.0
	creature.carried.clear()
	_homing = true
	var session := CoopSession.of(creature)
	if session != null:
		session.tell_feat(StringName("break_%s" % creature.data.id))


# Down in co-op, or a solo player in their last stand: left alone.
static func _down(body: PlayerBody) -> bool:
	return body.downed or (body.meters != null and body.meters.last_stand)


func _light_at(world: CreatureWorld, position: Vector2) -> Node2D:
	var fire := world.fire_covering(position)
	return fire if fire != null else RaidLights.covering(world, position)


# Lit round: it drops whatever it was at (a meal it keeps) and runs out of the light.
func _flee_light(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var light := _light_at(world, creature.position)
	_end_hunt(creature)
	give_up_phase = GiveUp.NONE
	_feast_at = Vector2.INF
	enter(State.LIGHT_FLEE)
	_run(creature, world, creature.position - light.global_position, creature.data.speed_tiles_s, delta)


# CALM while a song is heard and its counter's time after; true while it is calm.
func _song(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	var counter := CreatureBrain.counter_for(creature.data, CreatureCounterData.Trigger.SONG)
	if counter == null:
		return false
	var singer: PlayerBody = world.singer_near(creature.position)
	if singer != null:
		_calm_left_s = counter.duration_s
	elif _calm_left_s > 0.0:
		_calm_left_s = maxf(_calm_left_s - delta, 0.0)
	if singer == null and _calm_left_s <= 0.0:
		if state == State.CALM:
			_homing = true
			enter(State.HOME)
		return false
	if _feast_left_s > 0.0:
		return false
	_end_hunt(creature)
	give_up_phase = GiveUp.NONE
	_back_s = 0.0
	_fetching = null
	forget_path()
	if singer != null and singer.global_position != creature.position:
		creature.facing = (singer.global_position - creature.position).normalized()
	enter(State.CALM)
	return true


func _back(creature: Creature, world: CreatureWorld, delta: float) -> void:
	enter(State.BACK)
	_back_s = maxf(_back_s - delta, 0.0)
	if chase_target != null and is_instance_valid(chase_target):
		_back_from = chase_target.global_position
	var away: Vector2 = creature.position - _back_from
	_run(creature, world, away, creature.data.speed_tiles_s, delta)
	if _back_s <= 0.0:
		forget_path()
		if _feast_left_s > 0.0:
			_feast_at = creature.position


# Eats (or lies by the one that eats) for the meal's time; a guest walks to its place first (FETCH).
func _feast(creature: Creature, world: CreatureWorld, delta: float) -> void:
	_feast_left_s = maxf(_feast_left_s - delta, 0.0)
	if not _feast_at.is_finite():
		_feast_at = creature.position
	if creature.position.distance_to(_feast_at) > FETCH_TILES * CreatureNav.TILE:
		enter(State.FETCH)
		follow_path(creature, world, world.nav.dry(), _feast_at, creature.data.speed_tiles_s * STROLL_SHARE, delta)
	else:
		enter(State.FEAST)
	if _feast_left_s <= 0.0:
		creature.carried.clear()
		_feast_at = Vector2.INF
		forget_path()
		if not hunting_hours(creature, world) or cowed or sated:
			_homing = true


## It eats what it holds where it stands for `seconds`; the dogs of its kind near that are free lie
## round it for the same time.
func _begin_feast(creature: Creature, world: CreatureWorld, seconds: float) -> void:
	meals += 1
	_end_hunt(creature)
	give_up_phase = GiveUp.NONE
	_back_s = 0.0
	_fetching = null
	_homing = false
	creature.windup = 0.0
	_feast_left_s = maxf(seconds, 0.1)
	_feast_at = creature.position
	forget_path()
	enter(State.FEAST)
	var guests: Array[Creature] = []
	for mate: Creature in world.pack_of(creature, creature.data.pack_call_tiles * CreatureNav.TILE):
		var brain := mate.brain as PackHunt
		if brain != null and not brain.cowed and brain._feast_left_s <= 0.0 and brain.state != State.CALM and brain.state != State.LIGHT_FLEE:
			guests.append(mate)
	for k: int in guests.size():
		var spot: Vector2 = creature.position + Vector2.from_angle(TAU * float(k) / float(guests.size())) * FEAST_RING_TILES * CreatureNav.TILE
		(guests[k].brain as PackHunt)._join_feast(guests[k], spot if can_stand(guests[k], world, spot) else creature.position, _feast_left_s)


func _join_feast(creature: Creature, at: Vector2, seconds: float) -> void:
	_end_hunt(creature)
	give_up_phase = GiveUp.NONE
	_back_s = 0.0
	_fetching = null
	_homing = false
	creature.windup = 0.0
	_feast_left_s = seconds
	_feast_at = at
	forget_path()
	enter(State.FEAST)


# The hunt of `chase_target`; false when it ended this tick and the machine goes on.
func _hunt(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	var target: PlayerBody = chase_target
	if not is_instance_valid(target) or _down(target) or not world.prey().has(target):
		_end_hunt(creature)
		_homing = _defending or not hunting_hours(creature, world)
		return false
	if _defending and target.global_position.distance_to(_guard_at) > creature.data.den_warn_tiles * CreatureNav.TILE:
		_end_hunt(creature)
		_homing = true
		return false
	if world.is_sheltered(target) or must_give_up(creature, world):
		_defending = false
		start_give_up(creature)
		give_up_step(creature, world, 0.0, creature.nest, world.nav.dry(), State.GIVE_UP, State.HOME)
		return true
	match state:
		State.SET:
			_crouch(creature, world, target, delta)
		State.DART:
			_dart(creature, world, target, delta)
		_:
			_stalk(creature, world, target, delta)
	return true


func _stalk(creature: Creature, world: CreatureWorld, target: PlayerBody, delta: float) -> void:
	enter(State.STALK)
	var spot: Vector2 = _ring_spot(creature, world, target)
	if creature.position.distance_to(spot) > 2.0 * CreatureNav.TILE:
		follow_path(creature, world, world.nav.dry(), spot, creature.data.speed_tiles_s, delta)
	else:
		step_toward(creature, world, spot, creature.data.speed_tiles_s * STROLL_SHARE, delta)
	if target.global_position != creature.position:
		creature.facing = (target.global_position - creature.position).normalized()
	var reach: float = (creature.data.circle_tiles + SET_SLACK_TILES) * CreatureNav.TILE
	if _pause_s <= 0.0 and creature.position.distance_to(target.global_position) <= reach and not _mate_springing(creature, world):
		_set_s = 0.0
		forget_path()
		enter(State.SET)


func _crouch(creature: Creature, world: CreatureWorld, target: PlayerBody, delta: float) -> void:
	enter(State.SET)
	if target.global_position != creature.position:
		creature.facing = (target.global_position - creature.position).normalized()
	_set_s += delta
	var tell: float = maxf(creature.data.windup_s, 0.01)
	creature.windup = clampf(_set_s / tell, 0.0, 1.0)
	if _set_s >= tell + world.line_wait_s(target):
		creature.windup = 0.0
		_dart_s = 0.0
		darts += 1
		enter(State.DART)


func _dart(creature: Creature, world: CreatureWorld, target: PlayerBody, delta: float) -> void:
	enter(State.DART)
	_dart_s += delta
	step_toward(creature, world, target.global_position, creature.data.speed_tiles_s * DART_SHARE, delta)
	if creature.position.distance_to(target.global_position) <= creature.data.attack_range_tiles * CreatureNav.TILE:
		_land(creature, world, target)
	elif _dart_s >= DART_MAX_S:
		_restart_pause(creature, world)
		_back_off(creature, target, creature.data.attack_cooldown_s)


# The dart reaches its quarry: one unit of meat out of their hand if they hold some, else a bite.
func _land(creature: Creature, world: CreatureWorld, target: PlayerBody) -> void:
	_restart_pause(creature, world)
	var item: ItemData = ToolVerbs.held_item(target)
	var counter := Feeding.counter_for(creature.data, item) if item != null else null
	if counter != null and counter.response == CreatureCounterData.Response.DECOY:
		var stack: InventorySlot = target.inventory.slots[ToolVerbs.held_slot(target)].copy()
		target.inventory.take_from_hand(ToolVerbs.held_slot(target), 1)
		creature.carry(item.id, 1, stack.uses_left, stack.spoil_left_s, target)
		_begin_feast(creature, world, counter.duration_s)
		return
	world.pinch(target, creature.data)
	bites += 1
	if creature.data.bite_cap > 0 and bites >= creature.data.bite_cap:
		sated = true
		_end_hunt(creature)
		_homing = true
		return
	_back_off(creature, target, creature.data.attack_cooldown_s)


func _back_off(creature: Creature, from: PlayerBody, seconds: float) -> void:
	creature.windup = 0.0
	_back_s = maxf(seconds, 0.1)
	_back_from = from.global_position
	forget_path()
	enter(State.BACK)


# Every dog of its kind near waits a pause of its own before it may crouch: one dart at a time.
func _restart_pause(creature: Creature, world: CreatureWorld) -> void:
	var span: Vector2 = creature.data.circle_time_s
	_pause_s = maxf(_pause_s, world.rng.randf_range(span.x, maxf(span.x, span.y)))
	for mate: Creature in world.pack_of(creature, creature.data.pack_call_tiles * CreatureNav.TILE):
		var brain := mate.brain as PackHunt
		if brain != null:
			brain._pause_s = maxf(brain._pause_s, world.rng.randf_range(span.x, maxf(span.x, span.y)))


func _mate_springing(creature: Creature, world: CreatureWorld) -> bool:
	for mate: Creature in world.pack_of(creature, creature.data.pack_call_tiles * CreatureNav.TILE):
		var brain := mate.brain as PackHunt
		if brain != null and brain.springing():
			return true
	return false


# Its place on the ring round `target`: its rank among the dogs hunting them, spread round, turning
# slowly; the nearest open place to that when it falls in water, a light or a raft.
func _ring_spot(creature: Creature, world: CreatureWorld, target: PlayerBody) -> Vector2:
	var hunters: Array[Creature] = _hunters_of(creature, world, target)
	var count: int = maxi(hunters.size(), 1)
	var rank: int = maxi(hunters.find(creature), 0)
	var turn: float = world.stay_s * RING_TURN_PER_S if is_finite(world.stay_s) else 0.0
	var base: float = TAU * float(rank) / float(count) + turn
	var radius: float = creature.data.circle_tiles * CreatureNav.TILE
	for k: int in 8:
		var offset: float = 0.4 * float((k + 1) / 2) * (1.0 if k % 2 == 0 else -1.0)
		var spot: Vector2 = target.global_position + Vector2.from_angle(base + offset) * radius
		if CreatureNav.is_open(world.nav.dry(), CreatureNav.cell_of(spot)) and _light_at(world, spot) == null and not world.on_raft(spot):
			return spot
	var away: Vector2 = creature.position - target.global_position
	return target.global_position + (away.normalized() if away.length() > 0.001 else Vector2.RIGHT) * radius


# The living dogs of its kind on its world hunting `target`, by instance id.
func _hunters_of(creature: Creature, world: CreatureWorld, target: PlayerBody) -> Array[Creature]:
	var found: Array[Creature] = [creature]
	for mate: Creature in world.pack_of(creature, INF):
		var brain := mate.brain as PackHunt
		if brain != null and brain.chase_target == target:
			found.append(mate)
	found.sort_custom(func(a: Creature, b: Creature) -> bool: return a.get_instance_id() < b.get_instance_id())
	return found


func _start_hunt(creature: Creature, world: CreatureWorld, target: PlayerBody, defending: bool, guard_at: Vector2) -> void:
	_take_quarry(creature, world, target, defending, guard_at)
	_call_pack(creature, world, target, defending, guard_at)


func _call_pack(creature: Creature, world: CreatureWorld, target: PlayerBody, defending: bool, guard_at: Vector2) -> void:
	var joined: int = 0
	for mate: Creature in world.pack_of(creature, creature.data.pack_call_tiles * CreatureNav.TILE):
		if joined >= creature.data.pack_call_max:
			break
		var brain := mate.brain as PackHunt
		if brain != null and brain._join(mate, world, target, defending, guard_at):
			joined += 1


func _join(creature: Creature, world: CreatureWorld, target: PlayerBody, defending: bool, guard_at: Vector2) -> bool:
	if not free_to_join():
		return false
	_take_quarry(creature, world, target, defending, guard_at)
	return true


func _take_quarry(creature: Creature, world: CreatureWorld, target: PlayerBody, defending: bool, guard_at: Vector2) -> void:
	chase_target = target
	chase_origin = creature.position
	_defending = defending
	_guard_at = guard_at
	_homing = false
	_fetching = null
	var span: Vector2 = creature.data.circle_time_s
	_pause_s = maxf(_pause_s, world.rng.randf_range(span.x, maxf(span.x, span.y)))
	forget_path()
	enter(State.STALK)


func _end_hunt(creature: Creature) -> void:
	end_chase()
	_defending = false
	_guard_at = Vector2.INF
	_set_s = 0.0
	creature.windup = 0.0
	if springing() or state == State.STALK:
		enter(State.HOME)


# At its den (by day, in a den weather, sated or cowed): home first; then meat near the den, a player
# pressing it, a player to growl at, or lying there.
func _keep_den(creature: Creature, world: CreatureWorld, delta: float) -> void:
	if _walk_home(creature, world, delta):
		return
	var data := creature.data
	if not cowed and data.den_warn_tiles > 0.0:
		var meat: WorldItem = _meat_near(creature, world, creature.nest, data.den_warn_tiles)
		if meat != null:
			_fetch(creature, world, meat, delta)
			return
	var near: PlayerBody = _nearest_player_within(world, creature.nest, data.den_warn_tiles)
	if near == null:
		enter(State.COWED if cowed else State.DEN)
		return
	if near.global_position != creature.position:
		creature.facing = (near.global_position - creature.position).normalized()
	var pressed: bool = data.den_guard_tiles > 0.0 and near.global_position.distance_to(creature.nest) <= data.den_guard_tiles * CreatureNav.TILE
	if pressed and not cowed and not sated and not world.is_sheltered(near):
		_start_hunt(creature, world, near, true, creature.nest)
		return
	enter(State.GROWL)


# Walks home while it is away from its den; true while it walks.
func _walk_home(creature: Creature, world: CreatureWorld, delta: float) -> bool:
	if creature.position.distance_to(creature.nest) <= DEN_TILES * CreatureNav.TILE:
		_home_s = 0.0
		forget_path()
		return false
	# A walk home that did not go on from the last tick starts its count afresh.
	_home_s = _home_s + delta if _home_tick == _ticks - 1 else delta
	_home_tick = _ticks
	if _home_s > HOME_MAX_S:
		creature.nest = creature.position
		_home_s = 0.0
		forget_path()
		return false
	enter(State.HOME)
	follow_path(creature, world, world.nav.dry(), creature.nest, creature.data.speed_tiles_s * STROLL_SHARE, delta)
	return true


# The night: meat in sight, a player to hunt, or a stroll round the den with the pack.
func _prowl(creature: Creature, world: CreatureWorld, delta: float) -> void:
	var data := creature.data
	var meat: WorldItem = _meat_near(creature, world, creature.position, data.sight_radius_tiles)
	if meat != null:
		_fetch(creature, world, meat, delta)
		return
	var quarry: PlayerBody = _find_quarry(creature, world)
	if quarry != null:
		_start_hunt(creature, world, quarry, false, Vector2.INF)
		return
	enter(State.PROWL)
	_prowl_left_s -= delta
	if _prowl_left_s <= 0.0 or not _prowl_goal.is_finite() or creature.position.distance_to(_prowl_goal) <= ARRIVE_PX:
		_prowl_left_s = PROWL_STEP_S
		_prowl_goal = _prowl_spot(creature, world)
	follow_path(creature, world, world.nav.dry(), _prowl_goal, data.speed_tiles_s * PROWL_SHARE, delta)


# A spot to stroll to: the leader (the lowest id of its kind on the world) roams within its
# `prowl_tiles` of its den; the rest keep near the leader.
func _prowl_spot(creature: Creature, world: CreatureWorld) -> Vector2:
	var leader: Creature = creature
	for mate: Creature in world.pack_of(creature, INF):
		if mate.brain is PackHunt and mate.get_instance_id() < leader.get_instance_id():
			leader = mate
	var around: Vector2i = CreatureNav.cell_of(creature.nest)
	var span: int = int(creature.data.prowl_tiles)
	if leader != creature:
		around = CreatureNav.cell_of(leader.position)
		span = FOLLOW_TILES
	for _attempt: int in 8:
		var cell: Vector2i = around + Vector2i(world.rng.randi_range(-span, span), world.rng.randi_range(-span, span))
		var spot: Vector2 = CreatureNav.center_of(cell)
		if CreatureNav.is_open(world.nav.dry(), cell) and spot.distance_to(creature.nest) <= creature.data.prowl_tiles * CreatureNav.TILE and _light_at(world, spot) == null:
			return spot
	return creature.position


# The player it hunts when it finds several: on their feet, unsheltered and within its sight; the
# fewest teammates within `alone_radius_tiles` first, then the nearest.
func _find_quarry(creature: Creature, world: CreatureWorld) -> PlayerBody:
	var sight: float = creature.data.sight_radius_tiles * CreatureNav.TILE
	var company_px: float = creature.data.alone_radius_tiles * CreatureNav.TILE
	var everyone: Array[PlayerBody] = world.prey()
	var best: PlayerBody = null
	var best_company: int = 0
	var best_gap: float = INF
	for body: PlayerBody in everyone:
		if _down(body) or world.is_sheltered(body):
			continue
		var gap: float = body.global_position.distance_to(creature.position)
		if gap > sight:
			continue
		var company: int = 0
		for other: PlayerBody in everyone:
			if other != body and other.global_position.distance_to(body.global_position) <= company_px:
				company += 1
		if best == null or company < best_company or (company == best_company and gap < best_gap):
			best = body
			best_company = company
			best_gap = gap
	return best


# A living player within `tiles` of `around`, the nearest; null if none.
func _nearest_player_within(world: CreatureWorld, around: Vector2, tiles: float) -> PlayerBody:
	var best: PlayerBody = null
	var best_gap: float = tiles * CreatureNav.TILE
	for body: PlayerBody in world.prey():
		if _down(body):
			continue
		var gap: float = body.global_position.distance_to(around)
		if gap <= best_gap:
			best = body
			best_gap = gap
	return best


# Meat on the ground within `tiles` of `around` that no light covers, that lies on dry land off the raft and that
# no other dog of its kind is going for; the nearest to the dog.
func _meat_near(creature: Creature, world: CreatureWorld, around: Vector2, tiles: float) -> WorldItem:
	if tiles <= 0.0:
		return null
	var best: WorldItem = null
	var best_gap: float = INF
	for item: WorldItem in world.food_ashore():
		var at: Vector2 = item.global_position
		if at.distance_to(around) > tiles * CreatureNav.TILE or not _is_meat(creature.data, item.item_id):
			continue
		if world.in_water(at) or _light_at(world, at) != null:
			continue
		if _claimed(creature, world, item) or _passed_over.has(item.get_instance_id()):
			continue
		var gap: float = at.distance_to(creature.position)
		if gap < best_gap:
			best = item
			best_gap = gap
	return best


func _is_meat(data: CreatureData, item_id: StringName) -> bool:
	if data.steal_item_ids.has(item_id):
		return true
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	if item == null:
		return false
	for tag: DataEnums.ItemTag in data.steal_item_tags:
		if item.tags.has(tag):
			return true
	return false


func _claimed(creature: Creature, world: CreatureWorld, item: WorldItem) -> bool:
	for mate: Creature in world.pack_of(creature, INF):
		var brain := mate.brain as PackHunt
		if brain != null and brain._fetching == item:
			return true
	return false


func _fetch(creature: Creature, world: CreatureWorld, item: WorldItem, delta: float) -> void:
	enter(State.FETCH)
	if _fetching != item:
		_fetching = item
		_fetch_s = 0.0
	if creature.position.distance_to(item.global_position) > FETCH_TILES * CreatureNav.TILE:
		_fetch_s += delta
		if _fetch_s > FETCH_MAX_S:
			_passed_over[item.get_instance_id()] = true
			_fetching = null
			forget_path()
			return
		follow_path(creature, world, world.nav.dry(), item.global_position, creature.data.speed_tiles_s, delta)
		return
	var id: StringName = item.item_id
	var taken: int = world.take_from_pickup(item, 1)
	_fetching = null
	if taken <= 0:
		return
	creature.carried[id] = creature.carried.get(id, 0) + taken
	creature.took(id)
	var counter := CreatureBrain.counter_for(creature.data, CreatureCounterData.Trigger.ITEM_FED)
	_begin_feast(creature, world, counter.duration_s if counter != null else creature.data.retreat_time_s)


# Runs along `direction`, turning aside when something blocks the way.
func _run(creature: Creature, world: CreatureWorld, direction: Vector2, speed: float, delta: float) -> void:
	var dir: Vector2 = direction.normalized() if direction.length() > 0.001 else Vector2.UP
	for turn: float in [0.0, PI / 4.0, -PI / 4.0, PI / 2.0, -PI / 2.0, PI]:
		var heading: Vector2 = dir.rotated(turn)
		if step_toward(creature, world, creature.position + heading * CreatureNav.TILE, speed, delta):
			return
