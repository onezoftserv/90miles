class_name StructureLook
extends Node2D
## A structure's look (art-pass "Palms", "Camp structures", "Raft site and raft", "Drop shadows";
## design.md D18, D22, T6-T10): the `Look` child of a palm, fire, rain catcher, build site, raft,
## workbench, island sign, raft cajón or fogón, in `art_view`. Every frame it reads its structure's fields (a palm's
## coconuts, a fire's `lit`, a catcher's cups, a site's deposits, progress and `built`, a raft's
## integrity) and shows the frame StructureArt picks, standing bottom-centre on the structure's
## origin, with the shadow its kind names. A raft and its site lean toward land by their look offset
## (art-terrain-polish D3), shadow and all. It never writes the structure. Each peer draws the state
## it holds: palm coconuts, fire burn-out and rain cups are host state a client does not receive
## today, so a client's look follows its own copy (design.md D18's risk note). A palm leans in the
## trade wind and in a storm (PalmWind), read from the peer's own copy of the sky.

const SCENE_PATH: String = "res://scenes/art/structure_look.tscn"
const NODE_NAME: StringName = &"Look"
## SeeThrough, loaded when a palm is drawn and not named: it reads the players, whose scripts load the
## palm and site scenes that hold this look, so naming it here would load them in a cycle.
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"
## The fire's light reaches as far as its company (art-mood-pass D2).
const SURVIVAL_TUNING: SurvivalTuning = preload("res://resources/survival_tuning.tres")

## la-balsa-de-verdad: under every actor and its shadow, over the ground and its decals: a raft's deck is
## walked on, so nobody is drawn behind it. que-se-vea-el-pescao: and under what is built on it (RaftFittingsLook.ISLAND_Z),
## for the raft sorts its parts by the row each stands on.
const UNDERFOOT_Z: int = -3
## a-la-primera: a fire somebody stands on is drawn before their body, so one laid at a player's own feet is
## seen the moment it catches. Their feet are on it within FEET_ACROSS_PX either side and FEET_BELOW_PX below.
const FEET_ACROSS_PX: float = 10.0
const FEET_BELOW_PX: float = 9.0

## Read once per look; every look shares the one resource.
var data: StructureArtData = StructureArtData.standard()
## A palm's look (art-prop-polish D4): picked once from its island's art key (IslandSource.art_key) and its cell, and
## kept; -1 until it is drawn. A palm on no island draws today's palm, look 0.
var palm_look: int = -1
## palmas-al-viento: how far this palm's crown leans now (a skew about its trunk base; 0 upright),
## set every step from PalmWind. Other kinds never lean.
var lean_skew: float = 0.0
## art-mood-pass D2: a fire's light, made on its first step (other kinds never have one).
var fire_light: PointLight2D = null
## la-candela-viva: a fire's living part (flame, embers, sparks, smoke), made on its first step, and how much of
## its light is drawn as it comes up and dies down.
var flames: FireLook = null
var _ease: LightEase = LightEase.new()
## la-candela-viva: the drops in a rain catcher's tarp, made with the first rain.
var drops: CatcherRain = null
## The flame of a raft's stove, over its tin.
var stove_flame: FlameOver = null
## cada-cual-en-su-fila: a fire with the pot and the sticks on it, sorted past the feet of whoever stands on it; made
## when somebody first does.
var _front: FrontRow = null
## ultima-vuelta: how far behind its foot it is sorted, in px: a bench or a board with room behind it
## (DecorArtData.depth_at; the island sets it). Nobody is stopped by either, and whoever stood on its row was
## drawn behind it, head and all, as were the finds a row behind.
var depth: float = 0.0
## ultima-vuelta: what lies in a raft's site, made the first time one is drawn.
var pieces: RaftPieces = null
## de-la-mano-al-sitio: this peer saw the site before half its work, as the host has it: what comes next, it sees come.
var _saw_heap: bool = false
## lo-que-el-ciclon-se-lleva: a tied raft's ropes, made when it is first drawn tied.
var moorings: RaftMoorings = null
var _art: ArtTuning = ArtTuning.standard()
# Seconds since the palm was last shaken (`rattle`).
var _rattled_s: float = INF
# la-tierra-viva: the palm's coconuts when one let go, and how long the look goes on drawing one fewer
# unless the count changes first.
var _loose_of: int = 0
var _loose_left_s: float = 0.0
# Seconds since the last step, and whether there was one: the first is never put off.
var _unseen_s: float = 0.0
var _stepped: bool = false
# telefono-humilde: what this step shows. A sprite hidden and shown again is drawn anew, so each is told once.
var _still_on: bool = false
var _coconuts_on: bool = false
var _nest_on: bool = false
var _sprite_on: bool = false

@onready var shadow: DropShadow = $Shadow
## Palms, the workbench, the stake marker and the sign post: one frame.
@onready var still: Sprite2D = $Still
## Palm overlays, drawn over the palm in this order.
@onready var coconuts: Sprite2D = $Coconuts
@onready var nest: Sprite2D = $Nest
## Fires, rain catchers, the raft site's stages and the raft.
@onready var sprite: AnimatedSprite2D = $Sprite


## A new look, for a structure made with `new()` (its `_init` adds it, as its Interactable is).
static func create() -> StructureLook:
	var look := (load(SCENE_PATH) as PackedScene).instantiate() as StructureLook
	look.name = NODE_NAME
	return look


func _process(delta: float) -> void:
	_rattled_s += delta
	_loose_left_s = maxf(_loose_left_s - delta, 0.0)
	# del-agua-a-la-balsa: as an animal is (fuera-de-cuadro), one off the screen is worked out AWAY_S apart.
	_unseen_s += delta
	if _stepped and _unseen_s < CreatureLook.AWAY_S and not is_on_screen():
		return
	step(_unseen_s)
	_unseen_s = 0.0
	_stepped = true


## Whether the structure is on this peer's screen, or as near it as its light and its smoke reach.
func is_on_screen() -> bool:
	return get_viewport_rect().grow(CreatureLook.SCREEN_MARGIN_PX).has_point(get_global_transform_with_canvas().origin)


## el-tiempo-se-ve-venir: this palm's crown shakes as a coconut is shaken loose (CocoDrops). Held still
## under "Reducir destellos".
func rattle() -> void:
	if not HurtCues.reduce_flashes:
		_rattled_s = 0.0


## la-tierra-viva: one coconut leaves the crown now: the look draws one fewer until the palm's own count
## says so, or for `for_s` seconds (a palm stripped meanwhile drops nothing). Returns where it hung, in
## global coordinates.
func let_go(for_s: float) -> Vector2:
	var drawn: int = coconuts_drawn()
	var point: Vector2 = data.coconut_points[drawn - 1] if drawn > 0 and drawn <= data.coconut_points.size() else data.nest_point
	var palm := get_parent() as Palm
	_loose_of = palm.coconuts if palm != null else 0
	_loose_left_s = for_s
	return global_position + PalmWind.crown_offset(point + data.palm_crown(palm_look), lean_skew)


## Draws the structure as it is now, `delta` seconds on (INF, a test's: with nothing left half way).
func step(delta: float = INF) -> void:
	var structure := get_parent()
	var kind: StringName = StructureArt.kind_of(structure)
	var site := structure as BuildSite
	var stages: SpriteFrames = data.site_frames_for(site.recipe.id) if site != null and site.recipe != null else null
	if stages != null:
		kind = StructureArt.KIND_RAFT_SITE
	var lean: Vector2 = _lean(structure, kind)
	z_index = UNDERFOOT_Z if data.underfoot.has(kind) else 0
	_still_on = false
	_coconuts_on = false
	_nest_on = false
	_sprite_on = false
	match kind:
		StructureArt.KIND_PALM:
			_show_palm(structure as Palm)
		StructureArt.KIND_FIRE:
			# A fire that burned before this peer came is seen as it is, with no moment played.
			if flames == null and _was_there_first(structure):
				delta = INF
			_play(data.fire, StructureArt.fire_frame((structure as Fire).lit))
			_burn(structure as Fire, delta)
			_light_fire((structure as Fire).lit, delta)
			_stand_before(structure as Fire)
		StructureArt.KIND_RAIN_CATCHER:
			_play(data.rain_catcher, StructureArt.catcher_frame((structure as RainCatcher).cups))
			_rain_in(structure as RainCatcher, delta)
		StructureArt.KIND_RAFT_SITE:
			var lies: Dictionary[StringName, int] = _arrived(site)
			var stage: StringName = StructureArt.site_stage(lies, site.tags_deposited, site.progress())
			if stage == StructureArt.SITE_HALF_BUILT and _saw_heap:
				_rise(site)
			_saw_heap = site.holds_state() and stage != StructureArt.SITE_HALF_BUILT
			_play(stages, stage, lean)
			_lay_pieces(site, lies)
		StructureArt.KIND_RAFT:
			# By the share of its maximum, which a fitting raises (island-stop), leaning toward land (C14).
			_play(data.raft, StructureArt.vessel_frame((structure as Raft).integrity, (structure as Raft).max_integrity), lean)
			_moor(structure as Raft)
		StructureArt.KIND_STAKE:
			if StructureArt.site_marker_shown(site.built):
				_show_still(data.still_for(kind))
		StructureArt.KIND_WORKBENCH:
			_show_still(data.still_for(kind))
		StructureArt.KIND_SIGN:
			# a-la-vista: words written on a thing (a boat's name, a paper on a door) are in the thing's picture.
			_show_still(null if (structure as IslandSign).on_thing else data.sign_texture((structure as IslandSign).look))
			# los-trastos-del-monte: it opens round whoever is behind it; lo-que-el-ciclon-se-lleva: and round what is, low or tall.
			if _still_on and still.material == null:
				(load(SEE_THROUGH_PATH) as GDScript).call(&"over_board", still, depth)
		StructureArt.KIND_LOCKER:
			var locker := structure as RaftLocker
			_play(data.raft_locker, StructureArt.locker_frame(PutFly.landed(locker, &"", locker.used()), locker.slot_count()))
			# que-se-vea-el-pescao: nobody is stopped by the box and it is stowed in from every side: it opens round whoever is behind it.
			if sprite.material == null:
				(load(SEE_THROUGH_PATH) as GDScript).call(&"over_board", sprite, 0.0)
		StructureArt.KIND_STOVE:
			var burns: bool = (structure as RaftStove).seen_lit()
			_play(data.raft_stove, StructureArt.stove_frame(burns))
			if stove_flame == null:
				stove_flame = FlameOver.over(sprite)
			stove_flame.follow(burns)
	still.visible = _still_on
	coconuts.visible = _coconuts_on
	nest.visible = _nest_on
	sprite.visible = _sprite_on
	_place_shadow(kind, frame(), _still_on or _sprite_on, lean)
	_stand_back(structure as CanvasItem)


# ultima-vuelta: the picture stays where it is and is sorted `depth` px farther back.
func _stand_back(structure: CanvasItem) -> void:
	if depth <= 0.0 or structure == null:
		return
	structure.y_sort_enabled = true
	position.y = -depth
	still.position.y = depth
	if shadow.visible:
		shadow.position.y += depth


# ultima-vuelta: the plan in the sand and what is put in, until the half-built raft stands there.
func _lay_pieces(site: BuildSite, lying: Dictionary[StringName, int]) -> void:
	var lies: bool = _sprite_on and sprite.animation != StructureArt.SITE_HALF_BUILT
	if lies and pieces == null:
		pieces = RaftPieces.new()
		pieces.name = "Pieces"
		add_child(pieces)
	if pieces == null:
		return
	pieces.visible = lies
	if lies:
		pieces.show_what_is_in(lying, site.recipe.inputs, sprite.offset)


# de-la-mano-al-sitio: what lies in `site`: of all that was put in, what is not still on its way from somebody's hands.
static func _arrived(site: BuildSite) -> Dictionary[StringName, int]:
	var lies: Dictionary[StringName, int] = {}
	for id: StringName in site.deposited:
		lies[id] = PutFly.landed(site, id, site.deposited[id])
	return lies


## de-la-mano-al-sitio: where `count` more of `id` come to lie in this site's picture on `had` of it (global pixels);
## Vector2.INF where it has no place for them.
func piece_spot(id: StringName, had: int, count: int) -> Vector2:
	var site := get_parent() as BuildSite
	if pieces == null or site == null or site.recipe == null:
		return Vector2.INF
	var spot: Vector2 = pieces.middle_of(id, had, count, site.recipe.inputs.get(id, 0), sprite.offset)
	return global_position + spot if spot.is_finite() else Vector2.INF


# de-la-mano-al-sitio: the heap has just become half a raft before this peer's eyes: it lands as a finished one does.
func _rise(site: BuildSite) -> void:
	if site.get_parent() == null:
		return
	var puff := BuildPuff.new()
	puff.position = site.position
	puff.look = self
	puff.half = true
	spread(puff)
	site.get_parent().add_child(puff)


## de-la-mano-al-sitio: `puff` opens under this site's picture and as wide, where that lies to one side of its cell.
func spread(puff: BuildPuff) -> void:
	var site := get_parent() as BuildSite
	var stages: SpriteFrames = data.site_frames_for(site.recipe.id) if site != null and site.recipe != null else null
	if stages != null:
		puff.spread_over(stages.get_frame_texture(StructureArt.SITE_HALF_BUILT, 0).get_size(), _lean(site, StructureArt.KIND_RAFT_SITE))


# lo-que-el-ciclon-se-lleva: the ropes of a raft tied down, over it and under its fittings.
func _moor(raft: Raft) -> void:
	if moorings == null:
		if not raft.tied:
			return
		moorings = RaftMoorings.new()
		moorings.name = "Moorings"
		add_child(moorings)
	var session := CoopSession.of(raft)
	moorings.follow(raft.tied, session.terrain if session != null else TerrainQuery.new(), raft.position, sprite.offset + sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_size() / 2.0)


# que-se-vea-el-pescao: what roasts over the fire and the pot on it are on the side of whoever stands on it that the
# flame is on, or the fish was behind the head of who had just put it there. cada-cual-en-su-fila: all of it goes one row
# past their feet and no further, so whoever stands in front of them both is before it, as before anything.
func _stand_before(fire: Fire) -> void:
	var past_px: float = _past_feet_on(fire)
	if _front == null:
		if past_px <= 0.0:
			return
		_front = FrontRow.of(fire, [self, fire.pot, fire.roast] as Array[Node2D])
	_front.stand(past_px)


# a-la-primera: the players of this peer's world who stand on `structure`, their feet at its middle or a little under it:
# how far below it the row just past the lowest of those feet is, in whole pixels, as the renderer sorts. 0: nobody does.
func _past_feet_on(structure: Node2D) -> float:
	var past_px: float = 0.0
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		if player == null or player.multiplayer != structure.multiplayer:
			continue
		var off: Vector2 = player.global_position - structure.global_position
		if absf(off.x) <= FEET_ACROSS_PX and off.y >= 0.0 and off.y <= FEET_BELOW_PX:
			past_px = maxf(past_px, floorf(player.global_position.y + 0.5) - floorf(structure.global_position.y + 0.5) + 1.0)
	return past_px


## cada-cual-en-su-fila: the row (global y) the thing is on among people: that of its own place, and for a fire somebody
## stands on the one past their feet.
func row() -> float:
	return (get_parent() as Node2D).global_position.y + (_front.px if _front != null else 0.0)


# A canvas item that comes back into the tree hangs from its parent again, and not from the row.
func _exit_tree() -> void:
	_front = null


## The frame shown now: the animation's name, or the kind for a one-frame structure; empty when
## nothing is drawn.
func frame() -> StringName:
	if sprite.visible:
		return sprite.animation
	if still.visible:
		return StructureArt.kind_of(get_parent())
	return StructureArt.NO_FRAME


## como-lo-traes: the top of the frame drawn now, in the look's own pixels; 0 while no frame of the kinds that
## change as they are worked (a fire, a raft, its site) is drawn. Where it stands at rest: `sprite.position` is only
## the wobble of somebody's work (WorkFx).
func frame_top() -> float:
	return sprite.offset.y if sprite.visible else 0.0


## Where a perched gull stands on this palm, in global coordinates: its look's nest point, leaning
## with the crown (palmas-al-viento D6).
func nest_point() -> Vector2:
	return global_position + PalmWind.crown_offset(data.perch_point(palm_look), lean_skew)


## What the crown is drawn with: a gull up in it wears the same, so it opens with its nest round whoever
## stands behind (las-matas-de-verdad).
func crown_material() -> Material:
	return still.material


## The coconuts this look draws (0 to 3).
func coconuts_drawn() -> int:
	if not coconuts.visible:
		return 0
	return data.coconut_overlays.find(coconuts.texture) + 1


# The nest is layout data: the palm's index among the island's palms in `layout.nest_palms`. A palm
# that is not on an island has no nest.
func _show_palm(palm: Palm) -> void:
	var layout := _layout_of(palm)
	if palm_look < 0:
		palm_look = 0
		if layout != null:
			var cell := Vector2i((palm.position / IslandLayout.TILE).floor())
			palm_look = StructureArt.palm_look(IslandSource.art_key(layout), cell, data.palm_look_count())
		add_to_group(PalmWind.GROUP)
	_show_still(data.palm_texture(palm_look))
	_see_through_palm()
	var crown: Vector2 = still.offset + data.palm_crown(palm_look)
	var loose: int = 1 if _loose_left_s > 0.0 and palm.coconuts == _loose_of else 0
	var shown: int = StructureArt.coconuts_shown(palm.coconuts - loose)
	if shown > 0 and shown <= data.coconut_overlays.size():
		coconuts.texture = data.coconut_overlays[shown - 1]
		coconuts.offset = crown
		_coconuts_on = true
	if layout != null and StructureArt.shows_nest(palm.get_index(), layout.nest_palms):
		nest.texture = data.nest
		nest.offset = crown
		_nest_on = true
	# palmas-al-viento D3: the crown leans in the wind about the trunk base, its coconuts and nest
	# with it; upright in any weather that does not lean the palms.
	lean_skew = PalmWind.skew_now(PalmWind.cell_of(palm.global_position), _art) + PalmWind.rattle(_rattled_s)
	still.skew = lean_skew
	coconuts.skew = lean_skew
	nest.skew = lean_skew


# las-matas-de-verdad: a palm is three people tall, so it turns see-through round whoever stands behind
# it (SeeThrough), its coconuts and nest with it: one node, one material, the same points for the three.
func _see_through_palm() -> void:
	if still.material != null or (load(SEE_THROUGH_PATH) as GDScript).call(&"over", still) == null:
		return
	coconuts.material = still.material
	nest.material = still.material


# The island's layout, read by name: the island's script preloads the palm and raft scenes, which
# hold this look, so naming its class here would load them in a cycle.
func _layout_of(palm: Palm) -> IslandLayoutData:
	var palms := palm.get_parent()
	var island: Node = palms.get_parent() if palms != null else null
	return island.get(&"layout") as IslandLayoutData if island != null else null


func _show_still(texture: Texture2D) -> void:
	if texture == null:
		return
	still.texture = texture
	still.offset = StructureArt.frame_offset(texture.get_size())
	_still_on = true


func _play(frames: SpriteFrames, animation: StringName, lean: Vector2 = Vector2.ZERO) -> void:
	if frames == null or animation == StructureArt.NO_FRAME or not frames.has_animation(animation):
		return
	if sprite.sprite_frames != frames:
		sprite.sprite_frames = frames
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)
	sprite.offset = StructureArt.frame_offset(frames.get_frame_texture(animation, 0).get_size()) + lean
	_sprite_on = true


# art-terrain-polish D3 (C14): how far a kind with a look offset (the raft and its site) leans toward
# the land beside its origin, read every step from its session's terrain, so a site placed before
# the session's terrain is set still leans the right way once it is. Off a session the ground is
# TerrainQuery's featureless beach, as Raft.work_offset reads it.
func _lean(structure: Node, kind: StringName) -> Vector2:
	if not data.look_offsets.has(kind) or not structure is Node2D:
		return Vector2.ZERO
	var session := CoopSession.of(structure)
	var terrain: TerrainQuery = session.terrain if session != null else TerrainQuery.new()
	var cell := Vector2i(((structure as Node2D).position / float(IslandLayout.TILE)).floor())
	var side: int = StructureArt.land_side(terrain, cell)
	return data.look_offset(kind, side) + Vector2(0.0, StructureArt.land_drop(terrain, cell, side))


# la-candela-viva: the drops that fall in a catcher's tarp.
func _rain_in(catcher: RainCatcher, delta: float) -> void:
	var falls: bool = catcher.raining()
	if drops == null and falls:
		drops = CatcherRain.new()
		drops.name = &"Drops"
		add_child(drops)
	if drops != null:
		drops.follow(falls, catcher.cups, sprite.offset, delta)


# la-candela-viva: the flame over the wood, bright whatever the night is, and the smoke over it.
func _burn(fire: Fire, delta: float) -> void:
	if flames == null:
		flames = FireLook.over(sprite)
	flames.pool = fire_light
	flames.follow(fire, delta)


# Whether this peer is joining and has not heard yet how the world stands: what the host sent it by then was
# there before it.
static func _was_there_first(structure: Node) -> bool:
	var session := CoopSession.of(structure)
	return session != null and session.is_inside_tree() and not session.multiplayer.is_server() and session.world_state.is_empty()


# art-mood-pass D2 (owner Q13 (a)): a lit fire lights a pool of hard rings exactly as far as its
# company reaches, scaled by how dark the sky's tint is (none by day) and flickering with the flame's
# frame through the art tuning's table, held at the table's mean under "Reducir destellos". Embers
# give no light. la-candela-viva: it comes up and dies down in a few steps, and is weaker while the
# fire burns low. Drawing only.
func _light_fire(lit: bool, delta: float) -> void:
	if fire_light == null:
		fire_light = PointLight2D.new()
		fire_light.name = "FireLight"
		fire_light.blend_mode = Light2D.BLEND_MODE_ADD
		fire_light.shadow_enabled = false
		fire_light.texture_scale = 1.0
		fire_light.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fire_light.color = _art.fire_light_color
		fire_light.texture = FireGlow.texture(FireGlow.radius_px(SURVIVAL_TUNING.company_radius_tiles), _art.fire_ring_values)
		add_child(fire_light)
	var dark: float = darkness(WeatherManager.sky)
	var share: float = _ease.step(delta, lit)
	fire_light.visible = share > 0.0 and dark > 0.0
	if not fire_light.visible:
		return
	fire_light.energy = _art.fire_light_energy * dark * _flicker() * flames.light() * share


## How dark the tint `sky` is drawn in is now, from 0 (as bright as day) to 1 (as dark as a calm night).
static func darkness(sky: WorldSky) -> float:
	if sky == null:
		return 0.0
	var night: Color = sky.tuning.phase_tints[DataEnums.DayPhase.NIGHT]
	var full: float = 1.0 - night.get_luminance()
	if full <= 0.0:
		return 0.0
	return clampf((1.0 - DayNightTint.drawn(sky).get_luminance()) / full, 0.0, 1.0)


# The flicker factor of the flame's current frame, or the table's mean held steady.
func _flicker() -> float:
	var table: PackedFloat32Array = _art.fire_flicker
	if table.is_empty():
		return 1.0
	if HurtCues.reduce_flashes:
		var total: float = 0.0
		for factor: float in table:
			total += factor
		return total / table.size()
	return table[posmod(sprite.frame, table.size())]


func _place_shadow(kind: StringName, shown: StringName, drawn: bool, lean: Vector2) -> void:
	var size: int = data.shadow_for(kind, shown)
	shadow.visible = drawn and size >= 0
	# de-la-mano-al-sitio: also while it has none: what the work shakes goes back to where it was when the shaking began
	# (WorkFx), and the first shadow may come before it ends.
	shadow.position = data.shadow_offsets.get(kind, Vector2.ZERO) + lean
	if shadow.visible and shadow.size != size:
		shadow.size = size as DropShadow.Size
