class_name HudCurtain
extends Node
## de-una-pantalla-a-otra (guardacostas-stealth "Capture staging"; design D8): the run's HUD leaves the
## stage of La captura and comes back in four even steps over 0.2 s, while the bars move, instead of being
## gone and there again in one frame. It only thins what is drawn: a staged piece counts as hidden from the
## first frame (`RunHud.is_staged_hidden`), and counts as back from the first frame too. Each piece ends
## with the alpha it had. At rest it does not run.

const STEP_S: float = 0.05
const STEPS: int = 4

# Each piece, with the alpha it had: RunHud's own list, which this empties once all are back.
var _alphas: Dictionary[CanvasItem, float] = {}
var _closing: bool = false
var _age_s: float = 0.0
var _began: int = -1


func _init() -> void:
	name = &"HudCurtain"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)


## Thins the pieces of `alphas` (each with the alpha it has when it is all there) away.
func close(alphas: Dictionary[CanvasItem, float]) -> void:
	_start(alphas, true)


## Brings them back, and empties `alphas` when they are.
func open(alphas: Dictionary[CanvasItem, float]) -> void:
	_start(alphas, false)


func _start(alphas: Dictionary[CanvasItem, float], closing: bool) -> void:
	_alphas = alphas
	_closing = closing
	_age_s = 0.0
	_began = Engine.get_process_frames()
	set_process(true)
	_show(1)


func _process(delta: float) -> void:
	if Engine.get_process_frames() != _began:
		step(delta)


## One frame of it.
func step(delta: float) -> void:
	_age_s += delta
	var done: int = mini(floori(_age_s / STEP_S + 0.01) + 1, STEPS)
	_show(done)
	if done == STEPS:
		set_process(false)
		if not _closing:
			_alphas.clear()


func _show(done: int) -> void:
	var share: float = float(STEPS - done if _closing else done) / STEPS
	# A piece may go for good while the scene plays: its key is still here, and only an untyped list can
	# hold it.
	var pieces: Array = _alphas.keys()
	for piece: Variant in pieces:
		if is_instance_valid(piece):
			(piece as CanvasItem).modulate.a = _alphas[piece] * share
