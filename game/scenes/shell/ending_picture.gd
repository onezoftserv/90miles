class_name EndingPicture
extends Node2D
## The ending's picture (las-estampas; endings-progression "The ending's picture", "Who stands in the
## picture"): built once from an EndingArtData and the run's summary, and drawn by the landing card
## in its 2x view behind the scene's pages. The ground is a TerrainView child over `terrain` (the
## art's rows); over it lie the flat props (a pier, a deck) and the footprints; then the standing
## props, the people and the empty chairs, sorted by their feet; the lamps sit over the tint, which
## covers everything else. The people are the run's: the living players in the summary's order in
## their own looks, then the companions who arrived (design D3). Drawing only (`art_view`): made on
## each peer from its own summary, never sent, never read by the simulation.

enum Kind { PLAYER, NPC }

const TERRAIN_SCENE: PackedScene = preload("res://scenes/art/terrain_view.tscn")
const SHADOW_SCENE: PackedScene = preload("res://scenes/art/shadow.tscn")
## The pose drawn when a look has no frame for the one asked.
const FALLBACK_POSE: StringName = &"idle_down"
## The shadow under a figure sits this far under its feet, as on the island (player_look.tscn).
const SHADOW_DROP_PX: float = 1.5
const GROUND_NAME: StringName = &"Ground"
const FLAT_NAME: StringName = &"Flat"
const STAGE_NAME: StringName = &"Stage"
const LAMPS_NAME: StringName = &"Lamps"
const TINT_NAME: StringName = &"Tint"
## The lamps are drawn over the tint, on a layer of the picture's own view.
const LAMPS_LAYER: int = 1

## Read by the TerrainView child: the art's ground.
var terrain: GridTerrain = null
## The data the picture was built from.
var art: EndingArtData = null
## Who stands, in drawing order (`standing`): {kind, slot, pinta} for a player, {kind, npc, lead} for
## a companion.
var people: Array[Dictionary] = []
## Where each of `people` stands (feet, px), in the same order.
var places: Array[Vector2] = []
## What lies on each empty chair, in order (null: a bare chair).
var chairs: Array[Texture2D] = []
## Where each empty chair stands (feet, px).
var chair_places: Array[Vector2] = []
## The vessel the party landed in (EndingScene.vessel_of) and the props shown for it and the flags.
var landed_in: int = EndingScene.NO_VESSEL
var shown_props: Array[EndingPropData] = []

# "<look key>|<slot>|<pose>" -> a player's still frame, the clothing in the slot's colour.
static var _stills: Dictionary[String, Texture2D] = {}


func _init() -> void:
	name = &"EndingPicture"
	add_to_group(&"art_view")


## Builds the picture of `with_art` for `summary`'s run; `catalog` names the NPCs and routes. Once.
func build(with_art: EndingArtData, summary: RunSummary, catalog: ContentCatalog) -> void:
	art = with_art
	terrain = art.grid()
	var ground := TERRAIN_SCENE.instantiate() as Node2D
	ground.name = GROUND_NAME
	add_child(ground)
	var flat := Node2D.new()
	flat.name = FLAT_NAME
	add_child(flat)
	var stage := Node2D.new()
	stage.name = STAGE_NAME
	stage.y_sort_enabled = true
	add_child(stage)
	landed_in = EndingScene.vessel_of(summary, catalog)
	for prop: EndingPropData in art.props:
		if prop != null and prop.shows(landed_in, summary.flags):
			shown_props.append(prop)
			(flat if prop.flat else stage).add_child(prop_sprite(prop))
	if art.trail.size() >= 2:
		var trail := Footprints.new()
		trail.name = &"Trail"
		trail.marks = trail_marks(art.trail, art.trail_step_px)
		flat.add_child(trail)
	people = standing(summary, catalog, summary.ending_id)
	places = spots_for(art, people)
	for index: int in people.size():
		var still: Texture2D = still_of(people[index], art.lead_pose if people[index].get("lead", false) else art.pose)
		if still != null:
			stage.add_child(figure(still, places[index], "Figure%d" % index))
	var guard_still: Texture2D = guard_frame(art.guard_pose)
	for index: int in art.guards.size():
		if guard_still != null:
			stage.add_child(figure(guard_still, art.guards[index], "Guard%d" % index))
	# los-que-se-quedan: whose place it is.
	for index: int in mini(art.hosts.size(), art.hosts_at.size()):
		var host_still: Texture2D = still_of({"kind": Kind.NPC, "npc": art.hosts[index], "lead": false}, art.host_pose)
		if host_still != null:
			stage.add_child(figure(host_still, art.hosts_at[index], "Host%d" % index))
	if art.chair != null:
		chairs = losses(summary, catalog, summary.ending_id)
		for index: int in chairs.size():
			var at: Vector2 = (art.chairs_at + art.chairs_step * index).round()
			chair_places.append(at)
			stage.add_child(chair_sprite(art.chair, chairs[index], at, art.chair_icon_offset, "Chair%d" % index))
	if not art.lights.is_empty():
		var layer := CanvasLayer.new()
		layer.name = LAMPS_NAME
		layer.layer = LAMPS_LAYER
		var lamps := Lamps.new()
		lamps.points = art.lights
		layer.add_child(lamps)
		add_child(layer)
	var tint := CanvasModulate.new()
	tint.name = TINT_NAME
	tint.color = art.tint
	add_child(tint)


## las-estampas-guardadas: ending `id`'s picture as the "Finales" page shows it, or null when it has none:
## one player in `pinta`, landed by the art's `album_route`, with its `album_party` and the chairs of its
## `album_lost`.
static func for_album(id: StringName, pinta: String, catalog: ContentCatalog) -> EndingPicture:
	var found: Variant = EndingScene.IDS.find_key(id)
	var album: EndingArtData = EndingArtData.of(found) if found != null else null
	if album == null:
		return null
	var run := RunSummary.new()
	run.ending_id = found
	run.entries.append({"peer": CoopSession.HOST_ID, "dead": false, "route_id": album.album_route})
	run.looks[CoopSession.HOST_ID] = {"slot": 0, "pinta": pinta}
	for npc: StringName in album.album_party:
		run.companion_fates[npc] = EndingRoleData.NpcEndState.ARRIVED
	for npc: StringName in album.album_lost:
		run.companion_fates[npc] = EndingRoleData.NpcEndState.DIED
	var made := EndingPicture.new()
	made.build(album, run, catalog)
	return made


## The figures drawn, in `people` order then the guards (each a Node2D at its feet with a Shadow and
## a Sprite child).
func figures() -> Array[Node2D]:
	var found: Array[Node2D] = []
	var stage := get_node_or_null(NodePath(STAGE_NAME))
	if stage == null:
		return found
	for child: Node in stage.get_children():
		if String(child.name).begins_with("Figure") or String(child.name).begins_with("Guard"):
			found.append(child as Node2D)
	return found


## Who stands in the picture of `ending`, in order (design D3): the living players in `summary`'s
## entry order ({kind PLAYER, slot, pinta} from `summary.looks`, slot 0 and no pinta when it has none),
## then the companions who arrived, in id order ({kind NPC, npc, lead}), each only when it has a look
## file; `lead` marks the first whose NPC names `ending` as its arrival ending.
static func standing(summary: RunSummary, catalog: ContentCatalog, ending: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for entry: Dictionary in summary.entries:
		if entry.get("dead", false):
			continue
		var look: Dictionary = summary.looks.get(entry.get("peer", 0), {})
		found.append({"kind": Kind.PLAYER, "slot": int(look.get("slot", 0)), "pinta": String(look.get("pinta", ""))})
	var ids := PackedStringArray()
	for id: StringName in summary.companion_fates:
		if summary.companion_fates[id] == EndingRoleData.NpcEndState.ARRIVED:
			ids.append(String(id))
	ids.sort()
	var led: bool = false
	for id_text: String in ids:
		var id := StringName(id_text)
		if NpcLookData.of(id) == null:
			continue
		var npc := catalog.get_entry(&"npcs", id) as NpcData if catalog != null else null
		var lead: bool = not led and npc != null and EndingScene.IDS.has(ending) and npc.arrival_ending == ending
		led = led or lead
		found.append({"kind": Kind.NPC, "npc": id, "lead": lead})
	return found


## Where `people` stand under `with_art`: the lead at `lead_at` when the picture has one, the rest in
## its rows (`spots`), in order.
static func spots_for(with_art: EndingArtData, who: Array[Dictionary]) -> Array[Vector2]:
	var has_lead: bool = with_art.lead_at.x >= 0.0
	var in_rows: int = 0
	for person: Dictionary in who:
		if not (has_lead and person.get("lead", false)):
			in_rows += 1
	var row_spots: Array[Vector2] = spots(with_art, in_rows)
	var found: Array[Vector2] = []
	var next: int = 0
	for person: Dictionary in who:
		if has_lead and person.get("lead", false):
			found.append(with_art.lead_at.round())
		else:
			found.append(row_spots[next])
			next += 1
	return found


## `count` places in `with_art`'s rows: `party_per_row` to a row, each row centred on `party_at`,
## figures `party_step` apart, each next row `party_row_step` further; whole px.
static func spots(with_art: EndingArtData, count: int) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var per_row: int = maxi(with_art.party_per_row, 1)
	for index: int in count:
		@warning_ignore("integer_division")
		var row: int = index / per_row
		var column: int = index % per_row
		var in_row: int = mini(per_row, count - row * per_row)
		var from_middle: float = float(column) - float(in_row - 1) * 0.5
		found.append((with_art.party_at + with_art.party_step * from_middle + with_art.party_row_step * row).round())
	return found


## One entry per empty chair of `ending` (design D4): each lost companion in id order (any fate but
## arrived or stayed) with the `chair_icon` of its first role for this ending and fate that has one
## (null when none), then a bare chair (null) for each dead player. el-celular: a role whose
## conditions do not hold against the run's flags leaves nothing, as its line does not show.
static func losses(summary: RunSummary, catalog: ContentCatalog, ending: int) -> Array[Texture2D]:
	var found: Array[Texture2D] = []
	var ids := PackedStringArray()
	for id: StringName in summary.companion_fates:
		var fate: int = summary.companion_fates[id]
		if fate != EndingRoleData.NpcEndState.ARRIVED and fate != EndingRoleData.NpcEndState.STAYED:
			ids.append(String(id))
	ids.sort()
	for id_text: String in ids:
		var id := StringName(id_text)
		found.append(chair_icon_of(catalog.get_entry(&"npcs", id) as NpcData if catalog != null else null, ending, summary.companion_fates[id], summary.flags))
	for entry: Dictionary in summary.entries:
		if entry.get("dead", false):
			found.append(null)
	return found


## What `npc` leaves on its empty chair in `ending` for `fate`: the icon of its first ending role for
## that ending and fate that names one, or null. el-celular: only a role whose conditions hold against
## the run's `flags` (EndingScene.holds, as the scene picks its line), so Yunior's phone lies charged
## on his chair when his charger errand was done, and dead when it was not.
static func chair_icon_of(npc: NpcData, ending: int, fate: int, flags: Dictionary[StringName, bool] = {}) -> Texture2D:
	if npc == null:
		return null
	for role: EndingRoleData in npc.ending_roles:
		if role == null or role.chair_icon == null:
			continue
		if not role.endings.is_empty() and not role.endings.has(ending):
			continue
		if EndingScene.fills(role.npc_state, fate) and EndingScene.holds(role.conditions, flags):
			return role.chair_icon
	return null


## The footprints along `points`: one every `step_px` of the path, each {at, along, side}, `side`
## alternating -1 and 1 (left and right foot), `along` the way the path goes there; whole px.
static func trail_marks(points: PackedVector2Array, step_px: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if points.size() < 2 or step_px <= 0.0:
		return found
	var carried: float = 0.0
	var side: float = -1.0
	for index: int in points.size() - 1:
		var from: Vector2 = points[index]
		var to: Vector2 = points[index + 1]
		var length: float = from.distance_to(to)
		if length <= 0.0:
			continue
		var along: Vector2 = (to - from) / length
		var at_length: float = carried
		while at_length <= length:
			found.append({"at": (from + along * at_length).round(), "along": along, "side": side})
			side = -side
			at_length += step_px
		carried = at_length - length
	return found


## A standing prop: its texture or region, its bottom centre on its `at`.
static func prop_sprite(prop: EndingPropData) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = prop.texture
	sprite.centered = false
	if prop.region.size != Vector2i.ZERO:
		sprite.region_enabled = true
		sprite.region_rect = Rect2(prop.region)
	var size: Vector2 = prop.drawn_size()
	sprite.flip_h = prop.flip_h
	sprite.position = prop.at.round()
	sprite.offset = Vector2(-floorf(size.x * 0.5), -size.y)
	return sprite


## A person drawn as `still` with its feet on `at`: a Node2D with a large drop shadow and the sprite,
## offset as a player's on the island (PlayerPose.OFFSET).
static func figure(still: Texture2D, at: Vector2, node_name: String) -> Node2D:
	var node := Node2D.new()
	node.name = node_name
	node.position = at.round()
	var shadow := SHADOW_SCENE.instantiate() as DropShadow
	shadow.name = &"Shadow"
	shadow.position = Vector2(0.0, SHADOW_DROP_PX)
	node.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.name = &"Sprite"
	sprite.texture = still
	sprite.centered = false
	sprite.offset = PlayerPose.OFFSET
	node.add_child(sprite)
	return node


## An empty chair with its feet on `at`, and `icon` on its seat when there is one.
static func chair_sprite(chair: Texture2D, icon: Texture2D, at: Vector2, icon_offset: Vector2, node_name: String) -> Node2D:
	var node := Node2D.new()
	node.name = node_name
	node.position = at.round()
	var seat := Sprite2D.new()
	seat.name = &"Seat"
	seat.texture = chair
	seat.centered = false
	seat.offset = Vector2(-floorf(chair.get_width() * 0.5), -chair.get_height())
	node.add_child(seat)
	if icon != null:
		var left := Sprite2D.new()
		left.name = &"Icon"
		left.texture = icon
		left.position = icon_offset
		node.add_child(left)
	return node


## The still of `person` in `pose`: a player's slot look with their pinta, the clothing in the slot's
## colour; a companion's NPC look; null when there is none.
static func still_of(person: Dictionary, pose: StringName) -> Texture2D:
	if person.get("kind", Kind.PLAYER) == Kind.NPC:
		var npc_still: Texture2D = NpcLookData.pose_frame_of(person.get("npc", &""), pose)
		if npc_still == null and pose != FALLBACK_POSE:
			npc_still = NpcLookData.pose_frame_of(person.get("npc", &""), FALLBACK_POSE)
		return npc_still
	return player_still(int(person.get("slot", 0)), String(person.get("pinta", "")), pose)


## Frame 0 of `pose` of look slot `slot`'s look with `pinta` applied, the clothing key ramp swapped to
## the slot's row (as ScenePanel.player_portrait). Cached per look, slot and pose.
static func player_still(slot: int, pinta: String, pose: StringName) -> Texture2D:
	var look: PlayerLookData = Pinta.apply(BodyArt.standard().look_for_slot(clampi(slot, 0, NetPeers.MAX_PLAYERS - 1)), pinta)
	var key: String = "%s|%d|%s" % [look.cache_key() if look != null else "", slot, pose]
	if _stills.has(key):
		return _stills[key]
	var composed: ComposedLook = LookComposer.compose(look)
	var drawn: StringName = pose if composed.frames.has_animation(pose) else FALLBACK_POSE
	var frame: Texture2D = composed.frames.get_frame_texture(drawn, 0) if composed.frames.has_animation(drawn) else null
	var still: Texture2D = null
	if frame != null:
		var ramps: Image = ArtTuning.standard().player_ramps.get_image()
		var row: int = clampi(slot, 0, NetPeers.MAX_PLAYERS - 1) + 1
		still = ImageTexture.create_from_image(PaletteSwap.swap_rows(frame.get_image(), ramps, PaletteSwap.KEY_ROW, row))
	_stills[key] = still
	return still


## Frame 0 of `pose` of the coast guard squad's first soldier look, as the squad draws him; null when
## there is none.
static func guard_frame(pose: StringName) -> Texture2D:
	var guard_art: GuardacostasArt = GuardacostasArt.standard()
	if guard_art == null or guard_art.soldier_looks.is_empty():
		return null
	var composed: ComposedLook = LookComposer.compose(guard_art.soldier_looks[0])
	var drawn: StringName = pose if composed.frames.has_animation(pose) else FALLBACK_POSE
	return composed.frames.get_frame_texture(drawn, 0) if composed.frames.has_animation(drawn) else null


## Bare footprints on the sand (Solo's walk), drawn as the island's trail marks are: small and flat.
class Footprints extends Node2D:

	## Each {at, along, side} (EndingPicture.trail_marks).
	var marks: Array[Dictionary] = []

	func _draw() -> void:
		for mark: Dictionary in marks:
			var along: Vector2 = mark["along"]
			var across := Vector2(-along.y, along.x)
			var foot: Vector2 = mark["at"] + across * (1.5 * float(mark["side"]))
			for step: float in [-1.0, 0.0, 1.0]:
				draw_rect(Rect2((foot + along * step).round(), Vector2.ONE), TrailMark.PRINT)
			draw_rect(Rect2((foot + along * 2.5).round(), Vector2.ONE), TrailMark.PRINT_DARK)


## Small lamps over the tint: a bright point in a warm glow each.
class Lamps extends Node2D:
	const LAMP: Color = Color(0.984, 0.949, 0.212, 1.0)
	const LAMP_GLOW: Color = Color(0.875, 0.443, 0.149, 0.45)

	var points: PackedVector2Array = PackedVector2Array()
	## de-una-pantalla-a-otra: the lamp that is out now, or -1 (EndingLife).
	var out: int = -1:
		set(value):
			if out != value:
				out = value
				queue_redraw()

	func _draw() -> void:
		for index: int in points.size():
			if index == out:
				continue
			var at: Vector2 = points[index].round()
			draw_rect(Rect2(at - Vector2.ONE, Vector2(3.0, 3.0)), LAMP_GLOW)
			draw_rect(Rect2(at, Vector2.ONE), LAMP)
