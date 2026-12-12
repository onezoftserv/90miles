class_name CrossingCutterLook
extends Node2D
## el-guardacostas: how the cutter is drawn (drawing only; it reads its parent crossing every frame,
## so a client and a late joiner draw what they hold). From its call the cutter's grey hull slides in
## at the sea's edge on its side, its light blinking; in the sweep a pale beam runs down the sea at
## the beam's lane, brighter at its core; in the chase the beam holds the vessel and the hull closes
## in; after a lost chase it pulls away. Simple drawn shapes in the master palette until it has art.

## Over the sea and the hazards, under the deck.
const LOOK_Z: int = -24
const HULL: Color = Color("595652")
const HULL_DARK: Color = Color("222034")
const CABIN: Color = Color("9badb7")
const LIGHT: Color = Color("fbf236")
const SIREN: Color = Color("ac3232")
const BEAM: Color = Color(0.796, 0.859, 0.988, 0.26)
const BEAM_CORE: Color = Color(0.984, 0.949, 0.212, 0.35)
## The hull in tiles, and how far above the deck's row it sits.
const HULL_TILES: Vector2 = Vector2(2.0, 4.0)
const ROW_ABOVE_TILES: float = 6.0
## Seconds the hull takes to leave after the pass.
const LEAVE_S: float = 3.0


func _init() -> void:
	z_index = LOOK_Z


func _process(_delta: float) -> void:
	queue_redraw()


## How far in the hull is now, 0 (beyond the edge) to 1 (in its sweep spot), more in the chase; NAN
## when it is not on the sea.
func hull_share() -> float:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished or crossing.cutter == null:
		return NAN
	var cutter: CrossingCutter = crossing.cutter
	var at: CrossingBeat = cutter.beat(crossing)
	if at == null:
		return NAN
	var now: float = crossing.elapsed_s
	match cutter.phase(crossing):
		CrossingCutter.Phase.CALLED:
			return clampf(1.0 - (at.time_s - now) / maxf(cutter.tuning.lead_s, 0.1), 0.0, 1.0)
		CrossingCutter.Phase.SWEEP:
			return 1.0
		CrossingCutter.Phase.CHASE:
			return 1.0 + clampf((now - cutter.spotted_at_s) / maxf(cutter.tuning.chase_s, 0.1), 0.0, 1.0)
		CrossingCutter.Phase.PASSED, CrossingCutter.Phase.LOST:
			var since: float = cutter.outcome_at_s if cutter.outcome_at_s >= 0.0 else at.time_s + cutter.tuning.sweep_s
			var left: float = 1.0 - (now - since) / LEAVE_S
			return left if left > 0.0 else NAN
	return NAN


func _draw() -> void:
	var share: float = hull_share()
	if is_nan(share):
		return
	var crossing := get_parent() as Crossing
	var cutter: CrossingCutter = crossing.cutter
	var east: bool = cutter.side_sign(crossing) > 0.0
	var sea: Rect2 = crossing.sea_rect()
	var tile: float = Crossing.TILE_PX
	var size := HULL_TILES * tile
	var deck: Rect2 = crossing.deck_rect()
	var row: float = deck.get_center().y - ROW_ABOVE_TILES * tile
	# In its sweep spot the hull sits just inside the edge; in the chase it closes to beside the deck.
	var edge_x: float = sea.end.x - size.x if east else sea.position.x
	var out_x: float = sea.end.x if east else sea.position.x - size.x
	var near_x: float = deck.end.x + tile if east else deck.position.x - tile - size.x
	var x: float = lerpf(out_x, edge_x, minf(share, 1.0))
	if share > 1.0:
		x = lerpf(edge_x, near_x, share - 1.0)
		row = lerpf(row, deck.position.y - size.y, share - 1.0)
	var origin := global_position
	var hull := Rect2(Vector2(roundf(x), roundf(row)) - origin, size)
	# The beam first, so the hull sits over it.
	var lane: float = cutter.beam_lane(crossing)
	if not is_nan(lane):
		var beam_x: float = crossing.deck_center().x + (lane - crossing.steer.position) * tile
		var half: float = cutter.tuning.beam_half_tiles * tile
		var top: float = sea.position.y - origin.y
		var bottom: float = sea.end.y - origin.y
		draw_rect(Rect2(roundf(beam_x - half) - origin.x, top, roundf(half * 2.0), bottom - top), BEAM)
		draw_rect(Rect2(roundf(beam_x) - origin.x - 1.0, top, 2.0, bottom - top), BEAM_CORE)
		var lamp := hull.get_center() + Vector2(0.0, -size.y * 0.25)
		draw_line(lamp, Vector2(beam_x - origin.x, hull.get_center().y), BEAM_CORE, 2.0)
	draw_rect(hull.grow(1.0), HULL_DARK)
	draw_rect(hull, HULL)
	draw_rect(Rect2(hull.position + Vector2(3.0, size.y * 0.35), Vector2(size.x - 6.0, size.y * 0.3)), CABIN)
	var blink: bool = fmod(crossing.elapsed_s, 0.6) < 0.3
	var lamp_rect := Rect2(hull.get_center() + Vector2(-2.0, -size.y * 0.25 - 2.0), Vector2(4.0, 4.0))
	draw_rect(lamp_rect, LIGHT if blink or cutter.phase(crossing) != CrossingCutter.Phase.CALLED else HULL_DARK)
	if cutter.phase(crossing) == CrossingCutter.Phase.CHASE and blink:
		draw_rect(Rect2(hull.position + Vector2(size.x * 0.5 - 2.0, 2.0), Vector2(4.0, 3.0)), SIREN)
