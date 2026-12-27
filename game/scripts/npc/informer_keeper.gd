class_name InformerKeeper
extends NpcRole
## el-chivato (npcs-dialogue "The informer", "The daily tribute", "Informing brings the patrol
## sooner"): a standing NPC with an InformerData file watches the island he stands on.
## - Host, each physics tick: a visible, living player within his reach (shorter from dusk to
##   dawn) is noticed and the grace starts (InformerWatch). As it runs out he calls his warnings;
##   unpaid at its end he informs: every patrol boat of the island that is away comes to its
##   horizon at once (its own loop clock, nothing new in the patrol), an island with no boat gets
##   the boats of its own patrol rule, and from then on he signals
##   every few seconds with a noise at his feet on the session's WorldEvents, which a boat in
##   sight hears by the patrol's own noise rule and answers by landing its squad.
##   la-ultima-lectura: on a later day he does not hail them as strangers (`call_morning`), and while a squall keeps the
##   launch in port nothing of this moves (InformerWatch).
## - Host, a talk: the first is his demand. A player who has met him, with an item of value in
##   hand whose units cover the tribute, pays with the hold; that silences him for the day, even
##   after he informed. A new day, a new tribute.
## - The third way: he notices nobody he cannot see. A hidden or submerged player, or one who
##   keeps out of his reach, is never noticed, and an unnoticed party owes nothing.
## - Every peer: his calls show over him (`call`), and his state (`set_watch`) words the prompt.
## Solo is the same: one player can pay, hide or go round. Nothing is kept between runs.

## Every peer: informer `npc_id`'s state changed (an InformerWatch.State).
signal watch_changed(npc_id: StringName, state: int)
## Host: informer `npc_id` informed on the party.
signal informed(npc_id: StringName)

const NODE_NAME: StringName = &"Chivato"
## His dialogue states.
const GREET: StringName = &"greet"
## la-gente-distingue: to a player he meets on a day the party has already paid for.
const GREET_PAID: StringName = &"greet_paid"
## que-cuadre: the first talk with whoever let him raise his hand.
const GREET_INFORMED: StringName = &"greet_informed"
const DEMAND: StringName = &"demand"
const PAID: StringName = &"paid"
const CHAT_PAID: StringName = &"chat_paid"
const AFTER_INFORM: StringName = &"informed"
const CALL_NOTICE: StringName = &"call_notice"
## la-ultima-lectura: the same on a later day, to people he knows, and the squall that keeps the launch in port.
const CALL_MORNING: StringName = &"call_morning"
const CALL_RAIN: StringName = &"call_rain"
const CALL_TELL: StringName = &"call_tell"
const CALL_INFORM: StringName = &"call_inform"
const TRIBUTE_PROMPT: StringName = &"tribute_prompt"
const NOISE_SOURCE: StringName = &"chivato"
## The run flag set when an informer informed.
const INFORMED_FLAG: StringName = &"chivato_informed"

## Host: each informer's day, by NPC id.
var watches: Dictionary[StringName, InformerWatch] = {}
## Host: how many times the patrol was brought sooner and how many signals were made (a test).
var hurried: int = 0
var signals: int = 0
# Every peer: informer id -> its state, as the host said.
var _states: Dictionary[StringName, int] = {}


func node_name() -> StringName:
	return NODE_NAME


## The informer file of NPC `id`, or null.
func informer_of(id: StringName) -> InformerData:
	return InformerData.of(id)


## Informer `id`'s state as this peer knows it.
func state_of(id: StringName) -> int:
	return _states.get(id, InformerWatch.State.IDLE)


## Host: the watch of informer `id` (made on first use).
func watch_of(id: StringName) -> InformerWatch:
	if not watches.has(id):
		watches[id] = InformerWatch.new()
	return watches[id]


## How many units of `item` pay informer `id`'s tribute; 0 when the item is worth nothing.
func tribute_units(id: StringName, item: ItemData) -> int:
	var data := informer_of(id)
	if data == null:
		return 0
	return TradeRules.units_for(data.tribute_value, TradeValues.standard().value_of(item))


## Whether `player` can pay informer `id` now: an item of value in hand, enough units of it.
func can_pay(id: StringName, player: PlayerBody) -> bool:
	var held := NpcRole.held_item(player)
	var units: int = tribute_units(id, held)
	return units > 0 and player.inventory.count_id(held.id) >= units


func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)


## Host: one step of every informer standing on the island the party is on.
func step(delta: float) -> void:
	var clock: DayClock = sky().clock
	var tied_up: bool = LaunchSight.tied_up(session())
	for id: StringName in keeper.cells_placed():
		var data := informer_of(id)
		var body := keeper.body_of(id)
		if data == null or body == null:
			continue
		var watch := watch_of(id)
		var before: InformerWatch.State = watch.state
		for event: StringName in watch.step(delta, clock.day, _notices(body, data.notice_tiles(clock.phase())), data, tied_up):
			match event:
				InformerWatch.EVENT_NOTICED:
					_call(id, CALL_MORNING if watch.known and _has(id, CALL_MORNING) else CALL_NOTICE, 0)
				InformerWatch.EVENT_RAIN:
					if _has(id, CALL_RAIN):
						_call(id, CALL_RAIN, 0)
				InformerWatch.EVENT_TELL:
					_call(id, CALL_TELL, watch.tells - 1)
				InformerWatch.EVENT_INFORMED:
					_call(id, CALL_INFORM, 0)
					_inform(id)
				InformerWatch.EVENT_SIGNAL:
					signals += 1
					session().events.make_noise(body.global_position, data.signal_noise_tiles, NOISE_SOURCE)
		if watch.state != before:
			set_watch.rpc(String(id), int(watch.state))


func npc_placed(id: StringName, _index: int, _cell: Vector2i) -> void:
	if informer_of(id) != null:
		set_watch.rpc(String(id), int(watch_of(id).state))


func tell_joiner(peer_id: int) -> void:
	for id: StringName in watches:
		set_watch.rpc_id(peer_id, String(id), int(watches[id].state))


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	var data := informer_of(id)
	if data == null:
		return {}
	var key: int = player.get_instance_id()
	var watch := watch_of(id)
	var first: bool = npc_talk.mark_met(key)
	var before: InformerWatch.State = watch.state
	# Whoever talks to him has been seen by him.
	watch.day = sky().clock.day if watch.day == 0 else watch.day
	watch.notice(data)
	var state: StringName = DEMAND
	if first:
		# la-gente-distingue: whoever comes after a friend paid is not asked for it again.
		state = GREET if watch.owes() else GREET_PAID
		if watch.state == InformerWatch.State.INFORMED:
			state = GREET_INFORMED
	elif watch.owes() and can_pay(id, player):
		var held := NpcRole.held_item(player)
		player.inventory.take_from_hand(ToolVerbs.held_slot(player), tribute_units(id, held))
		watch.pay()
		state = PAID
	elif not watch.owes():
		state = CHAT_PAID
	elif watch.state == InformerWatch.State.INFORMED:
		state = AFTER_INFORM
	if watch.state != before:
		set_watch.rpc(String(id), int(watch.state))
	return {"lines": npc_talk.state_lines(state, key, player), "first": first, "paid": false}


func prompt(id: StringName, by: PlayerBody, npc_talk: NpcTalk, locale: String, met: bool) -> String:
	if informer_of(id) == null or not met or state_of(id) == InformerWatch.State.PAID or not is_instance_valid(by) or not can_pay(id, by):
		return ""
	return npc_talk.form_text(TRIBUTE_PROMPT, locale)


## Every peer, from the host: informer `npc_id` is in `state`.
@rpc("authority", "call_local", "reliable")
func set_watch(npc_id: String, state: int) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or informer_of(id) == null or state < 0 or state > InformerWatch.State.PAID:
		return
	_states[id] = state
	watch_changed.emit(id, state)


func _has(id: StringName, state_name: StringName) -> bool:
	return not keeper.talk_of(id).ways(state_name).is_empty()


func _call(id: StringName, state_name: StringName, index: int) -> void:
	keeper.call_out.rpc(String(id), String(state_name), index)


# Host: a visible, living player on the island within `tiles` of him.
func _notices(body: NpcBody, tiles: float) -> bool:
	var reach: float = tiles * IslandLayout.TILE
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if not is_instance_valid(player) or not CoopSession.is_alive(player) or player.left_island or session().is_dropped(peer_id):
			continue
		if player.stealth_state != MovementStep.Stealth.VISIBLE:
			continue
		if player.global_position.distance_to(body.global_position) <= reach:
			return true
	return false


# Host: he tells the patrol, and the run records it.
func _inform(id: StringName) -> void:
	session().run_record.set_flag(INFORMED_FLAG)
	hurried += hurry_patrol()
	informed.emit(id)


## Host: the patrol is brought sooner. Every boat of the island that is away comes to its horizon
## now (its own loop clock at 0: the warning, then its lap); an island whose patrol rule rolled no
## boat gets that rule's boats (CreatureSpawner.call_patrol), on their horizon too. Nothing new in
## the patrol itself: from there its own loop, light, triggers and squad do the rest. Returns how
## many boats were hurried. Nothing on an island with no creatures at all.
func hurry_patrol() -> int:
	return hurry(session())


## la-balsa-en-la-sala (guardacostas-stealth "A set piece that reports the party"): the same call for
## any `run_session`, with or without an informer standing on it (a set piece's ALERT_PATROL).
static func hurry(run_session: Node) -> int:
	var count: int = 0
	if run_session == null:
		return count
	for child: Node in run_session.get_children():
		var spawner := child as CreatureSpawner
		if spawner != null and boats_of(run_session).is_empty():
			for boat: Creature in spawner.call_patrol():
				var called := boat.brain as PatrolRoute
				if called != null:
					called.set_clock(0.0)
					count += 1
	for boat: Creature in boats_of(run_session):
		var route := boat.brain as PatrolRoute
		if route != null and route.state == PatrolRoute.State.AWAY:
			route.set_clock(0.0)
			count += 1
	return count


# Host: the island's patrol boats (the creature spawner's watch), none in a bare rig.
func _boats() -> Array[Creature]:
	return boats_of(session())


## Host: the patrol boats of `run_session`'s island (its creature spawner's watch), none in a bare rig.
static func boats_of(run_session: Node) -> Array[Creature]:
	var boats: Array[Creature] = []
	if run_session == null:
		return boats
	for child: Node in run_session.get_children():
		var spawner := child as CreatureSpawner
		if spawner == null or spawner.watch == null:
			continue
		for boat: Variant in spawner.watch.boats:
			if is_instance_valid(boat) and boat is Creature:
				boats.append(boat)
	return boats
