class_name CrossRise
extends Node2D
## de-una-pantalla-a-otra: the cross of somebody who has just fallen is not there in the frame they die, on top of
## them: it is planted a moment later at their back, dropping the last pixels into the sand with a little dust. A
## child of the cross that hides and moves the sign's look only; the cross stands, reads and weighs from the first
## frame.

## Seconds before it is planted: a run that ends on this death has gone dark by then (FadeTuning).
const AFTER_S: float = 2.4
const HZ: float = 12.0
## How high the look is at each picture of the drop.
const DROP: PackedInt32Array = [-6, -3, 0]
const DUST_PICTURES: int = 5
## A body this near is the one it is for.
const NEAR_PX: float = 24.0
## From a lying body's feet to where its cross goes into the sand: clear of them.
const BEHIND: Vector2 = Vector2(0.0, -13.0)

var look: Node2D = null
## Where the look stands in the end, from the cross.
var foot: Vector2 = Vector2.ZERO
var _age_s: float = 0.0


## Has `cross` planted late when one of `players` lies where it stands. One that is not `fresh` was planted before
## this peer came: it is at their back already, and there is nothing to see.
static func over(cross: Node2D, players: Array[PlayerBody], fresh: bool = true) -> CrossRise:
	for player: PlayerBody in players:
		if player == null or not (player.downed or (player.meters != null and player.meters.dead)):
			continue
		if player.position.distance_to(cross.position) <= NEAR_PX:
			var made := CrossRise.new()
			made.foot = (player.position + BEHIND - cross.position).round()
			made.look = cross.get_node_or_null(NodePath(StructureLook.NODE_NAME)) as Node2D
			# Among the bodies the look counts from where it is drawn, not from where the cross weighs.
			cross.y_sort_enabled = true
			if not fresh:
				made._age_s = AFTER_S + float(DROP.size()) / HZ
				made._place()
				made.free()
				return null
			cross.add_child(made)
			made._place()
			return made
	return null


func _init() -> void:
	z_index = 1
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	_age_s += delta
	_place()
	if _picture() >= DROP.size() + DUST_PICTURES:
		queue_free()


# The picture of the drop on show, under 0 before it.
func _picture() -> int:
	return floori((_age_s - AFTER_S) * HZ)


func _place() -> void:
	var at: int = _picture()
	if is_instance_valid(look):
		look.visible = at >= 0
		look.position = foot + Vector2(0.0, float(DROP[clampi(at, 0, DROP.size() - 1)]))
	queue_redraw()


func _draw() -> void:
	var out: int = _picture() - DROP.size() + 1
	if out < 0 or out > DUST_PICTURES:
		return
	for side: float in [-1.0, 1.0]:
		for speck: int in 3:
			if out + speck <= DUST_PICTURES:
				var at := Vector2(side * float(3 + out + speck * 2), 1.0 - float(speck) - float(mini(out, 2)))
				draw_rect(Rect2((foot + at).round(), Vector2.ONE * (2.0 if out < 3 and speck == 0 else 1.0)), GroundDust.SAND[speck % 2])
