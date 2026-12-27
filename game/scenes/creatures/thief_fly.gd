class_name ThiefFly
extends TakeFly
## bicho-que-se-ve-venir (art-pass "A theft is seen"): what a creature takes off a player goes from their hands to
## it, in the flight that things have (TakeFly), whole all the way: no hand closes on it. cada-golpe-a-su-tiempo: a
## thief that steals beside its nest is home before it has what it took, which goes in after it, where the thief was
## last. Drawing only.

## It is snatched: quicker than what is handed over, for the thief is already running.
const SNATCH_S: float = 0.25
## And low: thrown as high as a gift it would go over the face of the one robbed.
const SNATCH_HOP_PX: float = 3.0
## cada-golpe-a-su-tiempo: what follows a thief home is seen this long in the mouth of the nest, half in.
const GOES_IN_S: float = 0.08

# Where the thief holds it, or was last (global pixels); whether it is home and gone; and where it was killed, if it was
# (INF: it was not).
var _end: Vector2 = Vector2.ZERO
var _is_home: bool = false
var _killed_at: Vector2 = Vector2.INF


## `thief` took off `body` what `icon` shows.
static func off(body: PlayerBody, thief: Creature, icon: Texture2D) -> ThiefFly:
	var fly := ThiefFly.new()
	fly.from = hands_of(body)
	fly.target = thief
	fly.texture = icon
	fly.life_s = SNATCH_S
	fly.hop_px = SNATCH_HOP_PX
	fly._hands()
	thief.tree_exiting.connect(fly._on_thief_leaving.bind(thief))
	return fly


func _ready() -> void:
	global_position = from


func step(delta: float) -> void:
	super(delta)
	scale = Vector2.ONE * (END_SCALE if _is_home and _age_s >= flight_s() else 1.0)


## Where the hands of `body` are drawn.
static func hands_of(body: PlayerBody) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook
	return body.global_position + body.drawn_off + HANDS + Vector2(0.0, look.hands_drop() if look != null else 0.0)


# One that is killed lets go of it: it lies on the ground from the blow on (WorldItem), and is never in both places.
func _is_over() -> bool:
	if _killed_at.is_finite():
		return SwingArc.until_blow(self, _killed_at) <= 0.0
	return _age_s >= flight_s() + (GOES_IN_S if _is_home else 0.0)


func _on_thief_leaving(thief: Creature) -> void:
	_is_home = not thief.slain
	if _is_home:
		_end = thief.global_position
	else:
		_killed_at = thief.global_position


func _hands() -> Vector2:
	if is_instance_valid(target) and target.is_inside_tree():
		var carried := target.get_node_or_null(NodePath(CarriedLook.NODE_NAME)) as CarriedLook
		_end = carried.middle() if carried != null else target.global_position
	return _end
