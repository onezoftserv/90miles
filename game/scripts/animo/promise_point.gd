class_name PromisePoint
extends Interactable
## la-promesa (survival-meters "La promesa"): where a promise is made, beside the little shrine.
## Holding interact there gives up part of the player's maximum Salud for one time of getting up
## alone later in the run. It only reports the hold; AnimoPlaces, on the host, checks and makes it.
## It is offered only to a living player who has made no promise this run and can afford it. Drawn
## as a candle stub and a coin on the sand, lit once anyone here has promised. Drawing only.

const PROMPT: StringName = &"make_promise"
const WAX: Color = Color("#cbdbfc")
const WAX_SHADE: Color = Color("#9badb7")
const FLAME: Color = Color("#fbf236")
const FLAME_CORE: Color = Color("#ffffff")
const COIN: Color = Color("#d9a066")

## The island's keeper, which answers who may promise here.
var keeper: AnimoPlaces = null
## A promise was made here on this peer's island: the candle burns.
var lit: bool = false:
	set(value):
		if value == lit:
			return
		lit = value
		queue_redraw()


func _init() -> void:
	prompt_id = PROMPT
	hides_contents = true
	# Flat on the sand: under the players and the things that stand up.
	z_index = -1


func usable_by(by: Node) -> bool:
	return keeper != null and is_instance_valid(keeper) and keeper.can_promise(by)


func _draw() -> void:
	draw_rect(Rect2(-1.0, -1.0, 2.0, 4.0), WAX)
	draw_rect(Rect2(0.0, 0.0, 1.0, 3.0), WAX_SHADE)
	draw_rect(Rect2(3.0, 2.0, 2.0, 1.0), COIN)
	if lit:
		draw_rect(Rect2(-1.0, -3.0, 2.0, 2.0), FLAME)
		draw_rect(Rect2(-1.0, -2.0, 1.0, 1.0), FLAME_CORE)
