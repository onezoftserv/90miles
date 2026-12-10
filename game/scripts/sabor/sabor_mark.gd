class_name SaborMark
extends Node2D
## sabor: the Músico's own mark, a child of his body on his own peer only: one pip per song under
## his feet, dim until the meter opens that song, and all lit in the playing colour while a song
## plays. The pip being filled shows how far it is as a rising fill. Drawing only: it reads the
## Sabor this peer holds and changes nothing.

var sabor: Sabor = null


func _ready() -> void:
	z_index = 1


func _process(_delta: float) -> void:
	queue_redraw()


## How full pip `index` (from 0) is, 0 to 1: the meter's way from the song before it to its own.
func pip_fill(index: int) -> float:
	if sabor == null or sabor.tuning == null or index < 0 or index >= sabor.tuning.songs.size():
		return 0.0
	var from: float = sabor.tuning.songs[index - 1].threshold if index > 0 else 0.0
	var to: float = sabor.tuning.songs[index].threshold
	return clampf((sabor.value - from) / (to - from), 0.0, 1.0) if to > from else 0.0


func _draw() -> void:
	if sabor == null or not is_instance_valid(sabor) or sabor.tuning == null or not sabor.is_musician():
		return
	var tuning: SaborTuning = sabor.tuning
	var count: int = tuning.songs.size()
	var size: float = tuning.pip_px
	var width: float = count * size + (count - 1) * tuning.pip_gap_px
	var playing: bool = sabor.song() != null
	for index: int in count:
		var at := Vector2(-width / 2.0 + index * (size + tuning.pip_gap_px), tuning.mark_drop_px)
		draw_rect(Rect2(at - Vector2.ONE, Vector2(size + 2.0, size + 2.0)), tuning.pip_outline)
		draw_rect(Rect2(at, Vector2(size, size)), tuning.pip_empty)
		var fill: float = 1.0 if playing else pip_fill(index)
		if fill > 0.0:
			var height: float = size * fill
			draw_rect(Rect2(at + Vector2(0.0, size - height), Vector2(size, height)), tuning.pip_playing if playing else tuning.pip_open)
