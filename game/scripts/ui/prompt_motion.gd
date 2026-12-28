class_name PromptMotion
extends RefCounted
## la-pantalla-responde (inventory-hud "The prompt walks to its place", design D7): how the interact
## prompt's drawing follows its rect. A prompt that appears, or names another thing, rises 2 px into its
## place. One that goes from over the head to under the work, or back, walks there in 0.1 s. What it
## measures is the place against the thing named, so a camera or a target that moves is no jump, and a
## prompt that grows a line is none either. The rect is always the final place, from the first frame.
## primero-lo-que-pasa: it walks through nobody: where its straight way lies over a player it is there at once, as a
## bubble on its speaker's other side is.

## Nearer than this the drawing simply follows.
const JUMP_PX: float = 4.0
## primero-lo-que-pasa: how far apart the places on its way are looked at: less than a head is wide.
const LOOK_PX: float = 4.0

var _on: int = 0
var _rect: Rect2 = Rect2()
var _anchor: Vector2 = Vector2.ZERO


## One tick: `prompt` shows over `on`, whose place in the HUD is `anchor` (null: it is hidden). `on_a_body` says of a
## rect whether it lies over a player.
func follow(prompt: Control, on: Node2D, anchor: Vector2, on_a_body: Callable = Callable()) -> void:
	if on == null or not prompt.visible:
		if _on != 0:
			_on = 0
			HudPop.rest(prompt)
		return
	var rect: Rect2 = prompt.get_rect()
	var jump: Vector2 = _jump(Rect2(_rect.position - _anchor, _rect.size), Rect2(rect.position - anchor, rect.size))
	if on.get_instance_id() != _on:
		HudPop.play(prompt, HudPop.POP, Vector2.DOWN)
	elif absf(jump.x) > JUMP_PX or absf(jump.y) > JUMP_PX:
		var from: Vector2 = HudPop.offset_of(prompt) - jump
		if on_a_body.is_valid() and _crosses(rect, from, on_a_body):
			HudPop.rest(prompt)
		else:
			HudPop.walk(prompt, from)
	_on = on.get_instance_id()
	_rect = rect
	_anchor = anchor


# primero-lo-que-pasa: whether a drawing that closes the way `from` to `rect` lies over a player anywhere before its end.
static func _crosses(rect: Rect2, from: Vector2, on_a_body: Callable) -> bool:
	var looks: int = ceili(from.length() / LOOK_PX)
	for look: int in range(1, looks + 1):
		if on_a_body.call(Rect2(rect.position + from * look / looks, rect.size)) == true:
			return true
	return false


# How far a box went from `before` to `now`: its middle across, and up or down the edge that moved the
# least, so a box that only grew has not gone anywhere.
static func _jump(before: Rect2, now: Rect2) -> Vector2:
	var top: float = now.position.y - before.position.y
	var bottom: float = now.end.y - before.end.y
	return Vector2(now.get_center().x - before.get_center().x, top if absf(top) < absf(bottom) else bottom)
