class_name PhoneOpening
extends CanvasLayer
## sin-un-salto: a phone shows our raft on a ground of one colour from the tap on the icon (tools/build/opening.py)
## and while the game is made ready (PhoneDoor). The first picture of the game's own frame is that same ground and
## nothing else, which any phone draws at once. The title is made and drawn under it, however long its first
## pictures take, and then the ground clears.

signal cleared

## Over the buttons too.
const ON_TOP: int = 30
## Pictures of the title drawn under the ground: the phone makes its shaders in the first ones.
const UNDER: int = 3
const CLEAR_S: float = 0.45
## A picture that took longer counts as this, or one slow picture would be the whole of it.
const STEP_S: float = 0.05

var ground := ColorRect.new()
var _view: SubViewport = null
var _draws: SubViewport.UpdateMode = SubViewport.UPDATE_ALWAYS
var _pictures: int = 0
var _clearing_s: float = 0.0


## Over the game that is drawn in `view`.
func _init(view: SubViewport = null) -> void:
	name = &"Opening"
	layer = ON_TOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	ground.color = RenderingServer.get_default_clear_color()
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	# A finger on the title is the title's, however early.
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	_view = view
	if _view != null:
		_draws = _view.render_target_update_mode
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _process(delta: float) -> void:
	_pictures += 1
	if _pictures == 2 and _view != null:
		_view.render_target_update_mode = _draws
	if _pictures <= 1 + UNDER:
		return
	_clearing_s += minf(delta, STEP_S)
	ground.modulate.a = 1.0 - smoothstep(0.0, CLEAR_S, _clearing_s)
	if _clearing_s >= CLEAR_S:
		cleared.emit()
		queue_free()
