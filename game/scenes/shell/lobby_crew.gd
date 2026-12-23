class_name LobbyCrew
extends TextureRect
## cuatro-en-la-balsa (ui-shell "Lobby"): the lobby's picture: the raft at sea with everybody aboard standing
## on it, each at their own place and in the look the run will give them (their slot's clothes and the look
## they picked), breathing as on the island, and nobody where a seat is free. Drawing only: it reads the
## looks it is given, and the lobby writes the names under it. la-balsa-con-nombre: what each one flies waves from
## a pole behind them. cual-es-cual: with friends aboard, a small arrow says which one is this window's own player.

const LOOK_SCENE: String = "res://scenes/art/player_look.tscn"
const ANIMATION: StringName = &"idle_down"
## Where a player's feet stand on the picture: the first seat's middle, the next one's step and the plank.
const FIRST_X: float = 46.0
const STEP_X: float = 92.0
const FEET_Y: float = 45.0
## A shade on the planks under their feet.
const SHADE: Rect2 = Rect2(-7.0, -1.0, 14.0, 3.0)
const SHADE_COLOR: Color = Color(0.13333333, 0.1254902, 0.20392157, 0.4)
## The foot of a player's pole, from their feet: on the far log, and what flies over nobody's face.
const POLE: Vector2 = Vector2(-19.0, -13.0)
## The arrow over one's own head, and its middle from their feet: over the tallest hat there is.
const YOU: Texture2D = preload("res://assets/art/ui/arrow_down.png")
const YOU_UP: Vector2 = Vector2(0.5, -36.0)

# Who stands at each seat, left to right: "slot|pinta", empty where nobody does.
var _shown: PackedStringArray = []
# The seat of this window's own player, or -1 (nobody else aboard, or not known yet).
var _you: int = -1


## Shows `looks` left to right, each [look slot, pinta]; an empty Array leaves its seat free. `you` is the seat of this
## window's own player, or -1.
func show_crew(looks: Array[Array], you: int = -1) -> void:
	if you != _you:
		_you = you
		queue_redraw()
	var asked := PackedStringArray()
	for look: Array in looks:
		asked.append("%d|%s" % [look[0], look[1]] if look.size() == 2 else "")
	if asked == _shown:
		return
	_shown = asked
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for seat: int in looks.size():
		if looks[seat].size() != 2:
			continue
		var flown: StringName = RaftFlagsLook.look_of(looks[seat][1])
		if RaftFlagsLook.art().has_animation(flown):
			var pole := RaftFlagsLook.pole(flown, feet_of(seat) + POLE, seat)
			pole.name = "Pole%d" % (seat + 1)
			add_child(pole)
		add_child(_figure(seat, looks[seat][0], looks[seat][1]))
	queue_redraw()


## Who stands at each seat, left to right: "look slot|pinta", empty where nobody does.
func shown() -> PackedStringArray:
	return _shown


## cual-es-cual: where the arrow over one's own head is drawn, empty with no arrow.
func you_rect() -> Rect2:
	if _you < 0 or _you >= _shown.size() or _shown[_you].is_empty():
		return Rect2()
	return Rect2((feet_of(_you) + YOU_UP - YOU.get_size() / 2.0).floor(), YOU.get_size())


## The figures aboard, left to right.
func figures() -> Array[AnimatedSprite2D]:
	var found: Array[AnimatedSprite2D] = []
	for child: Node in get_children():
		if String(child.name).begins_with("Seat"):
			found.append(child as AnimatedSprite2D)
	return found


## What flies behind each figure that has something, left to right.
func poles() -> Array[AnimatedSprite2D]:
	var found: Array[AnimatedSprite2D] = []
	for child: Node in get_children():
		if String(child.name).begins_with("Pole"):
			found.append(child as AnimatedSprite2D)
	return found


## Where the feet of whoever sits at `seat` (from 0) stand, in the picture's pixels.
static func feet_of(seat: int) -> Vector2:
	return Vector2(FIRST_X + STEP_X * seat, FEET_Y)


func _draw() -> void:
	for seat: int in _shown.size():
		if not _shown[seat].is_empty():
			var feet: Vector2 = feet_of(seat)
			draw_rect(Rect2(SHADE.position + feet + Vector2(1.0, 0.0), SHADE.size - Vector2(2.0, 0.0)), SHADE_COLOR)
			draw_rect(Rect2(SHADE.position + feet + Vector2(0.0, 1.0), SHADE.size - Vector2(0.0, 2.0)), SHADE_COLOR)
	var arrow: Rect2 = you_rect()
	if arrow.has_area():
		for side: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_texture(YOU, arrow.position + side, HudStyle.OUTLINE)
		draw_texture(YOU, arrow.position)


func _figure(seat: int, slot: int, pinta: String) -> AnimatedSprite2D:
	var figure: AnimatedSprite2D = figure_of(slot, pinta)
	figure.name = "Seat%d" % (seat + 1)
	figure.offset = PlayerPose.OFFSET
	figure.position = feet_of(seat) - Vector2(0.0, PlayerLook.FEET_PX)
	# Nobody breathes in step with the next one.
	figure.set_frame_and_progress(seat % maxi(figure.sprite_frames.get_frame_count(ANIMATION), 1), 0.25 * seat)
	return figure


## The player of look slot `slot` in `pinta`, facing the camera and breathing, drawn from its top left.
static func figure_of(slot: int, pinta: String) -> AnimatedSprite2D:
	var figure := AnimatedSprite2D.new()
	figure.centered = false
	figure.sprite_frames = figure_frames(slot, pinta)
	figure.material = clothes_of(slot)
	figure.play(ANIMATION)
	return figure


## The frames of look slot `slot` in `pinta` (composed once and kept).
static func figure_frames(slot: int, pinta: String) -> SpriteFrames:
	return LookComposer.compose(Pinta.apply(BodyArt.standard().look_for_slot(slot), pinta)).frames


## The player look's own shader with the clothes of look slot `slot`, dry.
static func clothes_of(slot: int) -> ShaderMaterial:
	var look: Node = (load(LOOK_SCENE) as PackedScene).instantiate()
	var sprite := look.get_node(^"Sprite") as AnimatedSprite2D
	var clothes := (sprite.material as ShaderMaterial).duplicate() as ShaderMaterial
	clothes.set_shader_parameter(&"slot_row", clampi(slot, 0, NetPeers.MAX_PLAYERS - 1) + 1)
	clothes.set_shader_parameter(&"water_line_on", false)
	look.free()
	return clothes
