class_name SightingLook
extends Node2D
## A route sighting's look (art-carriers): the `Look` child of a RouteSighting. Every frame it reads
## its sighting (shown, the route's vessel, the turtle's care stage) and draws the carrier from
## RouteArtData: the dolphin pod surfacing out of step, the fishing boat bobbing under its lamp, Vieja
## caught in the ghost net until she is freed, then swimming. It never writes the sighting; every peer
## draws the state it holds, on its own clock.

const NODE_NAME: StringName = &"Look"

var data: RouteArtData = RouteArtData.standard()


func _init() -> void:
	name = NODE_NAME
	add_to_group(&"art_view")


func _process(_delta: float) -> void:
	queue_redraw()


func _sighting() -> RouteSighting:
	return get_parent() as RouteSighting


## What the look draws now: "" (nothing), "pod", "boat", "turtle_caught" or "turtle_swim".
func showing() -> StringName:
	var sighting := _sighting()
	if sighting == null or data == null or not sighting.shown() or sighting.route == null:
		return &""
	match sighting.route.vessel:
		DataEnums.Vessel.DOLPHIN_POD:
			return &"pod"
		DataEnums.Vessel.TURTLE:
			return &"turtle_caught" if sighting.stage() == RouteSighting.Stage.FREE else &"turtle_swim"
	return &"boat"


func _draw() -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	match showing():
		&"pod":
			draw_pod(self, data, data.pod_offsets, data.pod_phases, now)
		&"boat":
			_draw_frames(data.fishing_boat, RouteArtData.BOAT_LAMP, now, Vector2(-32.0, -float(data.boat_water_row)))
		&"turtle_caught":
			_draw_frames(data.turtle, RouteArtData.TURTLE_CAUGHT, now, Vector2(-32.0, -16.0))
		&"turtle_swim":
			_draw_frames(data.turtle, RouteArtData.TURTLE_SWIM, now, Vector2(-32.0, -16.0))


func _draw_frames(frames: SpriteFrames, animation: StringName, now: float, at: Vector2) -> void:
	if frames == null or not frames.has_animation(animation):
		return
	var count: int = frames.get_frame_count(animation)
	var index: int = StructureArt.loop_frame(now, frames.get_animation_speed(animation), count)
	draw_texture(frames.get_frame_texture(animation, index), at)


## Draws the pod on `canvas`: one dolphin at each offset, each `phases` frames along its loop, every
## frame standing on its water row (the crossing's pod look draws the same way).
static func draw_pod(canvas: CanvasItem, art: RouteArtData, offsets: Array[Vector2], phases: Array[int], now: float) -> void:
	if art == null or art.dolphin == null:
		return
	var fps: float = art.dolphin.get_animation_speed(RouteArtData.DOLPHIN_SURFACE)
	for index: int in offsets.size():
		var phase: int = phases[index] if index < phases.size() else index * 3
		var step: int = StructureArt.loop_frame(now, fps, art.dolphin_loop(), phase)
		var texture: Texture2D = art.dolphin_texture(step)
		if texture != null:
			canvas.draw_texture(texture, offsets[index] + Vector2(-12.0, -float(art.dolphin_water_row)))
