class_name Creature
extends Node2D
## One creature of the island or the crossing (creatures-ai), read from its CreatureData: a generic
## scene, a brain from the data's behavior. Host only: the host ticks the brain and the session
## syncs position, facing and state; a client draws the creature along the host's places (NetMotion) and
## never damages with it. `world` is set on the host's creatures only.

const SCENE: PackedScene = preload("res://scenes/creatures/creature.tscn")
const SYNC_NAME: StringName = &"Sync"
## creature-tells: every creature in the tree (a pack call looks its own kind up here).
const GROUP: StringName = &"creatures"
## loot-fling: how far a dropped piece lands from the body (under a tile, so it stays on the same
## ground), and the turn between two pieces (the golden angle).
const LOOT_THROW_PX: float = 10.0
const LOOT_TURN: float = 2.39996

## Host, patrol boats (guardacostas-stealth): the boat raised an alert. `cause` is &"sight", &"water",
## &"smoke" or &"noise"; `position` is where its light aims, in pixels. Emitted once per alert, never
## on a client.
signal patrol_alerted(cause: StringName, position: Vector2)

var data: CreatureData
var brain: CreatureBrain
## Set by the host's spawner; without it the creature does nothing.
var world: CreatureWorld = null
## What it stole, item id to count.
var carried: Dictionary[StringName, int] = {}
# What each of them was like when it was taken: its freshness and, for a tool, its uses.
var _carried_stacks: Dictionary[StringName, InventorySlot] = {}
## Synced for a creature that steals, as it changes (bicho-que-se-ve-venir, art-pass "A theft is seen"): what it
## carries off, "" for nothing (the host reads it off `carried`); the peer of the player it took that from, 0 for
## something that lay there; and how many times it took something. Every peer draws the flight and the haul from
## them (CarriedLook).
var haul: StringName = &"":
	get:
		return haul if _is_drawn_only() or carried.has(haul) else _any_carried()
var haul_from: int = 0
var haul_count: int = 0
## Where it lives (a gull's palm).
var nest: Vector2 = Vector2.ZERO
## la-nevera-a-la-deriva (creatures-ai "A home range given by a set piece"), host: a home range of its
## own round `nest`, in tiles, given by the set piece that spawned it (the floating cooler's sharks);
## 0 keeps its data's (`prowl_tiles`). Read through `prowl_range`.
var home_range_tiles: float = 0.0
## los-yates (creatures-ai "El Tigre circles the yachts"), host: the places it swims round while it hunts
## nobody, in order and over again (the yachts), given by whoever posts it; empty: its goals are drawn.
var beat: PackedVector2Array = PackedVector2Array()
## Synced (sin-brincos): where the host has it and at which of its physics steps. The host's is read off
## the creature as it is sent; a client walks `position` along them.
var net_position: Vector2 = Vector2.ZERO:
	get:
		return net_position if _is_drawn_only() else position
	set(value):
		net_position = value
		if not _followed:
			position = value
var net_step: int = 0:
	get:
		return net_step if _is_drawn_only() else HostClock.step_now()
## Synced: where it faces, and the brain's state.
var facing: Vector2 = Vector2.DOWN
var state_id: int = 0
## Synced (creature-tells "Drawn windups"): how far its next hit's windup is, 0 (none) to 1 (it
## lands). The host's brain writes it each tick; every peer draws the tell from it.
var windup: float = 0.0
## Seconds before it frees itself; negative means it stays (the crossing's visual shark).
var lifetime_s: float = -1.0
## Host: the bodies (instance ids) that have seen it, so its sighting effects reach each once.
var seen_by: Dictionary[int, bool] = {}
## Host: it rides along with a crossing (CrossingCreatures), so it is not one of the island's.
var passing: bool = false
## Synced: the peer whose player's head it sits on, 0 when it sits on nobody (perch_ride). Every
## peer draws it on that player's head.
var perch_peer: int = 0
## Host, patrol boats: the boat's own loop clock in seconds (it pauses during an alert), the beam's
## centre in degrees in screen space, how many alert lines have been called (the loudhailer picks a
## line by this number mod the line count), and whether the light is on. Written by PatrolRoute; the
## network group syncs the first three.
var route_t: float = 0.0
var beam: float = 0.0
var alert_serial: int = 0
## por-que-vinieron: what the last alert line is about, an index into PatrolData.ALERT_CAUSES (0: nothing);
## PatrolData.TAKEN as a boat gives up with somebody it caught aboard.
var alert_cause: int = 0
var light_on: bool = false
## Synced, patrol boats (la-vigilancia): the island's vigilance level the boat runs at (0 calm; each
## level laps more often, lights farther, searches longer). Written by PatrolRoute; every peer derives
## the period, the reach and the HUD's pips from it and the boat's PatrolData.
var vigilance: int = 0
## Every peer, patrol boats: the loop and light the boat is drawn from (built on first use).
var patrol_view: PatrolView = null
## Host, patrol boats (guardacostas-capture): the squad's dinghy (PatrolRoute.Squad), its landing cell
## and how far it has rowed (0 at the boat, 1 on the beach), and the squad's calls (how many, and the
## list the latest is from: PatrolRoute.Call). Written by PatrolRoute; the network group syncs them.
var squad_state: int = 0
var landing: Vector2i = Vector2i(-1, -1)
var dinghy_t: float = 0.0
var squad_serial: int = 0
var squad_call: int = 0
## Synced, patrol boats (candela-lejos): the cell of the players' own smoke or noise this boat's squad came
## ashore for, while nobody has been spotted since; (-1, -1) otherwise. Written by PatrolRoute; LaunchSight
## reads it on every peer.
var called_to: Vector2i = Vector2i(-1, -1)
## Synced, patrol boats (la-chalupa): players stole this boat's dinghy this stay; no peer draws it, and the
## boat lands no squad again (PatrolRoute.lose_dinghy).
var dinghy_stolen: bool = false

## Synced (noisy-nests): the step its stir meter stands at (Stir.Level: 0 calm, 1 rustle, 2 alert,
## 3 swarm). The host's Stir writes it; every peer draws it (CreatureMood).
var stir_level: int = 0
## Synced (sueno-acumulado): it sleeps; its brain does not run, and every peer draws it asleep.
var asleep: bool = false
## Host (enredado): seconds it is still tangled in a thrown net: it does not move, bite or steal.
var tangled_s: float = 0.0:
	set(value):
		tangled_s = value
		tangled = value > 0.0
## Synced (enredado): it is tangled; every peer draws the net over it (NetOver).
var tangled: bool = false
## Synced (perro-flaco): how many times it has barked; every peer draws and plays a bark as it grows.
var voice_serial: int = 0
## Synced for perch riders only (el-galleguito): how many things it has taken from a player, and the
## peer whose player it robbed last (0 before the first). The robbed player's own peer says the theft
## line as the count grows (PerchWatch); the peer rides with it, so a shoo right after a theft never
## gives the line to another head.
var theft_serial: int = 0
var theft_peer: int = 0
## Host (la-pelea): the health it has left; set from its data when it enters the tree. A creature
## whose data has no health cannot be struck.
var health_left: float = 0.0
## Synced (la-pelea): how many times it has been struck; every peer flashes it white as it grows.
var hit_serial: int = 0
## la-pelea: it is about to be freed by a killing blow (no second death, no second loot).
var slain: bool = false
## Host (la-herida): seconds of bleeding left from a weapon's cut, and the health a second it loses
## meanwhile.
var bleed_left_s: float = 0.0:
	set(value):
		bleed_left_s = value
		bleeding = value > 0.0
var bleed_per_s: float = 0.0
## Synced (la-herida): it bleeds; every peer draws it dripping (BleedDrops).
var bleeding: bool = false
## Host (noisy-nests): its stir meter, made on its first tick when its data has stir rules.
var stir: Stir = null
## Host (sueno-acumulado): seconds of sleep left, and how many times it has been put to sleep.
var sleep_left_s: float = 0.0
var sleeps: int = 0

# It has an INTERACT counter: its prompt shows while its brain allows (CreatureBrain.can_interact).
var _interactive: bool = false
# It takes something a player can have in hand (Feeding): its prompt shows to that player.
var _fed: bool = false
var _listening: bool = false
# sin-brincos: on the host, how often it is sent; on a client, the path it is drawn along, whether a state
# has come since it spawned, and whether something else (a patrol's own loop) places it now.
var _sync: MultiplayerSynchronizer = null
var _pace: SyncPace = SyncPace.new()
var _motion: NetMotion = NetMotion.new()
var _host_clock: HostClock = null
var _followed: bool = false
var _runs_itself: bool = false

@onready var interactable: Interactable = $Interactable


static func make(creature_data: CreatureData) -> Creature:
	var made := SCENE.instantiate() as Creature
	made.data = creature_data
	made.brain = CreatureBrain.for_behavior(creature_data.behavior)
	return made


func _ready() -> void:
	add_to_group(GROUP)
	set_process(false)
	add_child(NetOver.new())  # enredado: drawing only.
	add_child(HitFlash.new())  # la-pelea: drawing only.
	add_child(BleedDrops.new())  # la-herida: drawing only.
	if steals(data):
		add_child(CarriedLook.new())  # bicho-que-se-ve-venir: drawing only.
	if data != null and data.boss_kind == CreatureData.BossKind.CREATURE:
		add_child(BossBar.new())  # el-tigre: drawing only.
	if data != null and health_left <= 0.0:
		health_left = float(data.health)
	var shoo_counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	interactable.hold_time_s = data.interact_hold_s if data != null else 0.0
	if data != null and not data.interact_prompt_id.is_empty():
		interactable.prompt_id = data.interact_prompt_id
	_interactive = shoo_counter != null
	_fed = Feeding.is_fed(data)
	interactable.enabled = _interactive or _fed
	if data != null:
		interactable.tool_kind = data.interact_tool_kind
	if brain != null:
		interactable.priority = brain.interact_priority()
	interactable.interacted.connect(_on_interacted)
	# guardacostas-capture: every peer's soldiers, which a captive's "Soltar" handle keeps away from.
	if data != null and data.behavior == CreatureData.Behavior.SEARCH_CAPTURE:
		add_to_group(FreeHandle.SOLDIER_GROUP)
	# A client's first drawn frame: the synced clock and state (a mid-lap joiner's spawn state) put the
	# boat on its loop before anything is drawn.
	if is_patrol() and not multiplayer.is_server():
		view().step_client(self, 0.0)


# el-cocodrilo: whoever it holds is free when it leaves the island for any reason (host only: a client's
# brain holds nobody).
func _exit_tree() -> void:
	if brain != null:
		brain.drop_hold(self)


## Adds the synchronizer that sends position, facing, state and whose head it sits on to the
## clients; the session does it for the creatures it spawns, so a creature outside the session has
## none.
func attach_sync() -> void:
	var config := SceneReplicationConfig.new()
	var properties: Array[String] = [".:net_position", ".:net_step", ".:facing", ".:state_id", ".:perch_peer", ".:windup", ".:stir_level", ".:asleep", ".:voice_serial", ".:tangled", ".:hit_serial", ".:bleeding"]
	# el-tigre: a bodied boss's health reaches every peer for its bar.
	if data != null and data.boss_kind == CreatureData.BossKind.CREATURE:
		properties.append(".:health_left")
	# el-galleguito: a perch rider's thefts, so the robbed player's own peer says its line.
	if data != null and data.behavior == CreatureData.Behavior.PERCH_RIDE:
		properties.append_array([".:theft_serial", ".:theft_peer"])
	if is_patrol():
		# guardacostas-stealth decision 10: the clock and the aim, from which a client derives the rest.
		properties.append_array([".:route_t", ".:beam", ".:alert_serial", ".:alert_cause", ".:light_on"])
		# la-vigilancia: the level, from which every peer derives the period and the reach.
		properties.append(".:vigilance")
		# guardacostas-capture design.md §13: the squad's dinghy and its calls.
		properties.append_array([".:squad_state", ".:landing", ".:dinghy_t", ".:squad_serial", ".:squad_call"])
		# candela-lejos: what the squad came for, from which every peer knows where nobody watches.
		properties.append(".:called_to")
		# la-chalupa: a stolen dinghy is drawn on no peer.
		properties.append(".:dinghy_stolen")
	for property: String in properties:
		config.add_property(NodePath(property))
		config.property_set_spawn(NodePath(property), true)
		config.property_set_replication_mode(NodePath(property), SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	# bicho-que-se-ve-venir: a theft is rare, so it is sent when it happens and not with every place.
	if steals(data):
		for property: String in [".:haul", ".:haul_from", ".:haul_count"]:
			config.add_property(NodePath(property))
			config.property_set_spawn(NodePath(property), true)
			config.property_set_replication_mode(NodePath(property), SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	var sync := MultiplayerSynchronizer.new()
	sync.name = SYNC_NAME
	sync.replication_interval = SyncPace.FAST_S
	sync.replication_config = config
	sync.synchronized.connect(_follow)
	add_child(sync)
	_sync = sync


# sin-brincos: whether this peer only draws it (a client in a session).
func _is_drawn_only() -> bool:
	return is_inside_tree() and not is_multiplayer_authority()


# Client: a state of the host's came.
func _follow() -> void:
	if not net_position.is_finite():
		return
	if not _followed:
		_followed = true
		var session := CoopSession.of(self)
		_host_clock = session.host_clock if session != null else HostClock.new()
		set_process(true)
	_motion.take(HostClock.seconds(net_step), net_position)


# Client only: it goes along the host's places. A patrol on its loop is placed by the loop.
func _process(_delta: float) -> void:
	if is_patrol() and view().runs(self):
		_runs_itself = true
		return
	var now_s: float = Time.get_ticks_usec() / 1000000.0
	if _runs_itself:
		_runs_itself = false
		_motion.settle_from(_host_clock, now_s, position)
	position = _motion.drawn(_host_clock, now_s, position)


## camina-parejo D10: how far its drawing was let go without its having walked there; ZERO on the host. Whoever
## reads a walk from where it is drawn takes this off first.
func let_go_px() -> Vector2:
	return _motion.let_go


## te-llevan-preso: whether it is drawn where the host has it, but for the little a client is behind. What it does comes
## to a client at once and its place some frames later: one set down elsewhere is still drawn where it was meanwhile.
## A patrol on its loop is always where its clock has it.
func has_come() -> bool:
	if not _followed or (is_patrol() and view().runs(self)):
		return true
	return position.distance_to(net_position) <= SnapshotInterpolator.JUMP_PX


# Host: what a client sees of it, for the pace it is sent at. A patrol on its loop is drawn from its
# clock, which every peer runs, so its place says nothing new; but while everybody at the dominoes
# lets the night run, only the host's clock runs faster, and it is said as anything that moves.
func _shown_state() -> Array:
	var state: Array = [facing, state_id, perch_peer, windup, stir_level, asleep, voice_serial, tangled, hit_serial, bleeding, theft_serial, health_left]
	if not is_patrol():
		state.append(position)
		return state
	state.append_array([alert_serial, light_on, vigilance, squad_state, landing, dinghy_t, squad_serial, dinghy_stolen])
	if not view().runs(self):
		state.append_array([position, beam])
	elif not is_equal_approx(Engine.time_scale, 1.0):
		state.append(route_t)
	return state


## True for a patrol boat (its data has a loop to run).
func is_patrol() -> bool:
	return data != null and data.patrol != null and data.behavior == CreatureData.Behavior.PATROL_ROUTE


## The boat's loop and light, built on first use (patrol boats only).
func view() -> PatrolView:
	if patrol_view == null:
		patrol_view = PatrolView.of(self)
	return patrol_view


func cell() -> Vector2i:
	return CreatureNav.cell_of(position)


## la-nevera-a-la-deriva: the home range its machine keeps round `nest`, in tiles: its own when a set
## piece gave it one, else its data's `prowl_tiles` (0: none).
func prowl_range() -> float:
	if home_range_tiles > 0.0:
		return home_range_tiles
	return data.prowl_tiles if data != null else 0.0


## True for a creature that leaves by itself after its lifetime (the crossing's shark) or rides
## along with a crossing: it passes through and is not one of the island's creatures. Host only: a
## client's copy has no lifetime and is not marked.
func is_passing() -> bool:
	return passing or lifetime_s >= 0.0


func state_name() -> StringName:
	return brain.state_name() if brain != null else &"NONE"


## The interact prompt names the creature.
func prompt_target(_by: Node, locale: String) -> String:
	return data.get_display_name(locale) if data != null else ""


## Host: runs the brain for `delta` seconds. A client creature, or one with no world, only waits.
func advance(delta: float) -> void:
	if is_inside_tree() and not multiplayer.is_server():
		return
	if lifetime_s >= 0.0:
		lifetime_s -= delta
		if lifetime_s <= 0.0:
			queue_free()
		return
	# la-herida: a cut bleeds whatever else it is doing (asleep, in a net, fleeing).
	if bleed_left_s > 0.0 and bleed(delta):
		return
	# enredado: a tangled creature waits the net out: nothing of it runs.
	if tangled_s > 0.0:
		tangled_s = maxf(tangled_s - delta, 0.0)
		windup = 0.0
		if brain != null:
			brain.drop_hold(self)
		return
	if world == null or data == null:
		return
	# noisy-nests: its stir meter runs whether or not it has a brain, and asleep too (noise wakes it).
	if data.stir != null:
		if stir == null:
			stir = Stir.new()
		_listen()
		stir.tick(self, world, delta)
	# sueno-acumulado: asleep, its brain does not run.
	if asleep:
		windup = 0.0
		if brain != null:
			brain.drop_hold(self)
		sleep_left_s -= delta
		if sleep_left_s <= 0.0:
			wake()
		return
	if _fed and Feeding.auto(self, world):
		return
	if brain == null:
		return
	windup = 0.0
	brain.tick(self, world, delta)
	state_id = brain.state


## Host (sueno-acumulado): puts it to sleep; each sleep of this creature lasts the data's
## `sleep_repeat_factor` of the one before, never under `sleep_min_s`. Returns the seconds it sleeps.
func sleep_for(base_s: float) -> float:
	var length: float = sleep_length(data, base_s, sleeps)
	sleeps += 1
	asleep = true
	sleep_left_s = length
	windup = 0.0
	return length


## How long the sleep after `before` earlier ones lasts for a creature of `of_data`.
static func sleep_length(of_data: CreatureData, base_s: float, before: int) -> float:
	return maxf(base_s * pow(of_data.sleep_repeat_factor, before), of_data.sleep_min_s)


## Host: it wakes (its time is up, or noise woke it).
func wake() -> void:
	asleep = false
	sleep_left_s = 0.0


## True when it has a verb of its own to offer now (its INTERACT counter, while its brain allows).
func has_own_interaction() -> bool:
	return _interactive and brain != null and brain.can_interact(self)


# Host: its stir meter hears the world's noises.
func _listen() -> void:
	if _listening or world == null or not is_instance_valid(world.events):
		return
	_listening = true
	world.events.noise_made.connect(_on_world_noise)


func _on_world_noise(at: Vector2, radius_tiles: float, source: StringName) -> void:
	if stir != null and data != null and data.stir != null:
		stir.hear(self, at, radius_tiles, source)


## lo-que-no-responde (InteractPrompt.waiting_lines): why `by`'s press on it would do nothing now, or "". What
## the player gives it from the hand is always taken.
func wait_key(by: Node) -> StringName:
	if brain == null or not by is PlayerBody or not _interactive or Feeding.held_counter(self, by) != null:
		return &""
	return brain.wait_key(by as PlayerBody)


## A player shoos it from `by`; true if it fled. Out of reach (the counter's radius) is refused.
func shoo(by: Node2D) -> bool:
	# sueno-acumulado, perro-flaco: what the player has in hand may be something it takes.
	if _fed and by is PlayerBody and Feeding.feed(self, by as PlayerBody):
		if brain != null:
			state_id = brain.state
		return true
	var counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	if counter == null or brain == null or by.global_position.distance_to(global_position) > counter.radius_tiles * CreatureNav.TILE:
		return false
	# los-ratones: a counter that names items needs one of them in hand.
	if not CreatureHandle.holds_for(data, by):
		return false
	var fled: bool = brain.shoo(self, by)
	state_id = brain.state
	return fled


## Host (la-pelea): `by` struck it for `amount`. It turns on its attacker (its brain decides how),
## or, at no health left, dies: its loot lands where it stood, the run counts the kill, every peer
## sees it go. Returns true when the blow killed it.
func struck(amount: float, by: Node2D) -> bool:
	if slain or data == null or data.health <= 0 or amount <= 0.0:
		return false
	health_left -= amount
	hit_serial += 1
	if asleep:
		wake()
	if health_left > 0.0:
		if brain != null and world != null and by is PlayerBody:
			brain.on_struck(self, world, by as PlayerBody)
			state_id = brain.state
		return false
	# lo-armado-cumple: a last answer to the blow that killed it.
	if brain != null and world != null and by is PlayerBody:
		brain.on_killed(self, world, by as PlayerBody)
	_die()
	return true


## Host (la-herida): a weapon's cut: it bleeds `per_s` health a second for `seconds`. A new cut keeps
## the longer time and the stronger rate; nothing adds up. Nothing for a creature that cannot be
## struck or is already dying.
func cut(seconds: float, per_s: float) -> void:
	if slain or data == null or data.health <= 0 or health_left <= 0.0 or seconds <= 0.0 or per_s <= 0.0:
		return
	bleed_left_s = maxf(bleed_left_s, seconds)
	bleed_per_s = maxf(bleed_per_s, per_s)


## Host (la-herida): `delta` seconds of its cut's bleeding. No flash and no new turn on anyone (a
## drip is no blow); at no health left it dies as from a blow. Returns true when it died of it.
func bleed(delta: float) -> bool:
	if slain or bleed_left_s <= 0.0 or delta <= 0.0:
		return false
	var step: float = minf(delta, bleed_left_s)
	health_left -= step * bleed_per_s
	bleed_left_s -= step
	if bleed_left_s <= 0.0:
		bleed_left_s = 0.0
		bleed_per_s = 0.0
	if health_left > 0.0:
		return false
	_die()
	return true


## loot-fling: where the `piece`-th thing it drops lands, from its body: round it on a golden-angle
## spiral, LOOT_THROW_PX out, turned by its name so two kills do not drop alike.
func loot_offset(piece: int) -> Vector2:
	var turn: float = float(hash(String(name)) & 0xff) / 256.0 * TAU
	return Vector2.from_angle(turn + float(piece) * LOOT_TURN) * LOOT_THROW_PX


## Whether an animal of `of_data`'s kind carries off what is not its own.
static func steals(of_data: CreatureData) -> bool:
	return of_data != null and not (of_data.steal_from.is_empty() and of_data.steal_item_ids.is_empty())


## Host (bicho-que-se-ve-venir): it has just taken one or more of `id`: out of `body`'s hands, or, with none, from
## where it lay. Every peer sees it.
func took(id: StringName, body: PlayerBody = null) -> void:
	haul = id
	haul_from = 0
	if body != null and is_inside_tree():
		var session := CoopSession.of(self)
		haul_from = session.peer_of(body) if session != null else 0
	haul_count += 1


func _any_carried() -> StringName:
	for id: StringName in carried:
		return id
	return &""


## Host: it takes `count` of `id` as they were: `uses` left and `spoil_left_s` of freshness, -1 for a
## fresh one, out of `from`'s hands or off the ground. Call it only for what it really took.
func carry(id: StringName, count: int, uses: int = -1, spoil_left_s: float = -1.0, from: PlayerBody = null) -> void:
	var had: int = carried.get(id, 0)
	var item := GameState.content.get_entry(&"items", id) as ItemData
	var arriving: float = spoil_left_s if spoil_left_s >= 0.0 or item == null else item.spoil_s
	var stack: InventorySlot = _carried_stacks.get(id)
	if had == 0 or stack == null:
		stack = InventorySlot.new()
		stack.uses_left = uses
		stack.spoil_left_s = arriving
		_carried_stacks[id] = stack
	else:
		stack.spoil_left_s = (stack.spoil_left_s * had + arriving * count) / float(had + count)
	carried[id] = had + count
	took(id, from)


## Host: the uses left of the `id` it carries, -1 for a fresh one.
func carried_uses(id: StringName) -> int:
	var stack: InventorySlot = _carried_stacks.get(id)
	return -1 if stack == null else stack.uses_left


## Host: the freshness left of the `id` it carries, -1 for a fresh one.
func carried_spoil(id: StringName) -> float:
	var stack: InventorySlot = _carried_stacks.get(id)
	return -1.0 if stack == null else stack.spoil_left_s


## The stack `inventory` would give up first for `id` (`remove_id`'s), as it is now; an empty one when
## it carries none. Read it before taking the unit.
static func stack_of(inventory: Inventory, id: StringName) -> InventorySlot:
	for slot: InventorySlot in inventory.slots:
		if not slot.is_empty() and slot.item_id == id:
			return slot.copy()
	return InventorySlot.new()


# Host: the loot on the ground, the kill counted, the puff on every peer, and gone.
func _die() -> void:
	slain = true
	health_left = 0.0
	bleed_left_s = 0.0
	if brain != null:
		brain.drop_hold(self)
	interactable.enabled = false
	var session := CoopSession.of(self)
	if session != null:
		# loot-fling: each piece is thrown a short way out, round the body, and drawn flying there.
		var piece: int = 0
		for id: StringName in data.loot:
			if data.loot[id] > 0:
				session.spawn_pickup(id, data.loot[id], position + loot_offset(piece), 0.0, position)
				piece += 1
		# What it stole falls where it died.
		for id: StringName in carried:
			if carried[id] > 0:
				var dropped := session.spawn_pickup(id, carried[id], position + loot_offset(piece), 0.0, position)
				if dropped != null:
					dropped.uses_left = carried_uses(id)
					dropped.spoil_left_s = carried_spoil(id)
				piece += 1
		carried.clear()
		# coop-full-run: a counted kill is counted by every client too (its album).
		session.show_kill(global_position, data.id if world != null else CoopSession.UNCOUNTED_KILL, name)
		# la-hazana: a kill worth a libreta line (a boss, the first moray) is written by every peer.
		session.tell_feat(StringName("kill_%s" % data.id))
	if world != null:
		world.record.count_kill(data.id)
		world.record.set_flag(RunRecord.HUNTED_FLAG)
	queue_free()


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)
		if _sync != null and not multiplayer.get_peers().is_empty():
			_sync.replication_interval = _pace.step(_shown_state(), delta)
	elif brain != null:
		brain.state = state_id
		if is_patrol():
			view().step_client(self, delta)
	# Every peer: the prompt follows the synced state (a nest is kicked in only while it is quiet).
	# A creature that only takes food follows the same rule; with no brain it is offered while awake.
	if (_interactive or _fed) and brain != null:
		interactable.enabled = brain.can_interact(self)
	elif _fed:
		interactable.enabled = not asleep


func _on_interacted(by: Node) -> void:
	if multiplayer.is_server() and by is Node2D:
		shoo(by as Node2D)

