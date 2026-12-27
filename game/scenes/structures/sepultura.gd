class_name Sepultura
extends Interactable
## el-entierro (survival-meters "Burying a companion", coop-networking "The funeral on every peer",
## art-pass "The grave's look"): a dead companion's grave. The host spawns it through the session's
## entity spawner (CoopSession.spawn_grave), so every peer has it at the same path, a joiner gets it with
## its work, its gulls and whether it is closed with its first sync, and the host frees it with the
## island's other entities when the party travels. Over a washed-up body it draws the companion's own
## dead figure, on its back; over a body ashore that body is the figure. Holding interact digs a
## spadeful: it only reports the hold (with the tool in hand, if any); the keeper (Entierro) decides on
## the host. Closed, it stays as a mound under the cross the keeper raises. Drawing is client-side and
## never changes the simulation.

const KIND: String = "grave"
const SCENE_PATH: String = "res://scenes/structures/sepultura.tscn"
const GRAVES: StringName = &"graves"
const SYNC_NAME: StringName = &"Sync"
const SYNC_INTERVAL_S: float = 0.25
const SYNCED: Array[String] = [".:depth", ".:gulls", ".:closed"]
const PROMPT_ID: StringName = &"dig_grave"
const TOOL_KIND: StringName = &"grave"
const TARGET_LINE: StringName = &"entierro_target"
const CONTENT_TYPE: StringName = &"npcs"
## art-pass "The grave's look": the open pit beside the body, the buried cache's mound once closed and
## the gull's flight frames circling over it.
const PIT_ART: SpriteFrames = preload("res://assets/art/decals/hueco_frames.tres")
const PIT_LOOK: StringName = &"open"
const PIT_FOOT_PX: float = 8.0
const PIT_OFFSET: Vector2 = Vector2(14.0, 0.0)
## Beside a body ashore, which lies on the grave's own place: past its head or its feet, whichever way it fell.
const PIT_BY_BODY: Vector2 = Vector2(30.0, 0.0)
const MOUND_ART: SpriteFrames = preload("res://assets/art/decals/buried_cache_frames.tres")
const MOUND_LOOK: StringName = &"buried"
const MOUND_FOOT_PX: float = 4.0
const GULL_ART: SpriteFrames = preload("res://assets/art/creatures/seagull_frames.tres")
const GULL_LOOK: StringName = &"move_side"
const GULLS: int = 3
const GULL_RADIUS_PX: float = 14.0
const GULL_HEIGHT_PX: float = 22.0
const GULL_TURN_S: float = 4.0
const GULL_FRAME_S: float = 0.15
## Above the players and what stands near the grave (relative to the grave's own -1).
const GULL_Z: int = 3
## The figure: the companion's own lying frame, eyes shut, greyed, as a dead companion is drawn, with its head away
## from the pit.
const FIGURE_LOOK: StringName = &"dead"
const FIGURE_PLACE: Transform2D = Transform2D(Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(-11.0, 0.0))
const FIGURE_TINT: Color = Color(0.75, 0.75, 0.75)

## The companion buried here.
var npc_id: StringName = &""
## Whether it draws the companion's figure (a washed-up body) or the companion's own body lies here.
var figure: bool = false
## Spadefuls dug: the host's, and on a client the host's last word.
var depth: int = 0:
	set(value):
		if value == depth:
			return
		depth = value
		queue_redraw()
## The gulls came and circle over it.
var gulls: bool = false:
	set(value):
		if value == gulls:
			return
		gulls = value
		_follow_look()
## Closed: the body is in, the mound stands and nothing more is dug.
var closed: bool = false:
	set(value):
		if value == closed:
			return
		closed = value
		enabled = not value
		_follow_look()

var tuning: EntierroTuning = EntierroTuning.standard()
var _words: HudText = HudText.load_default()
var _figure_texture: Texture2D = null
var _clock_s: float = 0.0
# The gulls fly over everything near them: a layer of their own above the grave's flat drawing.
var _gull_layer: Node2D = null


## The grave of companion `id` from `catalog` at `at`, synced, or null for an id that names no companion
## or a `with_figure` that is not a bool (a client receives the payload).
static func make(id: Variant, entity_name: String, at: Vector2, with_figure: Variant, catalog: ContentCatalog) -> Sepultura:
	if not (id is StringName or id is String) or not with_figure is bool or catalog == null:
		return null
	if not catalog.has_entry(CONTENT_TYPE, StringName(id)):
		return null
	var npc := catalog.get_entry(CONTENT_TYPE, StringName(id)) as NpcData
	if npc == null or npc.companion == null:
		return null
	var grave := (load(SCENE_PATH) as PackedScene).instantiate() as Sepultura
	grave.npc_id = npc.id
	grave.figure = with_figure
	grave.name = entity_name
	grave.position = at
	grave.attach_sync()
	return grave


func _init() -> void:
	prompt_id = PROMPT_ID
	tool_kind = TOOL_KIND
	hold_time_s = EntierroTuning.standard().dig_hold_s
	# Flat on the sand, under the players and the things that stand up.
	z_index = -1


func _enter_tree() -> void:
	super._enter_tree()
	add_to_group(GRAVES)


func _ready() -> void:
	if figure:
		_figure_texture = NpcLookData.pose_frame_of(npc_id, FIGURE_LOOK)
	_gull_layer = Node2D.new()
	_gull_layer.name = "Gulls"
	_gull_layer.z_index = GULL_Z
	_gull_layer.draw.connect(_draw_gulls)
	add_child(_gull_layer)
	_follow_look()


## The host's values reach every client (a joiner gets them with its first sync).
func attach_sync() -> void:
	var config := SceneReplicationConfig.new()
	for property: String in SYNCED:
		config.add_property(NodePath(property))
		config.property_set_spawn(NodePath(property), true)
		config.property_set_replication_mode(NodePath(property), SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	var sync := MultiplayerSynchronizer.new()
	sync.name = SYNC_NAME
	sync.replication_interval = SYNC_INTERVAL_S
	sync.replication_config = config
	add_child(sync)


## Whether the grave is still open (the body not laid in).
func is_open() -> bool:
	return not closed


func usable_by(by: Node) -> bool:
	if closed:
		return false
	var keeper := Entierro.of(CoopSession.of(self))
	return keeper != null and keeper.can_dig(by as PlayerBody)


func prompt_id_for(by: Node) -> StringName:
	return tool_prompt_id(by)


## «la tumba de Marisol», in `locale`.
func prompt_target(_by: Node, locale: String) -> String:
	# lo-nunca-leido: "la tumba del Chino".
	return (_words.line(TARGET_LINE, locale) % companion_name(locale)).replace(" de El ", " del ")


## The companion's name in `locale`, or its id.
func companion_name(locale: String) -> String:
	return Entierro.name_of(npc_id, locale)


func _process(delta: float) -> void:
	_clock_s += delta
	if _gull_layer != null:
		_gull_layer.queue_redraw()


func _follow_look() -> void:
	set_process(gulls and not closed)
	queue_redraw()
	if _gull_layer != null:
		_gull_layer.queue_redraw()


func _draw() -> void:
	if closed:
		PropLook.draw(self, MOUND_ART, MOUND_LOOK, MOUND_FOOT_PX)
		return
	if depth > 0:
		var share: float = clampf(float(depth) / float(maxi(tuning.depth, 1)), 0.0, 1.0)
		var scale_by: float = 0.5 + 0.5 * share
		draw_set_transform(PIT_OFFSET if figure else PIT_BY_BODY, 0.0, Vector2(scale_by, scale_by))
		PropLook.draw(self, PIT_ART, PIT_LOOK, PIT_FOOT_PX)
		draw_set_transform(Vector2.ZERO)
	if figure and _figure_texture != null:
		draw_set_transform_matrix(FIGURE_PLACE)
		draw_texture(_figure_texture, PlayerPose.sprite_offset(PlayerPose.Pose.DEAD), FIGURE_TINT)
		draw_set_transform(Vector2.ZERO)


## Whether the gulls are drawn circling over it now.
func gulls_drawn() -> bool:
	return gulls and not closed


# Three gulls circling over the body, a third of a turn apart, on their own layer.
func _draw_gulls() -> void:
	if not gulls_drawn() or GULL_ART == null or not GULL_ART.has_animation(GULL_LOOK):
		return
	var frames: int = GULL_ART.get_frame_count(GULL_LOOK)
	if frames == 0:
		return
	var texture: Texture2D = GULL_ART.get_frame_texture(GULL_LOOK, int(_clock_s / GULL_FRAME_S) % frames)
	for nth: int in GULLS:
		var angle: float = TAU * (_clock_s / GULL_TURN_S + float(nth) / float(GULLS))
		var at := Vector2(cos(angle) * GULL_RADIUS_PX, sin(angle) * GULL_RADIUS_PX * 0.5 - GULL_HEIGHT_PX)
		_gull_layer.draw_texture(texture, (at - texture.get_size() / 2.0).floor())
