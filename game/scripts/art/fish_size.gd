class_name FishSize
extends RefCounted
## del-agua-a-la-balsa: how big a swimming hunter is drawn, measured on its own frames once: from the middle of a
## frame to its nose and to its tail in the side view, half its width seen from the front or behind, and how much
## of it stands over the water line. Everything a hunter does by its length (how wide it circles, where its jaws
## meet a hull) goes by these, so another sheet of another size needs no number changed.

const STRIKE: StringName = &"strike"

var nose_px: float = 14.0
var tail_px: float = 14.0
var half_wide_px: float = 6.0
var over_px: float = 8.0
## The frame of the strike in which the jaws close, and how many frames the strike has.
var bite_frame: int = 1
var bite_frames: int = 3

static var _known: Dictionary[StringName, FishSize] = {}


## The size of the creature `data`, drawn by `entry`.
static func of(data: CreatureData, entry: CreatureArtEntry) -> FishSize:
	if data == null or data.sprite_frames == null:
		return FishSize.new()
	if not _known.has(data.id):
		_known[data.id] = measure(data.sprite_frames, entry)
	return _known[data.id]


static func measure(frames: SpriteFrames, entry: CreatureArtEntry) -> FishSize:
	var size := FishSize.new()
	var names: PackedStringArray = frames.get_animation_names()
	var side: StringName = CreatureAnim.pick(names, &"circle", Vector2.RIGHT, true)
	var front: StringName = CreatureAnim.pick(names, &"circle", Vector2.DOWN, true)
	if side != &"":
		var middle: float = frames.get_frame_texture(side, 0).get_size().x / 2.0
		var body: Rect2i = _used(frames, side, 0)
		size.nose_px = body.end.x - middle
		size.tail_px = middle - body.position.x
		size.over_px = maxf(entry.water_line_px - body.position.y, 2.0)
		size.half_wide_px = maxf(size.nose_px, size.tail_px)
	if front != &"" and front != side:
		size.half_wide_px = 0.0
		var middle: float = frames.get_frame_texture(front, 0).get_size().x / 2.0
		for index: int in frames.get_frame_count(front):
			var body: Rect2i = _used(frames, front, index)
			size.half_wide_px = maxf(size.half_wide_px, maxf(body.end.x - middle, middle - body.position.x))
	if names.has(String(STRIKE)):
		size.bite_frames = frames.get_frame_count(STRIKE)
		size.bite_frame = size.bite_frames / 2
		var middle: float = frames.get_frame_texture(STRIKE, 0).get_size().x / 2.0
		size.nose_px = _used(frames, STRIKE, size.bite_frame).end.x - middle
	return size


## Half its length, the longer half.
func half_long() -> float:
	return maxf(nose_px, tail_px)


static func _used(frames: SpriteFrames, animation: StringName, index: int) -> Rect2i:
	var picture: Texture2D = frames.get_frame_texture(animation, index)
	var image: Image = picture.get_image() if picture != null else null
	return image.get_used_rect() if image != null and not image.is_empty() else Rect2i(Vector2i.ZERO, Vector2i(picture.get_size()) if picture != null else Vector2i.ZERO)
