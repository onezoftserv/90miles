class_name PlungeWatch
extends RefCounted
## cuando-toca-el-agua: who is on the way into the water and has not reached it yet. A listener reads from the state
## that somebody goes in (`expect`), a third of a second before their figure is through the air: it hears of them again
## here (`landed`) as this peer's own drawing of them goes through the water (BodyWater.plunged), or `late_s` after when
## that shows no fall: a figure that was put somewhere else, or none at all. Each fall is told once, and whoever is let
## out of it again (`forget`) never.

# By body (its instance id): the seconds since they went, and who went through the water since the last look, for on a
# long frame the drawing may be there before the listener has read the state.
var _falling: Dictionary[int, float] = {}
var _through: Dictionary[int, bool] = {}


## Listens to the drawing of `body` from now on (nobody: does nothing). Asked every frame, for a body can come late.
func follow(body: PlayerBody) -> void:
	var water: BodyWater = BodyWater.of(body)
	if water != null and not water.plunged.is_connected(_on_plunged):
		water.plunged.connect(_on_plunged.bind(body.get_instance_id()))


## `body` goes into the water now.
func expect(body: PlayerBody) -> void:
	if is_instance_valid(body):
		_falling[body.get_instance_id()] = 0.0


## It does not after all: it is out again, or has a sound of its own.
func forget(body: PlayerBody) -> void:
	if is_instance_valid(body):
		_falling.erase(body.get_instance_id())


func clear() -> void:
	_falling.clear()
	_through.clear()


## Whoever reached the water in the last `delta` seconds, each once.
func landed(delta: float, late_s: float) -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for key: int in _falling.keys():
		_falling[key] += delta
		if not _through.has(key) and _falling[key] < late_s:
			continue
		_falling.erase(key)
		var body := instance_from_id(key) as PlayerBody
		if is_instance_valid(body):
			found.append(body)
	_through.clear()
	return found


func _on_plunged(_at: Vector2, _hard: bool, key: int) -> void:
	_through[key] = true
