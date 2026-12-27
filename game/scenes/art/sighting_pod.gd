class_name SightingPod
extends Node2D
## la-tierra-viva: the dolphin pod of a sighting, one dolphin at a time (the child of its RouteSightingLook):
## each comes up nose first, shows its back and its tail going forward, and is under for a while, with the
## ring it leaves; then it comes up farther on, and the pod turns back under the water. The pictures are the
## pod sheet's left dolphin, its first three poses. The pod comes by coming up and leaves by staying under.

## The poses in the order a dolphin shows them: the sheet's frame, and seconds.
const POSES: Array[int] = [0, 1, 2]
const POSE_S: Array[float] = [0.25, 0.35, 0.25]
const UP_S: float = 0.85
const CYCLE_S: float = 2.5
## The left dolphin of a frame, whole: the next column is the other one's.
const CELL: Vector2 = Vector2(31.0, 28.0)
## How far one goes while it is up, and where its comings-up start on the way out and back, in its lane.
const RUN_PX: float = 10.0
const STARTS: Array[float] = [-12.0, -2.0, 12.0, 2.0]
const WAYS: Array[float] = [1.0, 1.0, -1.0, -1.0]
## Each dolphin: its lane from the pod's middle, and seconds after the first. None ever leaves the 64x28 px
## the sheet's pod has, which lie wholly on water (SightingArt.shift_for).
const LANES: Array[Vector2] = [Vector2(-4.0, 0.0), Vector2(0.0, -7.0), Vector2(4.0, -3.0)]
const AFTER_S: Array[float] = [0.0, 0.85, 1.7]
const RING: Vector2i = Vector2i(14, 5)
## Where a ring opens from a dolphin's middle: on the sheet's water line, its row 24.
const RING_AT: Vector2 = Vector2(-7.0, 8.0)
const RING_S: float = 0.6
const RINGS: int = 3
## In place already for whoever lands in the middle of its hour.
const SETTLED_S: float = 10.0

var frames: SpriteFrames = null
var clock_s: float = 0.0
## Told to go: seconds since, or -1.
var leaving_s: float = -1.0

var _drawn: PackedVector3Array = PackedVector3Array()


func _init() -> void:
	add_to_group(&"art_view")


func come(settled: bool) -> void:
	clock_s = SETTLED_S if settled else 0.0
	leaving_s = -1.0


func leave() -> void:
	if leaving_s < 0.0:
		leaving_s = 0.0


## Whether the last of them has gone under.
func over() -> bool:
	return leaving_s > UP_S + RING_S


func advance(delta: float) -> void:
	clock_s += delta
	if leaving_s >= 0.0:
		leaving_s += delta
	var now := PackedVector3Array()
	for index: int in LANES.size():
		now.append(dolphin(index))
	if now != _drawn:
		_drawn = now
		queue_redraw()


## Dolphin `index` now: (x, y, what is drawn: 1 to 3 a pose, 4 to 6 a ring, 0 nothing; below zero looking west).
func dolphin(index: int) -> Vector3:
	var own_s: float = clock_s - AFTER_S[index]
	if own_s < 0.0:
		return Vector3.ZERO
	var turn: int = floori(own_s / CYCLE_S)
	var into_s: float = fposmod(own_s, CYCLE_S)
	# One that would come up after the pod was told to go stays under.
	if leaving_s >= 0.0 and into_s < leaving_s:
		return Vector3.ZERO
	var go: float = WAYS[turn % WAYS.size()]
	var from: Vector2 = LANES[index] + Vector2(STARTS[turn % STARTS.size()], 0.0)
	if into_s < UP_S:
		var pose: int = 0
		var left_s: float = into_s
		while pose < POSE_S.size() - 1 and left_s >= POSE_S[pose]:
			left_s -= POSE_S[pose]
			pose += 1
		var at: Vector2 = (from + Vector2(go * RUN_PX * into_s / UP_S, 0.0)).round()
		return Vector3(at.x, at.y, go * float(pose + 1))
	if into_s < UP_S + RING_S:
		var ring: Vector2 = (from + Vector2(go * RUN_PX, 0.0)).round()
		return Vector3(ring.x, ring.y, go * (4.0 + floorf((into_s - UP_S) / RING_S * float(RINGS))))
	return Vector3.ZERO


func _draw() -> void:
	if frames == null:
		return
	for one: Vector3 in _drawn:
		var what: int = absi(roundi(one.z))
		var at := Vector2(one.x, one.y)
		if what >= 1 and what <= 3:
			var texture: Texture2D = frames.get_frame_texture(SightingArt.POD_SWIM, POSES[what - 1])
			draw_texture_rect_region(texture, Rect2(at - (CELL / 2.0).floor(), Vector2(CELL.x * signf(one.z), CELL.y)), Rect2(Vector2.ZERO, CELL))
		elif what >= 4:
			var ring_art: Texture2D = SmallLifeTuning.standard().ring_art
			draw_texture_rect_region(ring_art, Rect2(at + RING_AT, Vector2(RING)), Rect2(Vector2(float((what - 4) * RING.x), float(RING.y)), Vector2(RING)), Color(1.0, 1.0, 1.0, 0.75))
