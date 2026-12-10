class_name SailPoint
extends Interactable
## Where a rider works the tarp sail (vela-de-lona, crossing "Tarp sail"). The mast point stands on
## the deck: any rider aboard holds it to furl a set sail or set a furled one. The seat point is the
## lone rider's (the solo alternative to a mate at the mast): it follows a crossing's only rider and
## is offered only while the sail must be furled and the mast is out of their reach, above every
## other job aboard, for a longer hold. Both only report the hold; the host's CrossingSail decides.
## The mast point also draws the mast and the sail as this peer has it (drawing only).

const POLE: Color = Color("663931")
const CLOTH: Color = Color("cbdbfc")
const CLOTH_SHADE: Color = Color("9badb7")
const OUTLINE: Color = Color("222034")
const POLE_PX: float = 26.0
## Below the riders, above the deck and its fittings.
const MAST_Z: int = -18

var crossing: Crossing = null
var sail: CrossingSail = null
var is_seat: bool = false

var _drawn: int = -1


func _ready() -> void:
	if not is_seat:
		z_index = MAST_Z


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(crossing) or sail == null:
		enabled = false
		return
	enabled = sail.workable(crossing) and not crossing.finished
	if is_seat:
		var rider := _lone_rider()
		if rider != null and not rider.intent.interact_held:
			global_position = rider.global_position
	elif _drawn != sail.code():
		_drawn = sail.code()
		queue_redraw()


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or sail == null or not by is PlayerBody or not sail.workable(crossing):
		return false
	var rider_state: Crossing.Rider = crossing.rider_state(crossing.peer_of(by as PlayerBody))
	if rider_state != Crossing.Rider.ABOARD and rider_state != Crossing.Rider.TIED:
		return false
	if not is_seat:
		return true
	# The seat: the crossing's only rider, a sail that must come down, and no mast in reach.
	if by != _lone_rider() or not sail.must_furl(crossing) or not is_instance_valid(sail.mast):
		return false
	return (by as PlayerBody).global_position.distance_to(sail.mast.global_position) > InteractionPicker.REACH_PX


func prompt_id_for(_by: Node) -> StringName:
	return &"furl_sail" if sail != null and sail.state == CrossingSail.State.SET else &"unfurl_sail"


func prompt_target(_by: Node, _locale: String) -> String:
	return ""


# The crossing's only rider, or null on a crossing of several.
func _lone_rider() -> PlayerBody:
	var riders: Array[int] = crossing.peers()
	return crossing.body_of(riders[0]) if riders.size() == 1 else null


func _draw() -> void:
	if is_seat or sail == null or sail.state == CrossingSail.State.NONE:
		return
	if is_instance_valid(crossing) and not crossing.integrity.intact():
		return
	var top := Vector2(0.0, -POLE_PX)
	draw_line(Vector2(0.0, 0.0), top, OUTLINE, 3.0)
	draw_line(Vector2(0.0, 0.0), top, POLE, 1.0)
	match sail.state:
		CrossingSail.State.SET:
			var cloth := PackedVector2Array([top + Vector2(1.0, 2.0), Vector2(15.0, -8.0), Vector2(1.0, -6.0)])
			draw_colored_polygon(cloth, CLOTH)
			draw_polyline(PackedVector2Array([cloth[0], cloth[1], cloth[2], cloth[0]]), OUTLINE, 1.0)
			draw_line(top + Vector2(3.0, 6.0), Vector2(10.0, -9.0), CLOTH_SHADE, 1.0)
		CrossingSail.State.FURLED:
			draw_rect(Rect2(Vector2(-2.0, -POLE_PX + 2.0), Vector2(4.0, 16.0)), OUTLINE)
			draw_rect(Rect2(Vector2(-1.0, -POLE_PX + 3.0), Vector2(2.0, 14.0)), CLOTH)
		CrossingSail.State.RIPPED:
			draw_line(top + Vector2(1.0, 2.0), top + Vector2(5.0, 5.0), CLOTH_SHADE, 1.0)
			draw_line(top + Vector2(1.0, 6.0), top + Vector2(4.0, 10.0), CLOTH_SHADE, 1.0)
