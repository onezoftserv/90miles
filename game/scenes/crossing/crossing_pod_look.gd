class_name CrossingPodLook
extends Node2D
## art-carriers: on a dolphin route the pod swims beside its riders, surfacing out of step round the
## deck's centre (RouteArtData.crossing_pod_offsets), drawn as the sighting draws it. Nothing on any
## other route. It only reads its parent, every frame; it is `Pod` in crossing.tscn, under the deck.

var data: RouteArtData = RouteArtData.standard()


func _init() -> void:
	add_to_group(&"art_view")


func _process(_delta: float) -> void:
	queue_redraw()


## Whether the pod shows: on a dolphin route.
func showing() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and crossing.route != null and crossing.route.vessel == DataEnums.Vessel.DOLPHIN_POD


func _draw() -> void:
	if not showing() or data == null:
		return
	var crossing := get_parent() as Crossing
	var centre: Vector2 = crossing.deck_center()
	var offsets: Array[Vector2] = []
	for offset: Vector2 in data.crossing_pod_offsets:
		offsets.append(centre + offset)
	SightingLook.draw_pod(self, data, offsets, data.pod_phases, Time.get_ticks_msec() / 1000.0)
