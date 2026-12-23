class_name PropLook
extends RefCounted
## art-objetos: how a prop that draws itself (a trap, a rack, a chest, a set piece, a find) draws
## its look: the first frame of the animation of its SpriteFrames named for what it shows now, the
## frame's bottom centre `foot_px` below the prop's position, moved by `offset`. Drawing only; a
## prop's frames live in res://assets/art/structures/<prop>_frames.tres, one animation per look.


## Draws `look` of `frames` on `canvas`; false, with nothing drawn, when the frames lack it.
static func draw(canvas: CanvasItem, frames: SpriteFrames, look: StringName, foot_px: float, offset: Vector2 = Vector2.ZERO) -> bool:
	var texture: Texture2D = frame_of(frames, look)
	if texture == null:
		return false
	canvas.draw_texture(texture, top_left(texture.get_size(), foot_px, offset))
	return true


## The texture `look` shows, or null when `frames` lacks it.
static func frame_of(frames: SpriteFrames, look: StringName) -> Texture2D:
	if frames == null or not frames.has_animation(look) or frames.get_frame_count(look) == 0:
		return null
	return frames.get_frame_texture(look, 0)


## The rect `look` covers round the prop's position; empty when `frames` lacks it.
static func rect_of(frames: SpriteFrames, look: StringName, foot_px: float, offset: Vector2 = Vector2.ZERO) -> Rect2:
	var texture: Texture2D = frame_of(frames, look)
	return Rect2(top_left(texture.get_size(), foot_px, offset), texture.get_size()) if texture != null else Rect2()


## Where a frame of `size` is drawn: centred on x, its bottom edge `foot_px` below the position,
## on whole pixels.
static func top_left(size: Vector2, foot_px: float, offset: Vector2 = Vector2.ZERO) -> Vector2:
	return (offset + Vector2(-size.x / 2.0, foot_px - size.y)).floor()
