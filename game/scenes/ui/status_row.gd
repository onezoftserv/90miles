class_name StatusRow
extends HBoxContainer
## hud-clarity, survival-meters "Bleeding tag on the HUD" and "Sunstroke tag on the HUD": one status
## row in the meters window under the bars, shown only while its status applies: a 7×7 icon, the word
## in the alert red and a 32×7 time bar right-aligned to the bars' value column, a 1 px outline round a
## 30×5 fill that drains as the status runs out (the bleeding's time, the sunstroke's cooling). The
## icon, word and colour are set per instance in meters_hud.tscn. Drawing only.
## la-pantalla-responde: a status that begins hops its icon twice, and its word is cream for that long.

const FILL_SIZE: Vector2 = Vector2(30.0, 5.0)
## que-se-vea-de-lejos: the same beside large letters, as tall as the meters' bars.
const LARGE_FILL_SIZE: Vector2 = Vector2(30.0, 7.0)
const NEW_S: float = 0.4

## Which status the row shows (MetersHud.status_row looks it up): &"sunstroke" or &"bleeding".
@export var key: StringName = &""
@export var icon_texture: Texture2D = null
@export var word_text: String = ""
@export var fill_color: Color = HudStyle.ALERT

@onready var icon: TextureRect = $Icon
@onready var word: Label = $Word
## The 32×7 box: its outline and the fill.
@onready var bar_box: Control = $Cell/Box
@onready var _fill: ColorRect = $Cell/Box/Fill

## The size of the letters the row is laid out for.
var letters: Letra.Size = Letra.Size.NORMAL
var _ratio: float = 0.0
var _her: bool = false


func _ready() -> void:
	icon.texture = icon_texture
	say_of()
	_fill.color = fill_color
	dress(Letra.size)
	set_active(false)
	show_fill(0.0)


## Lays the row out in letters of the size `next`.
func dress(next: Letra.Size) -> void:
	letters = next
	var row: float = Letra.ROW_PX[letters]
	Letra.dress(word, true, letters)
	icon.custom_minimum_size = Vector2(MeterBar.ICON_PX[letters], row)
	word.custom_minimum_size.y = row
	var frame: Vector2 = fill_size() + Vector2(2.0, 2.0)
	(bar_box.get_parent() as Control).custom_minimum_size = Vector2(frame.x, row)
	bar_box.position = Vector2(0.0, MeterBar.BOX_TOP_PX[letters])
	bar_box.size = frame
	show_fill(_ratio)


## The fill area now, by the size of the row's letters.
func fill_size() -> Vector2:
	return LARGE_FILL_SIZE if letters == Letra.Size.LARGE else FILL_SIZE


## mijo-y-mija: the word for whoever the meters are of, a woman (`her`) or a man.
func say_of(her: bool = Habla.woman) -> void:
	_her = her
	word.text = Habla.t(word_text, her)


# The language changed in the middle of a run.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		say_of(_her)


## Shows or hides the row; its word hides with it, so MetersHud.bleeding_tag() still reads the state.
func set_active(active: bool) -> void:
	if active and not visible:
		HudPop.play(icon, HudPop.NOD, Vector2.UP)
		if not HurtCues.reduce_flashes:
			HudTint.hold(word, HudStyle.CREAM, NEW_S)
	visible = active
	word.visible = active


## la-pantalla-responde: what the row shows now is no news (a body just bound).
func settle() -> void:
	HudPop.rest(icon)
	HudTint.rest(word)


## Fills the time bar to `ratio` (0 to 1), in whole pixels.
func show_fill(ratio: float) -> void:
	_ratio = clampf(ratio, 0.0, 1.0)
	_fill.size = Vector2(ceilf(_ratio * fill_size().x - 0.0001), fill_size().y)


## How full the time bar is, 0 to 1.
func fill_ratio() -> float:
	return _ratio
