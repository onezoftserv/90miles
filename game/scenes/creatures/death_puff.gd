class_name DeathPuff
extends Node2D
## la-pelea: where a creature died (or a thing was taken apart), a short burst of dust on every peer, four
## hard-edged pictures of the animals' effect sheet (los-bichos-vivos). A killed animal that leaves a FallenLook
## raises its own dust as it lands: its puff is `quiet` and draws nothing, but it is still the sign that a
## creature died, at once (creature_sounds.gd listens for it). las-manos-en-la-obra D1: one killed by a swing dies
## on the tick of the hit, before the stroke is seen, so the dust waits for the blow, and its spark comes with it.
## Drawing only; it frees itself.

const LIFE_S: float = 0.45
const PICTURE_S: float = 0.09
const PUFF: StringName = &"puff"

var quiet: bool = false

## los-rincones: it was a thing that came apart (a camp piece taken down, or taken by the storm), not an animal.
var of_thing: bool = false

var _age_s: float = 0.0
var _shown: int = -1
var _waits: bool = true
var _waited: bool = false


func _init() -> void:
	z_index = 2


func _process(delta: float) -> void:
	if _waits:
		_waits = SwingArc.until_blow(self, global_position) > 0.0
		if _waits:
			_waited = true
			return
		if _waited and get_parent() is Node2D:
			# Its own spark (HitFlash) went with it.
			var spark := HitSpark.new()
			get_parent().add_child(spark)
			spark.global_position = global_position + spark.position
	_age_s += delta
	if _age_s >= LIFE_S:
		queue_free()
		return
	if picture() != _shown:
		_shown = picture()
		queue_redraw()


## Which of the puff's pictures shows now; past the last one nothing does.
func picture() -> int:
	return floori(_age_s / PICTURE_S)


func _draw() -> void:
	if quiet or _waits or picture() >= BeastFx.FRAMES.get_frame_count(PUFF):
		return
	var dust: Texture2D = BeastFx.FRAMES.get_frame_texture(PUFF, picture())
	draw_texture(dust, Vector2(0.0, -BeastFx.GROUND_PX) - dust.get_size() / 2.0)
