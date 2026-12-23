class_name OficioScene
extends TextureRect
## cada-oficio-su-lugar (ui-shell "The oficio window's place"): where the oficio on show comes from, with
## the player's own figure standing in it, in the look they picked, breathing as on the island. A closed
## oficio shows its place in the dark with nobody in it. Drawing only.

const ANIMATION: StringName = &"idle_down"
## Where the feet stand on the picture (FEET of tools/art/oficios.py).
const FEET: Vector2 = Vector2(84.0, 57.0)
const SHUT: Color = Color(0.13333333, 0.1254902, 0.20392157)
## How much of a closed oficio's place still shows.
const SHUT_SHARE: float = 0.72

var figure: AnimatedSprite2D = null
## The pinta the figure wears ("" is the slot's own look).
var pinta: String = ""
## mijo-y-mija: the seat of whoever is asked, whose clothes and own look the figure has.
var slot: int = 0
var shut: bool = false


## Shows `picture` with the figure of `worn` in seat `seat`; `closed` leaves it dark and empty.
func show_place(picture: Texture2D, worn: String, closed: bool = false, seat: int = 0) -> void:
	texture = picture
	visible = picture != null
	shut = closed
	if figure == null or worn != pinta or seat != slot:
		_dress(worn, seat)
	figure.visible = not shut
	queue_redraw()


func _dress(worn: String, seat: int) -> void:
	pinta = worn
	slot = seat
	if figure == null:
		figure = AnimatedSprite2D.new()
		figure.name = &"Figure"
		figure.centered = false
		figure.offset = PlayerPose.OFFSET
		figure.position = FEET - Vector2(0.0, PlayerLook.FEET_PX)
		add_child(figure)
	figure.material = LobbyCrew.clothes_of(slot)
	figure.sprite_frames = LookComposer.compose(Pinta.apply(BodyArt.standard().look_for_slot(slot), worn)).frames
	figure.play(ANIMATION)


func _draw() -> void:
	if shut:
		draw_rect(Rect2(Vector2.ONE, size - Vector2(2.0, 2.0)), Color(SHUT, SHUT_SHARE))
	else:
		draw_rect(Rect2(FEET + LobbyCrew.SHADE.position + Vector2(1.0, 0.0), LobbyCrew.SHADE.size - Vector2(2.0, 0.0)), LobbyCrew.SHADE_COLOR)
		draw_rect(Rect2(FEET + LobbyCrew.SHADE.position + Vector2(0.0, 1.0), LobbyCrew.SHADE.size - Vector2(0.0, 2.0)), LobbyCrew.SHADE_COLOR)
