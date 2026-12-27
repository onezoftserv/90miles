class_name GamePointer
extends Node
## desde-que-abre (ui-shell "The game's own pointer"): the mouse's pointer in the game's pixels. An arrow, a
## hand over what a click presses, and a bar over a text field, as large as the window draws everything else.
## It goes while a gamepad plays (el-mando-a-la-mano), and in a run also once it has rested over nothing that a
## click presses, and it comes back as the mouse moves or clicks. It changes what is seen and nothing else:
## hover and clicks stay the engine's. la-otra-mitad: it goes on in the pause of a run alone, whose menu is
## worked with it.

## How long the mouse rests in a run before its pointer goes.
const REST_S: float = 3.0
## Each picture's side, and the largest picture that every system takes for a pointer.
const CELL_PX: int = 16
const MOST_PX: int = 128
## The pixel each picture points with.
const TIPS: Dictionary[Input.CursorShape, Vector2] = {
	Input.CURSOR_ARROW: Vector2.ZERO, Input.CURSOR_POINTING_HAND: Vector2(5.0, 0.0), Input.CURSOR_IBEAM: Vector2(3.0, 6.0),
}

@export var arrow: Texture2D = null
@export var hand: Texture2D = null
@export var text: Texture2D = null

## Whether a run is on, so a resting pointer goes.
var in_run: bool = false
## The pointer is out of sight.
var out_of_sight: bool = false
## The whole number the pictures are shown at (0: the system's own pointer).
var shown_at: int = 0

var _rested_s: float = 0.0
# A gamepad plays, and the mouse has not moved since.
var _put_away: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not DisplayServer.has_feature(DisplayServer.FEATURE_CUSTOM_CURSOR_SHAPE):
		return
	get_window().size_changed.connect(fit)
	fit()


func _exit_tree() -> void:
	out_of_sight = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if get_window().size_changed.is_connected(fit):
		get_window().size_changed.disconnect(fit)
	if shown_at == 0:
		return
	for shape: Input.CursorShape in TIPS:
		Input.set_custom_mouse_cursor(null, shape)


## Shows the pictures at the scale the window draws the 640×360 view at.
func fit() -> void:
	var scale: int = mini(DisplayFit.best_scale(get_window().size), floori(float(MOST_PX) / CELL_PX))
	if scale == shown_at:
		return
	shown_at = scale
	for shape: Input.CursorShape in TIPS:
		Input.set_custom_mouse_cursor(enlarged(picture(shape), scale), shape, TIPS[shape] * scale)


func picture(shape: Input.CursorShape) -> Texture2D:
	match shape:
		Input.CURSOR_POINTING_HAND:
			return hand
		Input.CURSOR_IBEAM:
			return text
	return arrow


# el-mando-a-la-mano: which device is in use, for every key a screen or a HUD names.
func _input(event: InputEvent) -> void:
	InputLabels.note(event)
	heard(event)


## `event` came in: a mouse brings its pointer back, a gamepad puts it away.
func heard(event: InputEvent) -> void:
	_put_away = InputLabels.current == InputLabels.Device.GAMEPAD and not event is InputEventMouse
	if event is InputEventMouse:
		_rested_s = 0.0
	_settle()


func _process(delta: float) -> void:
	var over: Control = get_viewport().gui_get_hovered_control()
	point_at(over)
	_rested_s = _rested_s + delta if in_run and not get_tree().paused and not is_pressed_by_clicks(over) else 0.0
	_settle()


func _settle() -> void:
	out_of_sight = _put_away or _rested_s >= REST_S
	var wanted: Input.MouseMode = Input.MOUSE_MODE_HIDDEN if out_of_sight else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != wanted:
		Input.mouse_mode = wanted


## A click does something on `over`: the hand is shown there.
static func is_pressed_by_clicks(over: Control) -> bool:
	return over != null and over.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND


## The hand over a button or a slider that can be used, the arrow over one that is off. Anything else that
## takes a click says so itself, with its `mouse_default_cursor_shape`.
static func point_at(over: Control) -> void:
	if not (over is BaseButton or over is Slider):
		return
	var off: bool = (over as BaseButton).disabled if over is BaseButton else not (over as Slider).editable
	var wanted: Control.CursorShape = Control.CURSOR_ARROW if off else Control.CURSOR_POINTING_HAND
	if over.mouse_default_cursor_shape != wanted:
		over.mouse_default_cursor_shape = wanted


## `source` with every pixel `scale` pixels wide.
static func enlarged(source: Texture2D, scale: int) -> ImageTexture:
	var image := source.get_image().duplicate() as Image
	image.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)
