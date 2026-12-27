class_name CraftWork
extends PanelContainer
## a-la-primera (inventory-hud "What the hands are making at the bench"): what this peer's own player is
## making at a bench, in a small window at their feet: the recipe's name, a bar and its percentage. A bench
## recipe goes on by itself for up to a minute after one press, with the list closed, and nothing said so: a
## player pressed again, or walked off and lost it. When they do walk off, the notice row says it was left.
## Drawing only: it reads what the drawn body's hands are on (`BodyTask`), which every peer has.

const BAR_PX: Vector2 = Vector2(48.0, 4.0)
## The window's top, this far under the point the body stands on.
const FEET_PX: float = 6.0
const VIEW: Rect2 = Rect2(4.0, 60.0, 632.0, 240.0)
const DROPPED_KEY: StringName = &"craft_dropped"
const PERCENT_KEY: StringName = &"percent"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
var notice: HudNotice = null
## Whether the HUD wants it away (a screen over the run).
var held: bool = false

var _text: HudText = HudText.load_default()
var _title: Label = Label.new()
var _percent: Label = Label.new()
var _bar: ColorRect = ColorRect.new()
var _fill: ColorRect = ColorRect.new()
var _recipe: RecipeData = null
var _share: float = 0.0
# Where the bench it is made at stands.
var _bench_at: Vector2 = Vector2.ZERO


func _init() -> void:
	name = "CraftWork"
	theme_type_variation = &"HudPanelThin"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 1)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rows)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_child(_title)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_child(row)
	_bar.color = HudStyle.TRACK
	_bar.custom_minimum_size = BAR_PX
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_bar)
	_fill.color = HudStyle.SUN
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(_fill)
	_percent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_percent)


func _ready() -> void:
	add_to_group(RunHud.AVOID_GROUP)


## What is being made now, or null.
func making() -> RecipeData:
	return _recipe


## How far it is, 0 to 1.
func share() -> float:
	return _share if _recipe != null else 0.0


## One frame.
func tick() -> void:
	var player: PlayerBody = session.body(local_peer) if is_instance_valid(session) else null
	_read(player)
	visible = _recipe != null and not held and not session.has_left(local_peer)
	if not visible:
		return
	var locale: String = CoopSession.locale_of(session)
	Letra.dress(_title)
	Letra.dress(_percent)
	_title.text = _recipe.get_display_name(locale)
	_percent.text = _text.line(PERCENT_KEY, locale) % floori(share() * 100.0)
	_fill.size = Vector2(roundf(BAR_PX.x * share()), BAR_PX.y)
	size = get_combined_minimum_size()
	var feet: Vector2 = to_hud.call(player.get_global_transform_with_canvas().origin)
	var at := Vector2(roundf(feet.x - size.x / 2.0), roundf(feet.y + FEET_PX))
	position = at.clamp(VIEW.position, VIEW.end - size)


# What `player` is making now. One that ends with them out of the bench's reach was left, not finished.
func _read(player: PlayerBody) -> void:
	var task: BodyTask = BodyTask.of(player) if player != null else null
	var was: RecipeData = _recipe
	_recipe = null
	if task != null and task.prompt_id == BodyTask.BENCH and GameState.content.has_entry(&"recipes", task.recipe_id):
		_recipe = GameState.content.get_entry(&"recipes", task.recipe_id) as RecipeData
		_share = clampf(task.fraction, 0.0, 1.0)
		_bench_at = task.at
		return
	if was == null or player == null or notice == null or Workbench.reaches(_bench_at, player.global_position):
		return
	if CoopSession.is_alive(player) and not player.downed and not player.captive:
		notice.show_line(_text.line(DROPPED_KEY, CoopSession.locale_of(session)))
