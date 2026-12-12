class_name CrossingPodLook
extends Node2D
## pod-a-nado: on a dolphin route the pod swims beside its riders, the sighting's pod frames
## (SightingArt.dolphin_pod, POD_SWIM) at SightingArt.crossing_pod_offsets round the deck's centre,
## each out of step by its phase, on the peer's own clock. Nothing on any other route. It only reads
## its parent, every frame; it is `Pod` in crossing.tscn, under the deck. Drawing only.

var art: SightingArt = SightingArt.standard()


func _init() -> void:
	add_to_group(&"art_view")


func _process(_delta: float) -> void:
	queue_redraw()


## Whether the pod shows: on a dolphin route's crossing.
func showing() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and crossing.route != null and crossing.route.vessel == DataEnums.Vessel.DOLPHIN_POD


## The pod frame drawn at `index` of the offsets when `seconds` have passed.
func frame_at(index: int, seconds: float) -> Texture2D:
	var frames: SpriteFrames = art.dolphin_pod if art != null else null
	if frames == null or not frames.has_animation(SightingArt.POD_SWIM):
		return null
	var count: int = frames.get_frame_count(SightingArt.POD_SWIM)
	var phase: int = art.crossing_pod_phases[index] if index < art.crossing_pod_phases.size() else index
	var step: int = posmod(int(floorf(seconds * frames.get_animation_speed(SightingArt.POD_SWIM))) + phase, count)
	return frames.get_frame_texture(SightingArt.POD_SWIM, step)


func _draw() -> void:
	if not showing() or art == null:
		return
	var centre: Vector2 = (get_parent() as Crossing).deck_center()
	var now: float = Time.get_ticks_msec() / 1000.0
	for index: int in art.crossing_pod_offsets.size():
		var texture: Texture2D = frame_at(index, now)
		if texture != null:
			draw_texture(texture, centre + art.crossing_pod_offsets[index] - texture.get_size() / 2.0)
