class_name PromisePoint
extends Interactable
## la-promesa (survival-meters "La promesa"): where a promise is made, beside the little shrine.
## Holding interact there gives up part of the player's maximum Salud for one time of getting up
## alone later in the run. It only reports the hold; AnimoPlaces, on the host, checks and makes it.
## It is offered only to a living player who has made no promise this run and can afford it. Drawn
## as a candle stub and a coin on the sand, lit once anyone here has promised. Drawing only.

const PROMPT: StringName = &"make_promise"
## art-objetos: its look, the candle stub and coin `unlit`, or `lit`.
const ART: SpriteFrames = preload("res://assets/art/structures/promise_candle_frames.tres")
const ART_FOOT_PX: float = 3.0
## la-candela-viva: where the picture's flame stands on its wick.
const FLAME_AT: Vector2 = Vector2(-2.0, -6.0)

## The island's keeper, which answers who may promise here.
var keeper: AnimoPlaces = null
## A promise was made here on this peer's island: the candle burns.
var lit: bool = false:
	set(value):
		if value == lit:
			return
		lit = value
		_flame.lit = value
		queue_redraw()
var _flame: CandleFlame = CandleFlame.new()


func _init() -> void:
	prompt_id = PROMPT
	hides_contents = true
	# los-trastos-del-monte: before the shrine's stones, sorted with it and the people by its foot. Flat on the
	# sand it was under the shrine, and nobody saw whether it burned.
	_flame.position = FLAME_AT
	add_child(_flame)


func usable_by(by: Node) -> bool:
	return keeper != null and is_instance_valid(keeper) and keeper.can_promise(by)


func _draw() -> void:
	PropLook.draw(self, ART, look(), ART_FOOT_PX)


## art-objetos: `lit` once anyone here has promised, else `unlit`.
func look() -> StringName:
	return &"lit" if lit else &"unlit"
