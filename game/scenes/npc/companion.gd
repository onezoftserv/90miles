class_name CompanionBody
extends Node2D
## papo (npcs-dialogue "Companions"): a companion travelling with the party, standing on the
## island the party is on. The host spawns it through the session's entity spawner (so every peer,
## a joiner too, has it at the same path) and frees it with the island; the CompanionKeeper moves
## it and steps its meters, and this node only shows them: its position and state reach every
## client through its MultiplayerSynchronizer. It answers the companion state contract (the HUD's
## badges), carries its flask's Ánimo aura, and its talk point reports a talk or a drink handed over
## to the keeper on the host. It has no collision and no place in the players' group, so nothing
## that hunts or blocks players sees it.

## Loaded when first made: the scene holds this script, so it cannot be preloaded here.
const SCENE_PATH: String = "res://scenes/npc/companion.tscn"
const SYNC_NAME: StringName = &"Sync"
const SYNC_INTERVAL_S: float = 0.1
const SYNCED: Array[String] = [".:position", ".:health", ".:thirst", ".:flask", ".:alive", ".:facing_left", ".:statuses", ".:afraid", ".:fled", ".:doses", ".:hunger"]
## The session's entity payload kind.
const KIND: String = "companion"
const CONTENT_TYPE: StringName = &"npcs"
const DEAD_TINT: Color = Color(0.75, 0.75, 0.75)

var npc_id: StringName = &""
var data: NpcData = null
## The state the host sets and every client is sent.
var health: float = CompanionState.FULL:
	set(value):
		health = value if is_finite(value) else health
var thirst: float = CompanionState.FULL:
	set(value):
		thirst = value if is_finite(value) else thirst
## la-jama: its hunger, 0 to 100.
var hunger: float = CompanionState.FULL:
	set(value):
		hunger = clampf(value, 0.0, CompanionState.FULL) if is_finite(value) else hunger
## 0 to 1, or CompanionState.NO_FLASK.
var flask: float = CompanionState.NO_FLASK:
	set(value):
		flask = value if is_finite(value) else flask
## el-chino: frightened by a lit fire near it at night, as the host has it.
var afraid: bool = false
## tania: in the water, fled from a squad, as the host has it.
var fled: bool = false
## alfredo: the daily doses it carries, as the host has them (CompanionState.NO_DOSES for none).
var doses: int = CompanionState.NO_DOSES
## dayana: the ids of its active statuses (a broken ankle), as the host has them. la-tablilla: a
## change redraws their overlays, on the host (show_state) and on every client (the sync).
var statuses: PackedStringArray = PackedStringArray():
	set(value):
		statuses = value
		_draw_statuses()
var alive: bool = true:
	set(value):
		alive = value
		_draw_alive()
var facing_left: bool = false:
	set(value):
		facing_left = value
		if sprite != null:
			sprite.flip_h = value
		_draw_statuses()
## AnimoAuras reads it (the `animo_auras` group): the flask's aura while alive, none once dead.
var animo_aura_id: StringName:
	get:
		return CompanionVitals.aura_of(CompanionState.from_variant(companion_state()), data.companion if data != null else null)

## la-gente-tambien: it called out a line of `state` (yusnavy's stone and rope, every peer).
signal called(state: StringName)

## la-gente-tambien: how it is drawn (drawing only; null with the art stripped).
var look: CompanionLook = null

@onready var interactable: Interactable = $Interactable
## Drawing only (`art_view`).
@onready var sprite: Sprite2D = get_node_or_null(^"Sprite") as Sprite2D


## The body of NPC `id` from `catalog` at `at`, synced, or null for an id that is not a companion.
static func make(id: Variant, entity_name: String, at: Vector2, catalog: ContentCatalog) -> CompanionBody:
	if not (id is StringName or id is String) or catalog == null or not catalog.has_entry(CONTENT_TYPE, StringName(id)):
		return null
	var npc := catalog.get_entry(CONTENT_TYPE, StringName(id)) as NpcData
	if npc == null or npc.companion == null:
		return null
	var body := (load(SCENE_PATH) as PackedScene).instantiate() as CompanionBody
	body.npc_id = npc.id
	body.data = npc
	body.name = entity_name
	body.position = at
	var start := CompanionState.starting(npc)
	body.health = start.health
	body.thirst = start.thirst
	body.flask = start.flask
	body.doses = start.doses
	for status: StringName in start.statuses:
		body.statuses.append(String(status))
	body.attach_sync()
	return body


func _enter_tree() -> void:
	add_to_group(CompanionState.GROUP)
	add_to_group(AnimoAuras.GROUP)


func _ready() -> void:
	if sprite != null and data != null:
		sprite.texture = NpcLookData.frame_of(npc_id)
		sprite.flip_h = facing_left
	_draw_alive()
	_draw_statuses()
	interactable.interacted.connect(_on_used)
	# los-bichos-vivos: on a client its figure and shadow walk between two synced places.
	GlideParts.give(self, [sprite, get_node_or_null(^"Shadow") as Node2D])
	look = CompanionLook.give(self)


## The host's values reach every client (a joiner gets them with its first sync).
func attach_sync() -> void:
	var config := SceneReplicationConfig.new()
	for property: String in SYNCED:
		config.add_property(NodePath(property))
		config.property_set_spawn(NodePath(property), true)
		config.property_set_replication_mode(NodePath(property), SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	var sync := MultiplayerSynchronizer.new()
	sync.name = SYNC_NAME
	sync.replication_interval = SYNC_INTERVAL_S
	sync.replication_config = config
	add_child(sync)


## The companion state contract (CompanionState): what this peer holds.
func companion_state() -> Dictionary:
	var block: CompanionData = data.companion if data != null else null
	return {
		"npc_id": npc_id, "health": health, "max_health": block.max_health if block != null else CompanionState.FULL,
		"thirst": thirst, "has_meters": block.has_meters if block != null else true, "alive": alive,
		"statuses": Array(statuses), "flask": flask, "afraid": afraid, "fled": fled, "doses": doses,
		"hunger": hunger,
	}


## The host: the keeper's state, as this body shows it.
func show_state(state: CompanionState) -> void:
	health = state.health
	thirst = state.thirst
	hunger = state.hunger
	flask = state.flask
	afraid = state.afraid
	fled = state.fled
	doses = state.doses
	var ids := PackedStringArray()
	for id: StringName in state.statuses:
		ids.append(String(id))
	if ids != statuses:
		statuses = ids
	alive = state.alive


## The prompt's words for `by` (Interactable.prompt_target asks its parent): talk, or fill the flask
## while `by` holds something it takes.
func prompt_target(by: Node, locale: String) -> String:
	var own := keeper()
	if own == null or data == null:
		return data.get_display_name(locale) if data != null else ""
	return own.call(&"prompt_for", self, by, locale)


## lo-que-dice-la-tarjeta: the tool `by` is missing to open the food in their hand for it, or NONE
## (InteractPrompt.tool_lines asks an interactable's parent).
func missing_tool(by: Node) -> DataEnums.Capability:
	var own := keeper()
	return own.call(&"missing_tool", data.companion, by) if own != null and data != null and alive else DataEnums.Capability.NONE


## The run's CompanionKeeper on this peer (the one in its group with this node's multiplayer), or
## null. Found by its group, so this scene loads nothing of the run's keepers.
func keeper() -> Node:
	if not is_inside_tree():
		return null
	for node: Node in get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer == multiplayer and not node.is_queued_for_deletion():
			return node
	return null


func _on_used(by: Node) -> void:
	var own := keeper()
	if own != null and by is PlayerBody:
		own.call(&"used", self, by)


# la-tablilla: the overlays of the active statuses over the figure (Dayana's splint).
func _draw_statuses() -> void:
	if sprite != null and data != null and data.companion != null:
		StatusOverlays.draw(sprite, data.companion.statuses, statuses)


# A dead companion lies on its side and offers nothing (la-gente-tambien: its look has it fall first).
func _draw_alive() -> void:
	if interactable != null:
		interactable.enabled = alive
	if sprite != null:
		sprite.rotation = 0.0 if alive else -PI / 2.0
		sprite.modulate = Color.WHITE if alive else DEAD_TINT
