class_name IslandArrival
extends RefCounted
## The rules of arriving on the next island (crossing "Arrival", escape-routes "Split parties"),
## pure enough to test without a shell. A rider whose crossing ended is held: out of play, hidden,
## unhurtable, with frozen meters, watching. When the next island loads, every player is landed on
## one of its landing cells.

const HELD_COLLISION_META: StringName = &"held_collision"


## Takes `body` out of play where it stands (a rider whose crossing ended, waiting for the others).
static func hold(body: PlayerBody) -> void:
	if not body.left_island:
		body.set_meta(HELD_COLLISION_META, [body.collision_layer, body.collision_mask])
	body.left_island = true
	body.led_away = false
	body.visible = false
	body.collision_layer = 0
	body.collision_mask = 0


## te-llevan-preso (guardacostas-stealth "The arrest is seen to its end"): `body`, just held, was caught here: it
## is out of play like any other, and stays in the picture until it lands somewhere or `out_of_sight`.
static func keep_in_sight(body: PlayerBody) -> void:
	if not body.left_island:
		return
	body.led_away = true
	body.visible = true


## te-llevan-preso: the picture is done with `body`: it waits unseen, as whoever is held does.
static func out_of_sight(body: PlayerBody) -> void:
	if not body.led_away:
		return
	body.led_away = false
	body.visible = not body.left_island


## Puts `body` back in play on `ground` at `at`: visible and solid again, on the island's terrain,
## with nothing left of the sea (no pin, no crossing swim drain, no stride, no word said there) and no
## stale network history, so a remote body does not slide there from the sea.
static func land(body: PlayerBody, at: Vector2, ground: TerrainQuery) -> void:
	if body.has_meta(HELD_COLLISION_META):
		var saved: Array = body.get_meta(HELD_COLLISION_META)
		body.collision_layer = saved[0]
		body.collision_mask = saved[1]
		body.remove_meta(HELD_COLLISION_META)
	elif body.collision_layer == 0 and body.collision_mask == 0:
		body.collision_layer = 1
		body.collision_mask = 1
	body.left_island = false
	body.led_away = false
	body.visible = true
	body.set_gripped(false)
	# guardacostas-capture: a taken captive lands with the party, no longer taken.
	body.taken = false
	# No landing leaves a captive: whoever is set down on a beach is free.
	if body.captive:
		CaptureRules.release(body)
	body.swim_energy_factor = 1.0
	CoopSession.fall_silent(body)
	body.terrain = ground
	body.global_position = at
	body.velocity = Vector2.ZERO
	body.model.reset()
	body.net.landed(at)


## Where each of `peer_ids` stands: the landing cells in the order of the sorted ids, wrapping if
## there are more players than cells.
static func landing_positions(built: IslandLayout, peer_ids: Array[int]) -> Dictionary[int, Vector2]:
	var sorted: Array[int] = peer_ids.duplicate()
	sorted.sort()
	var cells: Array[Vector2i] = built.landing_cells()
	var positions: Dictionary[int, Vector2] = {}
	if cells.is_empty():
		cells = [built.solo_spawn]
	for index: int in sorted.size():
		positions[sorted[index]] = IslandLayout.cell_center(cells[index % cells.size()])
	return positions


## Keeps `body` and its camera inside the island.
static func fit_camera(body: PlayerBody, bounds: Rect2i) -> void:
	body.hold_inside(bounds)
