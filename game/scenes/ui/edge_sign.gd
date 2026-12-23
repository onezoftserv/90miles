class_name EdgeSign
extends Control
## el-humito, la-que-no-salio (ui-shell): a sign at the view's edge that says which way something out of
## the view lies: the smoke of people (SmokeSigns), the rag somebody tied to a pole (InlandSign). What is
## alike in all of them: whose HUD it is on, what hides it (a screen, a weather that blinds sight, a player
## at sea, held or taken), where it goes (where the line from the view's centre leaves the raft-site
## arrow's FRAME, slid clear of the HUD's windows) and when an island is a new one. Drawing only: each peer
## draws its own from what every peer already has, and nothing is sent.

## Steps of 8 px along the frame's edge a sign tries each way to get clear of a window (the libreta's card
## is 240 px wide).
const SLIDE_TRIES: int = 16

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Whether the HUD wants the sign away (a screen, the crafting list or a sign note).
var held: bool = false
## The rects the sign never covers (the HUD's windows and the arrows).
var avoid: Callable = func() -> Array[Rect2]: return []

# Seconds this island has stood, and whether the player remarked on the sign here.
var _stood_s: float = 0.0
var _said_here: bool = false
var _text: HudText = HudText.load_default()
var _layout_id: int = 0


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


# The rect of a sign of `size` px for something at `point` (HUD pixels, out of the view).
func _edge_rect(point: Vector2, size_px: Vector2) -> Rect2:
	var frame: Rect2 = SiteArrow.frame
	var half: Vector2 = size_px / 2.0
	var centre: Vector2 = SiteArrow.place(point).get_center().clamp(frame.position + half, frame.end - half)
	var blocked: Array[Rect2] = []
	blocked.assign(avoid.call())
	return TeammatePointers.clear_place(Rect2((centre - half).floor(), size_px), blocked, 8.0, SLIDE_TRIES)


# Fog and a squall hide it (what keeps a launch from being seen, as LaunchSight has it).
func _blind() -> bool:
	var weather: WeatherData = WeatherManager.sky.weather.current
	return weather != null and (weather.patrols_in_port or weather.disabled_senses.has(DataEnums.Sense.SIGHT))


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
# bubble only this peer sees; never over something they are saying. Returns whether they said it now.
func _say_once(key: StringName, line: String, delay_s: float, show_s: float) -> bool:
	if _said_here or _stood_s < delay_s:
		return false
	var player: PlayerBody = _player()
	if player == null or not ConditionCheck.can_speak(player) or player.has_node(NodePath(CoopSession.BUBBLE_NAME)):
		return false
	_said_here = true
	session.show_bubble(player, OtrosOjos.say(session, key, line, CoopSession.locale_of(session)), null, show_s)
	return true
