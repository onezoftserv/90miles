class_name ShoreJobs
extends Node
## manos-en-la-orilla (ui-shell "Free hands ashore are told a job"): what CrossingJobs does at sea, on land.
## While the goal row leaves this peer's player nothing to do (the others bring what the raft lacks, one
## teammate mends it, it waits for the dark or for whoever is still away), the notice row names, now and
## then, one thing that helps. Each is said once an island. Friends begin with different ones, by their
## place among the hands on the island. Alone, only the jobs one person can do. It reads synced state,
## sends nothing and changes nothing: whoever would rather lie down, lies down.

enum Job { NONE, THIRSTY, DRINK, FOOD, SPARES, LOOKOUT, DECOY, FISH, PLAY }

const WOOD: StringName = &"driftwood"
const ROPE: StringName = &"rope"
const COCONUT: StringName = &"coco"
const GIVE: StringName = &"give_item"
const CHAT: StringName = &"quick_chat"
const TILE_PX: float = 16.0
## A frame counts for at most this long, so a hitch is not a quiet spell.
const MAX_FRAME_S: float = 0.25
const LINES: Dictionary[int, StringName] = {
	Job.THIRSTY: &"job_thirsty", Job.DRINK: &"job_drink", Job.FOOD: &"job_food", Job.SPARES: &"job_spares",
	Job.LOOKOUT: &"job_lookout", Job.DECOY: &"job_decoy", Job.FISH: &"job_fish", Job.PLAY: &"job_play",
}
## The jobs in the order the first of the party hears of them; the next one begins one further on.
const ORDER: Array[Job] = [Job.DRINK, Job.SPARES, Job.FOOD, Job.LOOKOUT]
## What is left once those are done, for anybody: with the raft ready, a plan, then ways to pass the time.
const AFTER: Array[Job] = [Job.DECOY, Job.FISH, Job.PLAY]

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var notice: HudNotice = null
var words: HudText = HudText.load_default()
var tuning: ShoreJobsTuning = ShoreJobsTuning.standard()
var device: InputLabels.Device = InputLabels.Device.KEYBOARD
## The island's launch line's source, as the objective row has it.
var layout: Callable = Callable()
## Nothing is said while a screen is over the run or a paper is open.
var screen_shown: bool = false
var busy: Callable = Callable()
## The jobs told on this island, in order.
var told: Array[Job] = []

var _quiet_s: float = 0.0
var _since_s: float = INF
var _terrain: int = 0


func _init() -> void:
	name = "ShoreJobs"


func _process(delta: float) -> void:
	step(delta)


func bind(run_session: CoopSession, peer_id: int, row: HudNotice) -> void:
	session = run_session
	local_peer = peer_id
	notice = row


## One frame of `delta` seconds.
func step(delta: float) -> void:
	if not is_instance_valid(session) or not is_instance_valid(notice):
		return
	var island: int = session.terrain.get_instance_id() if session.terrain != null else 0
	if island != _terrain:
		_terrain = island
		told.clear()
		_quiet_s = 0.0
		_since_s = INF
	var spent: float = clampf(delta, 0.0, MAX_FRAME_S)
	_since_s += spent
	if not is_free():
		_quiet_s = 0.0
		return
	_quiet_s += spent
	if _quiet_s < tuning.quiet_s or _since_s < tuning.between_s:
		return
	var job: Job = next_job()
	if job == Job.NONE:
		return
	told.append(job)
	_since_s = 0.0
	notice.show_line(line_of(job, CoopSession.locale_of(session)), tuning.show_s, HudNotice.Priority.NEWS)


## Whether this peer's player stands ashore with nothing in hand to do and nothing on the notice row.
func is_free() -> bool:
	var body := session.body(local_peer)
	if screen_shown or body == null or session.off_island(local_peer) or not Objective.hands(session).has(local_peer):
		return false
	if body.taken or body.rest_state != 0 or body.intent.interact_held or not notice.shown_text().is_empty():
		return false
	if RestKeeper.island_threat(session) or _guard_ashore() or (busy.is_valid() and busy.call() == true):
		return false
	return nothing_asked()


## Whether the goal row leaves this player's hands free.
func nothing_asked() -> bool:
	var goal: Objective.Goal = Objective.from(session, local_peer, layout.call() if layout.is_valid() else null, words, CoopSession.locale_of(session))
	match goal.step:
		Objective.Step.AWAITED, Objective.Step.WAIT_DARK:
			return true
		Objective.Step.MEND, Objective.Step.WORK:
			return Objective.seat_of(session, local_peer) > 0
		Objective.Step.LAUNCH:
			return _somebody_away()
	return false


## The next job to tell this player, or NONE.
func next_job() -> Job:
	if _is_open(Job.THIRSTY):
		return Job.THIRSTY
	var seat: int = _seat()
	for i: int in ORDER.size():
		var job: Job = ORDER[(seat + i) % ORDER.size()]
		if _is_open(job):
			return job
	for job: Job in AFTER:
		if _is_open(job):
			return job
	return Job.NONE


func line_of(job: Job, locale: String) -> String:
	var key: StringName = LINES[job]
	# cinco-dias-despues: whoever leaves the last island lands with no bag to open.
	if (job == Job.DRINK or job == Job.FOOD) and ComeBack.ends_here(session):
		key = StringName(key + "_last")
	var line: String = words.line(key, locale)
	match job:
		Job.THIRSTY:
			return line % [session.player_name(_thirstiest()), InputLabels.label_for(GIVE, device, words, locale)]
		Job.DRINK:
			return line % [_carried(DataEnums.Meter.THIRST), _wanted(tuning.drinks_each)]
		Job.FOOD:
			return line % [_carried(DataEnums.Meter.HUNGER), _wanted(tuning.meals_each)]
		Job.LOOKOUT:
			return line % InputLabels.label_for(CHAT, device, words, locale)
		Job.PLAY:
			return line % [session.player_name(_playmate()), InputLabels.label_for(GIVE, device, words, locale)]
	return line


func _is_open(job: Job) -> bool:
	if told.has(job):
		return false
	var party: bool = Objective.hands(session).size() > 1
	var ready: bool = Objective.raft_built(session)
	match job:
		Job.THIRSTY:
			return _drink_in(session.body(local_peer).inventory) > 0 and _thirstiest() != 0
		Job.DRINK:
			return _carried(DataEnums.Meter.THIRST) < _wanted(tuning.drinks_each)
		Job.FOOD:
			return _carried(DataEnums.Meter.HUNGER) < _wanted(tuning.meals_each)
		Job.SPARES:
			return ready and (_count(WOOD) == 0 or _count(ROPE) == 0)
		Job.LOOKOUT:
			# que-cuadre: one pair of eyes is enough, and in a squall there is no boat to watch for.
			return party and _on_their_feet().back() == local_peer and not LaunchSight.boats_of(session).is_empty() and not LaunchSight.in_port(session)
		Job.DECOY:
			# ... and one to light the fire; the rest stay by the raft.
			return party and _on_their_feet().front() == local_peer and ready and Objective.launch_waits(session) and LaunchSight.lured_boat(session) == null
		Job.FISH:
			# lo-nunca-leido: under a red tide what bites is poison.
			var red: bool = session.run_record != null and session.run_record.has_flag(MareaRoja.FLAG)
			return not red and session.body(local_peer).inventory.capability_slot(DataEnums.Capability.LINE_FISH) >= 0
		Job.PLAY:
			return _playmate() != 0
	return false


# This player's place among the hands on the island.
func _seat() -> int:
	return Objective.seat_of(session, local_peer)


# que-cuadre: the hands who are up, by their place: whoever lies down neither watches the sea nor lights a fire.
func _on_their_feet() -> Array[int]:
	var up: Array[int] = Objective.hands(session).filter(func(peer: int) -> bool: return peer == local_peer or session.body(peer).rest_state == 0)
	up.sort_custom(func(a: int, b: int) -> bool: return Objective.seat_of(session, a) < Objective.seat_of(session, b))
	return up


# Whether soldiers are on the island: hiding is the job then. Read from the boats every peer sees.
func _guard_ashore() -> bool:
	return LaunchSight.boats_of(session).any(func(boat: Creature) -> bool: return boat.squad_state != PatrolRoute.Squad.NONE)


# A standing teammate too far from the ready raft to leave on it.
func _somebody_away() -> bool:
	var at: Vector2 = Objective.launch_point(session)
	for peer: int in Objective.hands(session):
		if peer != local_peer and session.body(peer).global_position.distance_to(at) > tuning.by_the_raft_tiles * TILE_PX:
			return true
	return false


# The teammate on the island whose thirst is the worst and under the line, or 0.
func _thirstiest() -> int:
	var found: int = 0
	var worst: float = tuning.thirsty_below
	for peer: int in Objective.hands(session):
		var thirst: float = session.body(peer).meters.thirst
		if peer != local_peer and thirst < worst and _drink_in(session.body(peer).inventory) == 0:
			worst = thirst
			found = peer
	return found


# The nearest teammate to throw a coconut to, with one in this player's bag, or 0: the line names no other ball.
func _playmate() -> int:
	var me := session.body(local_peer)
	if me.inventory.count_id(COCONUT) == 0:
		return 0
	var found: int = 0
	var nearest: float = tuning.play_tiles * TILE_PX
	for peer: int in Objective.hands(session):
		var away: float = session.body(peer).global_position.distance_to(me.global_position)
		if peer != local_peer and away < nearest and session.body(peer).rest_state == 0:
			nearest = away
			found = peer
	return found


func _wanted(each: int) -> int:
	return each * Objective.hands(session).size()


func _count(id: StringName) -> int:
	var total: int = 0
	for peer: int in Objective.hands(session):
		total += session.body(peer).inventory.count_id(id)
	return total


# What the party on the island carries to drink, or to eat; what does both counts as a drink.
func _carried(meter: DataEnums.Meter) -> int:
	var total: int = 0
	for peer: int in Objective.hands(session):
		var bag: Inventory = session.body(peer).inventory
		total += _drink_in(bag) if meter == DataEnums.Meter.THIRST else _food_in(bag)
	return mini(total, _wanted(tuning.drinks_each if meter == DataEnums.Meter.THIRST else tuning.meals_each))


func _drink_in(bag: Inventory) -> int:
	return _units(bag, func(item: ItemData) -> bool: return _gives(item, DataEnums.Meter.THIRST))


func _food_in(bag: Inventory) -> int:
	return _units(bag, func(item: ItemData) -> bool:
		return _gives(item, DataEnums.Meter.HUNGER) and not _gives(item, DataEnums.Meter.THIRST))


func _units(bag: Inventory, fits: Callable) -> int:
	var total: int = 0
	for slot: InventorySlot in bag.slots:
		if slot.item_id.is_empty():
			continue
		var item: ItemData = bag.item_for(slot.item_id)
		if item != null and fits.call(item):
			total += slot.count
	return total


# Whether one of its uses helps `meter` in the end: what sea water and rum give at once they take back later. A bite
# with a little juice in it is no drink.
func _gives(item: ItemData, meter: DataEnums.Meter) -> bool:
	var least: float = tuning.drink_gain if meter == DataEnums.Meter.THIRST else 0.0
	return item.uses.any(func(use: ItemUseData) -> bool:
		var gain: float = _in_the_end(use, meter)
		return HandOver.raises(use, meter) and gain > 0.0 and gain >= least)


func _in_the_end(use: ItemUseData, meter: DataEnums.Meter) -> float:
	var sum: float = 0.0
	for effect: EffectData in use.effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == meter:
			sum += effect.amount
	return sum
