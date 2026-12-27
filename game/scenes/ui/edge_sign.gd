class_name EdgeSign
extends Control
## el-humito, la-que-no-salio (ui-shell): a sign at the view's edge that says which way something out of
## the view lies: the smoke of people (SmokeSigns), the rag somebody tied to a pole (InlandSign). What is
## alike in all of them: whose HUD it is on, what hides it (a screen, a weather that blinds sight, a player
## at sea, held or taken), where it goes (where the line from the view's centre leaves FRAME, slid clear
## of the HUD's windows), the small window it is drawn in with the raft arrow's own arrow beside it (el-humo-se-ve:
## on the bare sand of the view's edge a sign was taken for a thing standing there), and when an island is a new one. Drawing only: each peer
## draws its own from what every peer already has, and nothing is sent.

## lejos-de-la-boca: the band a sign keeps to, right under the rows at the top. The raft arrow's starts as low as
## the windows at the sides end, and a sign this tall hung from there over the player's head and what they said.
const FRAME: Rect2 = Rect2(8.0, 48.0, 624.0, 252.0)
## Where four rows of large letters stand over the player's head: they reach up into the band, so with those a sign
## to the north starts beside them, and does not step aside each time somebody speaks.
const LARGE_WORDS: Rect2 = Rect2(234.0, 80.0, 172.0, 100.0)
## Steps of 8 px along the frame's edge a sign tries each way to get clear of a window (the libreta's card
## is 240 px wide).
const SLIDE_TRIES: int = 20
## The window's edge round the picture, and how far out of the window the arrow's middle stands.
const PAD_PX: float = 2.0
const ARROW_OUT_PX: float = 6.0
const STRAIGHT: Texture2D = preload("res://assets/art/ui/arrow_straight.png")
const DIAGONAL: Texture2D = preload("res://assets/art/ui/arrow_diagonal.png")

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Whether the HUD wants the sign away (a screen, the crafting list or a sign note).
var held: bool = false
## The rects the sign never covers (the HUD's windows and the arrows).
var avoid: Callable = func() -> Array[Rect2]: return []
## cada-flecha-su-nombre: the names over the friends' heads and their strips (RunHud.over_head_rects), which it steps off
## where there is a place for it.
var over_heads: Callable = func() -> Array[Rect2]: return []

# Seconds this island has stood, and whether the player remarked on the sign here.
var _stood_s: float = 0.0
var _said_here: bool = false
var _text: HudText = HudText.load_default()
var _layout_id: int = 0
var _octant: int = 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


# This peer's player while they can look about the island, or null.
func _player() -> PlayerBody:
	if not is_instance_valid(session) or not is_inside_tree() or session.has_left(local_peer):
		return null
	var player := session.body(local_peer)
	return null if player == null or player.taken or player.captive else player


# Where `node` is in HUD pixels.
func _at(node: Node2D) -> Vector2:
	return to_hud.call(node.get_global_transform_with_canvas().origin)


## The way the sign points, one of SiteArrow.DIRECTIONS.
func direction() -> Vector2i:
	return SiteArrow.DIRECTIONS[_octant]


## How big a whole sign is round a picture of `picture_px`: its window's edge, and room for the arrow on any side.
static func whole_px(picture_px: Vector2) -> Vector2:
	return picture_px + Vector2.ONE * 2.0 * (PAD_PX + _arrow_room())


## The window's rect in the rect of a whole sign.
static func window_in(whole: Rect2) -> Rect2:
	return whole.grow(-_arrow_room())


static func _arrow_room() -> float:
	return ARROW_OUT_PX + floorf(SiteArrow.ARROW_SIZE.x * 0.5)


# The rect of a whole sign round a picture of `picture_px`, for something at `point` (HUD pixels, out of the view).
func _edge_rect(point: Vector2, picture_px: Vector2) -> Rect2:
	var room: Vector2 = whole_px(picture_px)
	var half: Vector2 = room / 2.0
	# la-jaba-en-la-mano: on a phone, what the buttons leave of it.
	var frame: Rect2 = SiteArrow.free_of(FRAME)
	_octant = SiteArrow.octant_of(point)
	var centre: Vector2 = SiteArrow.place(point, frame).get_center().clamp(frame.position + half, frame.end - half)
	var blocked: Array[Rect2] = []
	blocked.assign(avoid.call())
	if Letra.is_large():
		blocked.append(LARGE_WORDS)
	var usual := Rect2((centre - half).floor(), room)
	var read: Array[Rect2] = []
	read.assign(over_heads.call())
	var aside: Rect2 = TeammatePointers.clear_place(usual, blocked + read, 8.0, SLIDE_TRIES, frame)
	return aside if aside.has_area() else TeammatePointers.clear_place(usual, blocked, 8.0, SLIDE_TRIES, frame)


# Draws the window and the arrow of the whole sign at `whole`; returns where the picture goes.
func _draw_window(whole: Rect2) -> Rect2:
	var window: Rect2 = window_in(whole)
	draw_style_box(get_theme_stylebox(&"panel", &"HudPanelThin"), window)
	var out := Vector2(direction())
	var at: Vector2 = window.get_center().floor() + (out * (window.size * 0.5 + Vector2.ONE * ARROW_OUT_PX)).round()
	SiteArrow.draw_arrow(self, _octant, at, STRAIGHT, DIAGONAL)
	return window.grow(-PAD_PX)


# Fog and a squall hide it (what keeps a launch from being seen, as LaunchSight has it).
func _blind() -> bool:
	return LaunchSight.blind_in(WeatherManager.sky.weather.current)


func _follow_island(delta: float) -> void:
	var layout: IslandLayoutData = ChainVariants.layout_on(session)
	var id: int = layout.get_instance_id() if layout != null else 0
	if id != _layout_id:
		_layout_id = id
		_stood_s = 0.0
		_said_here = false
		_on_new_island()
	_stood_s += maxf(delta, 0.0)


func _on_new_island() -> void:
	pass


# This peer's own player says `line`, or another of their ways to say `key` (OtrosOjos), for `show_s`, once an island and once it has stood `delay_s`, in a
# bubble only this peer sees; never over something they are saying nor while something hunts them, and again after a danger that cuts it short (acaba-de-decirlo). Returns whether they said it now.
# la-ultima-lectura: `way` is the compass point that whichever way was picked names (VariantWatch.HEADING).
func _say_once(key: StringName, line: String, delay_s: float, show_s: float, way: String = "") -> bool:
	if _said_here or _stood_s < delay_s:
		return false
	var player: PlayerBody = _player()
	if player == null or not ConditionCheck.can_speak(player) or player.has_node(NodePath(CoopSession.BUBBLE_NAME)) or Hunt.after(player):
		return false
	_said_here = true
	session.say_in_turn(player, OtrosOjos.say(session, key, line, CoopSession.locale_of(session)).replace(VariantWatch.HEADING, way), show_s)
	return true
