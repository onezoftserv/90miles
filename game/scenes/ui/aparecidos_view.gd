class_name AparecidosView
extends Control
## animo-tiers, ui-shell "Los aparecidos" and "A teammate who is seeing things": what the local
## player sees while their `hallucinating` flag is on, and the small mark over any other player whose
## flag is on. One phantom at a time, from Aparecidos' schedule (run seed, peer id, the clock): a pale
## figure standing at the edge of the view (a dark shape if that spot is water), the raft-site arrow
## flickering toward nowhere, or a patrol chip's outline on the horizon band. A figure fades in, and
## fades out when its time is up, when the player comes within `dispel_px` of it, or when the flag
## goes off. It is drawn here, in the HUD layer, from state this peer already has: nothing is sent,
## nothing is read back, and the simulation never knows a phantom was shown. With "Reducir destellos"
## the false marks do not blink. Drawing only.
## lo-chiquito: the figure is a person of the game's own crowd with nothing left but three pale tones
## (phantom.gdshader), its legs coming apart above the ground; on water, a dark head and shoulders. Which
## person is the slot's own, so everyone who looks twice sees the same one.

const HEAD_GAP_PX: float = 5.0
const FIGURE_SHADER: Shader = preload("res://scenes/ui/phantom.gdshader")
## The row of a person's 32x32 frame the feet stand on, and the one the sea closes at.
const FEET_ROW: float = 31.0
const WATER_ROW: float = 20.0
## The shader's three tones, in the order of the tuning's.
const TONES: Array[StringName] = [&"line_tone", &"body_tone", &"light_tone"]

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Seconds; the session's clock once bound. Tests replace it.
var clock: Callable = func() -> float: return 0.0
## Nothing is drawn while a screen is shown over the run.
var screen_shown: bool = false
## The top HUD windows on show, which the false boat slides clear of as a true one does (RunHud).
var avoid: Callable = func() -> Array[Rect2]: return []
## no-ha-pasado: what is being said on screen, which the dots over a friend's head never cross (RunHud).
var said: Callable = func() -> Array[Rect2]: return []
## The two arrow textures the false arrow borrows (the real SiteArrow, set by RunHud).
var arrow_source: SiteArrow = null
## cada-flecha-su-nombre: what else stands at the picture's edge, in HUD pixels: the friends' arrows and their names, the
## smoke and the rag. The false one steps off them (RunHud).
var marks: Callable = func() -> Array[Rect2]: return []
var tuning: AnimoTuning = AnimoTuning.load_default()

## The figure on show; hidden while there is none.
var figure: Sprite2D = Sprite2D.new()

var _shown: Aparecidos.Phantom = null
var _alpha: float = 0.0
# Where the figure on show stands, in world pixels, and whether that spot is water.
var _anchor: Vector2 = Vector2.ZERO
var _on_water: bool = false
# The slot whose phantom the player dispelled by walking up to it: it does not come back.
var _dispelled_slot: int = -1
var _dispelled: int = 0
# telefono-humilde: whether the last picture had anything of this: nothing after nothing is not drawn again.
var _drew: bool = false


func _init() -> void:
	name = &"Aparecidos"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	figure.name = &"Figure"
	figure.centered = false
	figure.visible = false
	# It stands in the world: every window of the HUD lies over it.
	figure.z_index = -1
	var ghost := ShaderMaterial.new()
	ghost.shader = FIGURE_SHADER
	ghost.set_shader_parameter(&"cut_row", WATER_ROW)
	figure.material = ghost
	add_child(figure)


func _process(delta: float) -> void:
	step(delta)


func bind(run_session: CoopSession, peer_id: int) -> void:
	session = run_session
	local_peer = peer_id
	clock = run_session.clock
	_shown = null
	_alpha = 0.0


## The run's seed, 0 without one.
func run_seed() -> int:
	if not is_instance_valid(session):
		return 0
	var value: Variant = session.world_state.get("run_seed", 0)
	return value if value is int else 0


## Whether the local player sees phantoms now: alive, standing and with the flag on.
func seeing() -> bool:
	var body := _local()
	return body != null and body.meters.hallucinating and not body.meters.dead and not body.meters.downed


## One frame; _process calls it and tests step it by hand.
func step(delta: float) -> void:
	var body := _local()
	var now: float = _now()
	var due: Aparecidos.Phantom = null
	if seeing() and not screen_shown:
		due = Aparecidos.at(run_seed(), local_peer, now, tuning)
		if due != null and due.slot == _dispelled_slot:
			due = null
	if due != null and (_shown == null or due.slot != _shown.slot):
		_shown = due
		_anchor = body.global_position + due.offset
		_on_water = TerrainQuery.is_water(body.terrain.terrain_at(CreatureNav.cell_of(_anchor)))
		_alpha = 0.0 if due.kind == Aparecidos.Kind.WORLD else 1.0
	if _shown != null:
		var stays: bool = due != null and due.slot == _shown.slot
		if stays and _shown.kind == Aparecidos.Kind.WORLD and body.global_position.distance_to(_anchor) <= tuning.dispel_px:
			_dispelled_slot = _shown.slot
			_dispelled += 1
			stays = false
		if _shown.kind == Aparecidos.Kind.WORLD:
			_alpha = move_toward(_alpha, 1.0 if stays else 0.0, delta / maxf(tuning.fade_s, 0.001))
		elif not stays:
			_alpha = 0.0
		if not stays and _alpha <= 0.0:
			_shown = null
	_place_figure(body)
	var draws: bool = _shown != null or not tells().is_empty()
	if draws or _drew:
		queue_redraw()
	_drew = draws


## The phantom on show, or null.
func shown() -> Aparecidos.Phantom:
	return _shown


## How solid the phantom on show is, 0 to 1.
func alpha() -> float:
	return _alpha if _shown != null else 0.0


## Where the figure on show stands in the world; only read while one shows.
func anchor() -> Vector2:
	return _anchor


## Whether the figure on show is the shape in the water.
func on_water() -> bool:
	return _shown != null and _shown.kind == Aparecidos.Kind.WORLD and _on_water


## How many figures the player has dispelled by walking up to them.
func dispelled_count() -> int:
	return _dispelled


## The peers, other than the local one, whose player shows the seeing-things mark, sorted.
func tells() -> Array[int]:
	var peers: Array[int] = []
	if not is_instance_valid(session) or screen_shown:
		return peers
	for peer_id: int in session.peer_ids():
		if peer_id == local_peer:
			continue
		var player := session.body(peer_id)
		if player != null and player.meters.hallucinating and not player.meters.dead:
			peers.append(peer_id)
	return peers


## The false arrow's rect in HUD pixels; empty unless one shows, and where a window would take the real one away.
func arrow_rect() -> Rect2:
	return _arrow_places()[0]


## Where the false arrow's picture is: where the real one's would be, and nowhere where the real one would have none.
func arrow_picture_rect() -> Rect2:
	return _arrow_places()[1]


# cada-flecha-su-nombre: the false arrow and its picture, where the real one that points that way would have them now: it
# steps off a friend's name too, and is away with it under a list or at sea. Where the real one points the same way there is
# only that one: this one lies on it.
func _arrow_places() -> Array[Rect2]:
	if _shown == null or _shown.kind != Aparecidos.Kind.FALSE_ARROW or (arrow_source != null and arrow_source.away()):
		return [Rect2(), Rect2()]
	var usual: Rect2 = SiteArrow.place(SiteArrow.CENTRE + Vector2(SiteArrow.DIRECTIONS[_shown.octant]) * 1000.0)
	if arrow_source == null:
		return [usual, Rect2()]
	var others: Array[Rect2] = []
	others.assign(marks.call())
	var places: Array[Rect2] = arrow_source.places_of(usual, _shown.octant, others)
	if arrow_source.shown() and places.any(arrow_source.arrow_rect().intersects):
		var same: bool = arrow_source.direction() == SiteArrow.DIRECTIONS[_shown.octant]
		return [arrow_source.arrow_rect(false), arrow_source.picture_rect()] if same else [Rect2(), Rect2()] as Array[Rect2]
	return places


## The false patrol chip's rect in HUD pixels; empty unless one shows.
func chip_rect() -> Rect2:
	if _shown == null or _shown.kind != Aparecidos.Kind.FALSE_PATROL:
		return Rect2()
	var room: float = PatrolHorizon.BAND_WIDTH - PatrolHorizon.CHIP_SIZE.x - 2.0 * PatrolHorizon.edge_px()
	var windows: Array[Rect2] = []
	windows.assign(avoid.call())
	var left: float = PatrolHorizon.slide(PatrolHorizon.edge_px() + roundf(_shown.band * room), windows)
	return Rect2(Vector2(left, PatrolHorizon.MARK_TOP_PX), PatrolHorizon.CHIP_SIZE)


func _local() -> PlayerBody:
	return session.body(local_peer) if is_instance_valid(session) else null


func _hud_point(body: Node2D, world_point: Vector2) -> Vector2:
	return (to_hud.call(body.get_canvas_transform() * world_point) as Vector2).floor()


func _draw() -> void:
	for peer_id: int in tells():
		_draw_tell(session.body(peer_id))
	if _shown == null or _alpha <= 0.0:
		return
	var now: float = _now()
	var lit: bool = HurtCues.reduce_flashes or Aparecidos.blink_on(now, _shown.start_s, tuning)
	match _shown.kind:
		Aparecidos.Kind.FALSE_ARROW:
			if lit:
				_draw_arrow()
		Aparecidos.Kind.FALSE_PATROL:
			_draw_chip(lit)


# lo-que-viene: the false boat in the window a true one has, its bow to the view's middle; it never shows colours,
# which is what tells it from a true one.
func _draw_chip(lit: bool) -> void:
	var at: Rect2 = chip_rect()
	draw_style_box(get_theme_stylebox(&"panel", PatrolHorizon.FRAME), at.grow(PatrolHorizon.FRAME_PX))
	var chip: Texture2D = get_theme_icon(PatrolHorizon.OUTLINE_ICON, PatrolHorizon.ICON_TYPE)
	if lit and chip != null:
		var wide: float = -at.size.x if at.get_center().x > PatrolHorizon.BAND_WIDTH / 2.0 else at.size.x
		draw_texture_rect(chip, Rect2(at.position, Vector2(wide, at.size.y)), false)


# The figure, feet at its anchor: the slot's own person, or their head and shoulders on water.
func _place_figure(body: PlayerBody) -> void:
	figure.visible = _shown != null and _shown.kind == Aparecidos.Kind.WORLD and _alpha > 0.0 and body != null
	if not figure.visible:
		return
	figure.texture = figure_of(_shown.slot)
	figure.position = _hud_point(body, _anchor) - Vector2(16.0, WATER_ROW if _on_water else FEET_ROW)
	var ghost := figure.material as ShaderMaterial
	ghost.set_shader_parameter(&"in_water", _on_water)
	ghost.set_shader_parameter(&"solid", _alpha)
	var tones: PackedColorArray = tuning.water_tones if _on_water else tuning.figure_tones
	for i: int in TONES.size():
		ghost.set_shader_parameter(TONES[i], tones[i])


## Who the figure of slot `slot` was: one of the tuning's people, none of them a person with a name.
func figure_of(slot: int) -> Texture2D:
	return NpcLookData.frame_of(tuning.figure_looks[posmod(slot, tuning.figure_looks.size())])


func _draw_arrow() -> void:
	if arrow_source == null:
		return
	if arrow_source.straight == null or arrow_source.diagonal == null:
		return
	var places: Array[Rect2] = _arrow_places()
	if places[0].has_area():
		SiteArrow.draw_arrow(self, _shown.octant, places[0].get_center(), arrow_source.straight, arrow_source.diagonal)
	# sin-fiarse-del-color: as the real one, or its picture would tell which is which.
	if places[1].has_area():
		SiteArrow.draw_picture(self, places[1], arrow_source.picture())


## Where the dots over `player`'s head stand, in HUD pixels.
func tell_point(player: PlayerBody) -> Vector2:
	return _hud_point(player, player.global_position + PlayerLook.off_of(player) + Vector2(0.0, NameTag.label_top_over(player) - HEAD_GAP_PX))


## no-ha-pasado: whether somebody's words are where the dots at `head` would be drawn.
func is_said_over(head: Vector2) -> bool:
	var dots := Rect2(head + Vector2(-5.0, -1.0), Vector2(10.0, 4.0))
	var words: Array[Rect2] = []
	words.assign(said.call())
	return words.any(func(rect: Rect2) -> bool: return rect.intersects(dots))


# Three small dots drifting over `player`'s head: they are seeing things.
func _draw_tell(player: PlayerBody) -> void:
	if player == null:
		return
	var head: Vector2 = tell_point(player)
	if is_said_over(head):
		return
	var now: float = 0.0 if HurtCues.reduce_flashes else _now()
	for i: int in 3:
		var lift: float = roundf(sin(now * 2.0 + float(i) * 2.1))
		draw_rect(Rect2(head + Vector2(-5.0 + 4.0 * float(i), lift), Vector2(2.0, 2.0)), tuning.tell_color)


# The clock's seconds; 0 once the session that lent the clock is gone (a host lost, a run restarted).
func _now() -> float:
	return float(clock.call()) if clock.is_valid() else 0.0
