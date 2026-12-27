class_name ThiefFly
extends TakeFly
## bicho-que-se-ve-venir (art-pass "A theft is seen"): what a creature takes off a player goes from their hands to
## it, in the flight that things have (TakeFly), whole all the way: no hand closes on it. Drawing only.

## It is snatched: quicker than what is handed over, for the thief is already running.
const SNATCH_S: float = 0.25
## And low: thrown as high as a gift it would go over the face of the one robbed.
const SNATCH_HOP_PX: float = 3.0

var _from_body: PlayerBody = null


## `thief` took off `body` what `icon` shows.
static func off(body: PlayerBody, thief: Creature, icon: Texture2D) -> ThiefFly:
	var fly := ThiefFly.new()
	fly._from_body = body
	fly.target = thief
	fly.texture = icon
	fly.life_s = SNATCH_S
	fly.hop_px = SNATCH_HOP_PX
	return fly


func _ready() -> void:
	from = hands_of(_from_body)
	global_position = from


func step(delta: float) -> void:
	super(delta)
	scale = Vector2.ONE


## Where the hands of `body` are drawn.
static func hands_of(body: PlayerBody) -> Vector2:
	var look := body.get_node_or_null(^"Look") as PlayerLook
	return body.global_position + body.drawn_off + HANDS + Vector2(0.0, look.hands_drop() if look != null else 0.0)


func _hands() -> Vector2:
	var carried := target.get_node_or_null(NodePath(CarriedLook.NODE_NAME)) as CarriedLook
	return carried.middle() if carried != null else target.global_position
