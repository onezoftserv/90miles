class_name Creature
extends Node2D
## One creature of the island or the crossing (creatures-ai), read from its CreatureData: a generic
## scene, a brain from the data's behavior. Host only: the host ticks the brain and the session
## syncs position, facing and state; a client draws the creature and never moves or damages with
## it. `world` is set on the host's creatures only.

const SCENE: PackedScene = preload("res://scenes/creatures/creature.tscn")
const SYNC_NAME: StringName = &"Sync"
const SYNC_INTERVAL_S: float = 0.1
## creature-tells: every creature in the tree (a pack call looks its own kind up here).
const GROUP: StringName = &"creatures"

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
## Where it lives (a gull's palm).
var nest: Vector2 = Vector2.ZERO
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
var light_on: bool = false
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

# It has an INTERACT counter: its prompt shows while its brain allows (CreatureBrain.can_interact).
var _interactive: bool = false

@onready var interactable: Interactable = $Interactable


static func make(creature_data: CreatureData) -> Creature:
	var made := SCENE.instantiate() as Creature
	made.data = creature_data
	made.brain = CreatureBrain.for_behavior(creature_data.behavior)
	return made


func _ready() -> void:
	add_to_group(GROUP)
	var shoo_counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	interactable.hold_time_s = data.interact_hold_s if data != null else 0.0
	if data != null and not data.interact_prompt_id.is_empty():
		interactable.prompt_id = data.interact_prompt_id
	_interactive = shoo_counter != null
	interactable.enabled = _interactive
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


## Adds the synchronizer that sends position, facing, state and whose head it sits on to the
## clients; the session does it for the creatures it spawns, so a creature outside the session has
## none.
func attach_sync() -> void:
	var config := SceneReplicationConfig.new()
	var properties: Array[String] = [".:position", ".:facing", ".:state_id", ".:perch_peer", ".:windup"]
	if is_patrol():
		# guardacostas-stealth decision 10: the clock and the aim, from which a client derives the rest.
		properties.append_array([".:route_t", ".:beam", ".:alert_serial", ".:light_on"])
		# guardacostas-capture design.md §13: the squad's dinghy and its calls.
		properties.append_array([".:squad_state", ".:landing", ".:dinghy_t", ".:squad_serial", ".:squad_call"])
	for property: String in properties:
		config.add_property(NodePath(property))
		config.property_set_spawn(NodePath(property), true)
		config.property_set_replication_mode(NodePath(property), SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	var sync := MultiplayerSynchronizer.new()
	sync.name = SYNC_NAME
	sync.replication_interval = SYNC_INTERVAL_S
	sync.replication_config = config
	add_child(sync)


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
	if world == null or brain == null:
		return
	windup = 0.0
	brain.tick(self, world, delta)
	state_id = brain.state


## A player shoos it from `by`; true if it fled. Out of reach (the counter's radius) is refused.
func shoo(by: Node2D) -> bool:
	var counter := CreatureBrain.counter_for(data, CreatureCounterData.Trigger.INTERACT)
	if counter == null or brain == null or by.global_position.distance_to(global_position) > counter.radius_tiles * CreatureNav.TILE:
		return false
	var fled: bool = brain.shoo(self, by)
	state_id = brain.state
	return fled


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		advance(delta)
	elif brain != null:
		brain.state = state_id
		if is_patrol():
			view().step_client(self, delta)
	# Every peer: the prompt follows the synced state (a nest is kicked in only while it is quiet).
	if _interactive and brain != null:
		interactable.enabled = brain.can_interact(self)


func _on_interacted(by: Node) -> void:
	if multiplayer.is_server() and by is Node2D:
		shoo(by as Node2D)

