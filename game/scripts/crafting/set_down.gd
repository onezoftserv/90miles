class_name SetDown
extends RefCounted
## suelta-algo (crafting-inventory "Setting a stack down"): the rules of laying the stack in one's hand on
## the ground, so a bag with no room can make some. Pure and static: the HUD runs `check` on the state its
## peer sees and the host runs it again before it lays anything (`CoopSession.set_down_for`).
## bota-algo: from a deck at sea the stack goes over the side and floats there a while (crossing "What the sea
## takes"); there is no ground, so what never leaves a falling rider's hand stays (a sealed bundle, the knife).

## Why a stack would not be set down, or OK.
enum Reason {
	OK,
	EMPTY,
	DOWN,
	AT_SEA,
	KEEPSAKE,
	WORN,
	DEEP,
}

## The refusal line (HudText.refusals) of each reason; EMPTY says nothing.
const REFUSAL_KEYS: Dictionary[Reason, StringName] = {
	Reason.DOWN: &"down",
	Reason.AT_SEA: &"at_sea",
	Reason.KEEPSAKE: &"drop_keepsake",
	Reason.WORN: &"drop_worn",
	Reason.DEEP: &"drop_deep",
}
## Where things lie round the player's feet, in the order they are tried: a second stack never hides the
## first. In pixels.
const SPOTS: PackedVector2Array = [Vector2(0.0, 2.0), Vector2(10.0, 2.0), Vector2(-10.0, 2.0), Vector2(0.0, 11.0), Vector2(10.0, 11.0), Vector2(-10.0, 11.0), Vector2(0.0, -8.0), Vector2(10.0, -8.0), Vector2(-10.0, -8.0)]
const APART_PX: float = 7.0


## de-la-mano-al-sitio: SPOTS in the order they are tried by a player who faces `way`: those on that side first, for the
## thing goes down from the hand there. Beyond one who faces away it is drawn behind them, so there beside their back first,
## where it shows.
static func spots(way: Vector2i) -> PackedVector2Array:
	var first := PackedVector2Array()
	var hidden := PackedVector2Array()
	var rest := PackedVector2Array()
	for spot: Vector2 in SPOTS:
		if way == Vector2i.DOWN or spot.dot(Vector2(way)) <= 0.0:
			rest.append(spot)
		elif way == Vector2i.UP and spot.x == 0.0:
			hidden.append(spot)
		else:
			first.append(spot)
	first.append_array(hidden)
	first.append_array(rest)
	return first


## Why `player` may not set down what slot `slot` holds now, or OK. `departed`: they ride a crossing, or wait on
## the next shore.
static func check(player: PlayerBody, slot: int, departed: bool) -> Reason:
	if player == null or player.meters.dead or player.meters.downed or player.meters.last_stand or player.captive or player.left_island:
		return Reason.DOWN
	var item := ItemUser.item_at(player, slot)
	if departed and (item == null or item.kept_overboard or player.aboard_of() == null):
		return Reason.AT_SEA
	if item == null:
		return Reason.EMPTY
	if item is KeepsakeData or item.tags.has(DataEnums.ItemTag.KEEPSAKE):
		return Reason.KEEPSAKE
	if player.inventory.slots[slot].worn:
		return Reason.WORN
	if not departed and player.terrain != null and player.terrain.terrain_at(player.cell()) == DataEnums.Terrain.DEEP:
		return Reason.DEEP
	return Reason.OK


static func refusal_line(reason: Reason, words: HudText, locale: String = Habla.locale) -> String:
	return words.refusal(REFUSAL_KEYS[reason], locale) if REFUSAL_KEYS.has(reason) else ""


## The spot beside `player` for one more thing, in their parent's coordinates: the first of SPOTS on the
## same kind of ground with none of `lying` near it, those on the side they face (`way`) first, else their own feet.
static func spot_for(player: PlayerBody, lying: Array[Vector2], way: Vector2i = Vector2i.DOWN) -> Vector2:
	var own: DataEnums.Terrain = player.terrain.terrain_at(player.cell())
	for offset: Vector2 in spots(way):
		var at: Vector2 = player.position + offset
		if player.terrain.terrain_at(SitePlacer.cell_at(at)) != own:
			continue
		var free: bool = true
		for other: Vector2 in lying:
			free = free and other.distance_to(at) >= APART_PX
		if free:
			return at
	return player.position
