class_name BattingStance
extends Node2D
## la-gente-tambien (art-pass "A pitch is played with the body"): the batter while a pitch is on its way (AlBate):
## turned to whoever throws it, the stick back over the shoulder and never still. It is there until they swing or
## the ball is in their hands, and shows only while they stand. A child of the batter's PlayerLook, which asks it
## which way to turn. Drawing only.

## The stick rocks a pixel, each so many seconds.
const WAGGLE_S: float = 0.14

var toward: Vector2 = Vector2.RIGHT
var weapon: Texture2D = null
var tip: Vector2i = ItemData.TIP_UP_RIGHT
var _age_s: float = 0.0
var _way: Vector2i = Vector2i.RIGHT
var _drawn: Vector2i = Vector2i(-1, 0)


## `look` stands ready for what comes from `to_px` off its body, with `bat` in hand.
static func take(look: PlayerLook, to_px: Vector2, bat: ItemData) -> BattingStance:
	var made := BattingStance.new()
	made.toward = to_px
	if bat != null:
		made.weapon = bat.sprite
		made.tip = bat.tip
	if is_instance_valid(look.acts.batting):
		look.acts.batting.queue_free()
	look.acts.batting = made
	look.add_child(made)
	return made


func _init() -> void:
	add_to_group(&"art_view")
	visible = false


func _process(delta: float) -> void:
	step(delta)


## One frame: the way they face and the stick's beat.
func step(delta: float) -> void:
	_age_s += delta
	var look := get_parent() as PlayerLook
	visible = look != null and look.gesture.now == BodyGesture.SWING and look.gesture.asked_frame == 0
	if not visible:
		return
	_way = Facing.way_of(toward)
	# Up the screen is the far side of the body (SwingArc).
	show_behind_parent = _way == Vector2i.UP
	z_index = 0 if show_behind_parent else SwingArc.OVER_Z
	var shown := Vector2i(floori(_age_s / WAGGLE_S) % 2, _way.x + _way.y * 2)
	if shown != _drawn:
		_drawn = shown
		queue_redraw()


## Where the stick is held now, from the batter's feet.
func hand() -> Vector2:
	var at: Vector2 = SwingArc.HANDS[Vector2i.RIGHT if _way == Vector2i.LEFT else _way][0]
	return Vector2(-at.x if _way == Vector2i.LEFT else at.x, at.y + float(maxi(_drawn.x, 0)))


func _draw() -> void:
	var points: Vector2i = SwingArc.POINTS[Vector2i.RIGHT if _way == Vector2i.LEFT else _way][0]
	if tip.x == 0 or tip.y == 0:
		points = Vector2i.UP
	elif _way == Vector2i.LEFT:
		points.x = -points.x
	HandsArt.draw_held(self, weapon, tip, hand(), points)
