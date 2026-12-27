class_name GroundCraft
extends Interactable
## A player's own ground craft point (crafting-inventory "Ground craft", fire-anywhere): the hold
## that makes a ground recipe's structure (the fogatica) on the cell the player stands on, with no
## workbench. Its Crafter makes it, as its child, so it is not one of the body's own interactables
## (which the picker skips) and it follows the body itself. Offered only to its own player, only
## while a ground recipe can be made here (`Crafter.ground_recipe`), and below everything else in
## reach (PRIORITY, under a cross's -1: la-cruz): a pick-up, a bench or a fire under the player is
## pressed first, and a cross within reach is still looked at. While
## interact is held it stays where the press began, so walking off drops the hold like any other.
## It only reports the hold; the Crafter, on the host, makes the structure.

const NODE_NAME: StringName = &"GroundCraft"
const PROMPT_ID: StringName = &"ground_craft"
const PRIORITY: int = -2

var crafter: Crafter = null
## Where the point is, in the body's parent's coordinates (the session's): the body's position when
## interact was last up.
var spot: Vector2 = Vector2.ZERO


func _init() -> void:
	name = NODE_NAME
	prompt_id = PROMPT_ID
	priority = PRIORITY


func _ready() -> void:
	_follow()


func _physics_process(_delta: float) -> void:
	var body: PlayerBody = crafter.body if crafter != null else null
	if body != null and not body.intent.interact_held:
		_follow()


func usable_by(by: Node) -> bool:
	if crafter == null or by != crafter.body:
		return false
	# enredado: the net in hand has the button first (a cast, a throw, untangling it).
	if crafter.hand_work != null and crafter.hand_work.usable_by(by):
		return false
	return crafter.ground_recipe(spot) != null


## The recipe's time for this player: friction, or the carried fast tool's.
func hold_time_for(by: Node) -> float:
	var recipe: RecipeData = crafter.ground_recipe(spot) if crafter != null and by == crafter.body else null
	return crafter.recipe_time(recipe) if recipe != null else hold_time_s


## lo-que-cuesta: what making it takes from this player.
func energy_for(by: Node) -> float:
	var recipe: RecipeData = crafter.ground_recipe(spot) if crafter != null and by == crafter.body else null
	return crafter.price_of(recipe).x if recipe != null else 0.0


## lo-que-cuesta: whether wet hands stretch the hold.
func slowed_by_water(by: Node) -> bool:
	return crafter != null and by == crafter.body and crafter.wet_hands(crafter.ground_recipe(spot))


## la-pala: the recipe's own verb when it names one ("Cavar"), else the ground craft's ("Armar").
func prompt_id_for(by: Node) -> StringName:
	var recipe: RecipeData = crafter.ground_recipe(spot) if crafter != null and by == crafter.body else null
	return recipe.ground_prompt_id if recipe != null and not recipe.ground_prompt_id.is_empty() else PROMPT_ID


## The prompt names what would be made.
func prompt_target(_by: Node, locale: String) -> String:
	var recipe: RecipeData = crafter.ground_recipe(spot) if crafter != null else null
	return recipe.get_display_name(locale) if recipe != null else ""


func _follow() -> void:
	var body: PlayerBody = crafter.body if crafter != null else null
	if body != null:
		spot = body.position
		global_position = body.global_position
