class_name PhoneThrift
extends RefCounted
## telefono-humilde: at 30 pictures a second, what only tells (the sounds, the bars, a sign, a thing lying on the
## sand) is looked at in every other picture and hears of both at once, half of them in one and half in the next.
## What moves on the screen or answers a finger is never here. Nothing of the world's rules is.

## Every node of these, by where its script is.
const SOUNDS: String = "res://scripts/audio/"
const TELLERS: Array[String] = [
	"res://scenes/art/structure_look.gd",
	"res://scenes/art/growth_view.gd",
	"res://scenes/creatures/creature_mood.gd",
	"res://scenes/creatures/creature_tell.gd",
	"res://scenes/items/world_item_look.gd",
	"res://scenes/ui/clock_strip.gd",
	"res://scenes/ui/meter_voices.gd",
	"res://scenes/ui/meters_hud.gd",
	"res://scenes/world/day_night_tint.gd",
	"res://scripts/apuntes/apuntes_keeper.gd",
	"res://scripts/ui/map_keeper.gd",
]
## A menu's answer to a finger is heard at once.
const AT_ONCE: Array[String] = ["res://scripts/audio/menu_sounds.gd"]

var on: bool = false
var _tellers: Array[Node] = []
var _odd: bool = false
# How long the picture before this one was.
var _before_s: float = 0.0


static func knows(node: Node) -> bool:
	var script := node.get_script() as Script
	if script == null:
		return false
	var path: String = script.resource_path
	return TELLERS.has(path) or path.begins_with(SOUNDS) and not AT_ONCE.has(path) and node.has_method(&"_process")


## `node` is ready: one more to look after.
func take(node: Node) -> void:
	if _tellers.has(node):
		return
	# Beside those of its own kind: a processor does the same thing forty times over faster than forty things in turn.
	var beside: int = _tellers.rfind_custom(func(other: Node) -> bool: return other.get_script() == node.get_script())
	if beside < 0:
		_tellers.append(node)
	else:
		_tellers.insert(beside + 1, node)
	node.tree_exited.connect(_forget.bind(node))
	if on:
		node.set_process(false)


func _forget(node: Node) -> void:
	node.tree_exited.disconnect(_forget)
	node.set_process(true)
	_tellers.erase(node)


func count() -> int:
	return _tellers.size()


## One picture of `delta` seconds; `spare` whether the phone is to be spared.
func picture(delta: float, spare: bool) -> void:
	if spare != on:
		on = spare
		_before_s = 0.0
		for node: Node in _tellers:
			node.set_process(not on)
	if not on:
		return
	_odd = not _odd
	var both_s: float = delta + _before_s
	_before_s = delta
	# One of them may free another as it goes.
	for index: int in range(1 if _odd else 0, _tellers.size(), 2):
		if index >= _tellers.size():
			return
		var node: Node = _tellers[index]
		if node.can_process():
			node.call(&"_process", both_s)
