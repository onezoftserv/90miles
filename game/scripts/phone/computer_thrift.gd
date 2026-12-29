class_name ComputerThrift
extends RefCounted
## computadora-que-no-da: a computer that cannot draw what its screen shows is spared as a phone at 30 is
## (PhoneThrift): what only tells is looked at in every other picture and hears of both at once. Nothing of the
## world's rules, of what moves or of what answers a key is. One that keeps up is not touched at all.

## How many pictures a second the screen shows, or less than 0 if it does not say. Asked only of a computer that looks
## slow: one that shows fewer than a slow computer draws says nothing of it.
var screen_hz: Callable = func() -> float: return DisplayServer.screen_get_refresh_rate()
# Whether it keeps up, by the phone's own measure: fewer than 50 a second for 8 seconds in a row of play, and then
# until the game is closed.
var _pace: PhonePace = PhonePace.new()
# Null until this computer is found slow.
var _thrift: PhoneThrift = null
var _tree: SceneTree = null


func is_on() -> bool:
	return _thrift != null


## How many it looks after.
func count() -> int:
	return _thrift.count() if _thrift != null else 0


## One picture of `delta` seconds of `shell`'s, drawn at `now_us`; `playing` is false when what it takes says
## nothing of the computer: a menu, a load, a fade, a night slept through, a window nobody looks at.
func picture(shell: Node, delta: float, now_us: int, playing: bool) -> void:
	if _thrift == null:
		_pace.drawn(now_us, playing)
		if not _pace.is_slow():
			return
		var shows: float = screen_hz.call()
		if shows > 0.0 and shows < PhonePace.SLOW_FPS:
			_pace = PhonePace.new()
			return
		_begin(shell)
	_thrift.picture(delta, true)


func _begin(shell: Node) -> void:
	_thrift = PhoneThrift.new()
	_tree = shell.get_tree()
	for node: Node in shell.find_children("*", "", true, false):
		_on_node(node)
	_tree.node_added.connect(_on_node)


func _on_node(node: Node) -> void:
	if not PhoneThrift.knows(node):
		return
	if node.is_node_ready():
		_thrift.take(node)
	else:
		node.ready.connect(_thrift.take.bind(node), CONNECT_ONE_SHOT)


## Its shell goes: whatever is left looks for itself again.
func end() -> void:
	if _thrift == null:
		return
	_tree.node_added.disconnect(_on_node)
	_thrift.picture(0.0, false)
	_thrift = null
