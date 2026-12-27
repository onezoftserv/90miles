class_name Pelea
extends RefCounted
## la-pelea: a player's melee hit with what they have in hand (creatures-ai "Struck",
## player-movement "The attack button"). Pure rules both the host and the tests ask, and the host's
## one swing: it picks the nearest creature that can be struck within the weapon's reach, takes its
## health, wears the weapon, costs energy and makes noise. Nothing here is sent: the session asks
## for the swing by RPC and shows it to every peer. golpe-al-momento: a client asks the same rules whether
## its own player can swing, to show it on the frame of the press; the host still does all of the harm.
##
## Borrowed (design.md): Don't Starve Together's attack period, reach and "the struck one turns on
## you and calls its kind"; Brogue CE's sneak hit (more damage on one that sleeps or has not seen
## you, most with a short blade).

## What one swing did.
enum Outcome {
	## It could not swing: still recovering from the last one, or nobody to swing.
	REFUSED,
	## It swung at the air (nothing that can be struck within reach).
	MISSED,
	## It landed and the creature lives.
	HIT,
	## It landed and the creature died.
	KILLED,
}

## bicho-que-se-ve-venir (player-movement "The attack button"): a swing that found nobody at the press, until its
## stroke is drawn across. Then it looks once more, for what has come into the blade meanwhile (a dog in the air).
class Open:
	extends RefCounted

	var body: PlayerBody = null
	var weapon: ItemData = null
	var left_s: float = 0.0


## Pixels between two places tried for a thrown weapon to land.
const LANDING_STEP_PX: float = 8.0
## golpe-al-momento: how much sooner than the last swing's end one from another house may come, because an
## uneven line brings two presses closer together than they were made. The next one waits that much longer.
const LINE_SLACK_S: float = 0.15

var tuning: PeleaTuning = PeleaTuning.standard()
## Body instance id -> the clock reading before which it cannot swing again.
var _ready_at: Dictionary[int, float] = {}
# The swings that found nobody and have still to look again: one a body at most.
var _open: Array[Open] = []
## Host: the creature the last swing struck (null on a miss) and the damage it took.
var last_target: Creature = null
var last_damage: float = 0.0


## The weapon `body` swings: the item in hand if it is a weapon, else null (a bare hand).
static func weapon_of(body: Node) -> ItemData:
	var item := ToolVerbs.held_item(body)
	if item == null or item.weapon_damage <= 0.0:
		return null
	return item


## la-pelota: whether a hit with `weapon` leaves the hand (it lands on the ground by what it hit).
static func is_thrown(weapon: ItemData) -> bool:
	return weapon != null and weapon.weapon_class == ItemData.WeaponClass.THROWN and weapon.throw_mode == ItemData.ThrowMode.LANDS


## la-pelota: where a weapon thrown from `from` at a creature at `to` comes to rest (island
## coordinates): the first ground a player can stand on, from the creature back towards the thrower,
## so a ball thrown over deep water is never lost. Vector2.INF with none on the way.
static func landing_spot(terrain: TerrainQuery, from: Vector2, to: Vector2) -> Vector2:
	if terrain == null:
		return Vector2.INF
	var steps: int = maxi(ceili(from.distance_to(to) / LANDING_STEP_PX), 1)
	for step: int in steps + 1:
		var at: Vector2 = to.lerp(from, float(step) / float(steps))
		if IslandLayout.WALKABLE.has(terrain.terrain_at(Vector2i((at / CreatureNav.TILE).floor()))):
			return at
	return Vector2.INF


## Reach in pixels, centre to centre, of a swing with `weapon` (null: a bare hand).
func reach_px(weapon: ItemData) -> float:
	var tiles: float = tuning.fist_reach_tiles if weapon == null else maxf(weapon.weapon_reach_tiles, tuning.fist_reach_tiles)
	return (tiles + tuning.reach_slack_tiles) * CreatureNav.TILE


## Seconds between two swings with `weapon`.
func period_for(weapon: ItemData) -> float:
	return tuning.period_for(ItemData.WeaponClass.NONE if weapon == null else weapon.weapon_class)


## Whether `creature` can be struck now: it has a body with health, is alive, and is not a person
## (the guard and the squad are never fought: you run, hide or give up).
static func can_strike(creature: Creature) -> bool:
	if creature == null or not is_instance_valid(creature) or creature.is_queued_for_deletion() or creature.data == null:
		return false
	if creature.data.category == CreatureData.Category.HUMAN or creature.data.health <= 0:
		return false
	return creature.health_left > 0.0


## Whether `creature` has not noticed anyone: asleep, tangled, or after nobody and not winding up.
static func is_unaware(creature: Creature) -> bool:
	if creature.asleep or creature.tangled_s > 0.0 or creature.tangled:
		return true
	if creature.brain == null:
		return true
	return not creature.brain.is_after_someone() and creature.windup <= 0.0


## The damage `body`'s swing with `weapon` does to `creature`.
func damage_for(body: Node, weapon: ItemData, creature: Creature) -> float:
	return hit_of(body, weapon, creature != null and is_unaware(creature), tuning)


## The damage of one hit with `weapon` (null: a bare hand) by `body`, on a creature that is `unaware`
## or not. sin-que-te-vea: the item card tells these two numbers.
static func hit_of(body: Node, weapon: ItemData, unaware: bool, by: PeleaTuning) -> float:
	var base: float = by.fist_damage if weapon == null else weapon.weapon_damage
	base *= thrown_factor(body) if is_thrown(weapon) else melee_factor(body)
	if unaware:
		var quick: bool = weapon != null and by.quick_blade_ids.has(weapon.id)
		base *= by.quick_blade_sneak_mult if quick else by.sneak_mult
	return base


## The background's MELEE_DAMAGE factor of `body` (1 with none).
static func melee_factor(body: Node) -> float:
	return _background_factor(body, ModifierData.Stat.MELEE_DAMAGE)


## The background's THROWN_DAMAGE factor of `body` (1 with none).
static func thrown_factor(body: Node) -> float:
	return _background_factor(body, ModifierData.Stat.THROWN_DAMAGE)


## oficio-cierto: the background's NOISE_RADIUS factor of `body` (1 with none): how far the noise of
## their swings and blows carries (the Ex-militar's, half as far); cada-oficio-cumple: and how much their
## steps stir an animal (Stir) and how far a lock they force is heard (DominoKeeper).
static func noise_factor(body: Node) -> float:
	return _background_factor(body, ModifierData.Stat.NOISE_RADIUS)


static func _background_factor(body: Node, stat: ModifierData.Stat) -> float:
	var player := body as PlayerBody
	var oficio := Oficio.of(player)
	if oficio == null:
		return 1.0
	var data := oficio.background()
	if data == null:
		return 1.0
	var factor: float = data.factor(stat)
	return factor if factor > 0.0 else 1.0


## The nearest creature of `candidates` `body` can strike with `weapon` from where it stands, or null.
func target_for(body: Node2D, weapon: ItemData, candidates: Array[Node]) -> Creature:
	var reach: float = reach_px(weapon)
	var best: Creature = null
	var best_px: float = INF
	for node: Node in candidates:
		var creature := node as Creature
		if not can_strike(creature):
			continue
		var distance_px: float = creature.global_position.distance_to(body.global_position)
		if distance_px <= reach and distance_px < best_px:
			best = creature
			best_px = distance_px
	return best


## Seconds before `body` may swing again at clock reading `now_s` (0 when it may).
func wait_left(body: Node, now_s: float) -> float:
	return maxf(float(_ready_at.get(body.get_instance_id(), -INF)) - now_s, 0.0)


## Starts the wait `weapon` asks for before `body`'s next swing, for a swing at clock reading `now_s`.
func begin(body: Node, weapon: ItemData, now_s: float) -> void:
	_ready_at[body.get_instance_id()] = now_s + wait_left(body, now_s) + period_for(weapon)


## Host: `body` swings at clock reading `now_s` among `candidates`. Returns what happened; the
## struck creature (if any) is in `last_target` and the damage in `last_damage`. It may come `slack_s`
## too soon.
func swing(body: PlayerBody, candidates: Array[Node], now_s: float, slack_s: float = 0.0) -> Outcome:
	last_target = null
	last_damage = 0.0
	if body == null or body.meters.dead or wait_left(body, now_s) > slack_s:
		return Outcome.REFUSED
	var weapon := weapon_of(body)
	_close(body)
	begin(body, weapon, now_s)
	body.meters.add(DataEnums.Meter.ENERGY, -tuning.energy_per_swing)
	var events := WorldEvents.of(body)
	var target := target_for(body, weapon, candidates)
	if target == null:
		if events != null:
			events.make_noise(body.global_position, tuning.swing_noise_tiles * noise_factor(body), &"swing")
		keep_open(body, weapon)
		return Outcome.MISSED
	return _strike(body, weapon, target)


## The swing of `body` with `weapon` found nobody: it looks again as its stroke crosses.
func keep_open(body: PlayerBody, weapon: ItemData) -> void:
	_close(body)
	var open := Open.new()
	open.body = body
	open.weapon = weapon
	open.left_s = SwingArc.stroke_at_s()
	_open.append(open)


## `delta` seconds pass: the open swings whose stroke crosses now. Each is given once, and is open no more.
func crossing(delta: float) -> Array[Open]:
	var due: Array[Open] = []
	for open: Open in _open:
		open.left_s -= delta
		if open.left_s <= 0.0:
			due.append(open)
	if not due.is_empty():
		_open = _open.filter(func(open: Open) -> bool: return not due.has(open))
	return due


## Host: the second look of a swing of `body` with `weapon` that found nobody. What it finds now it strikes as at
## the press; the energy, the noise of the swing and the wait for the next were the press's.
func look_again(body: PlayerBody, weapon: ItemData, candidates: Array[Node]) -> Outcome:
	last_target = null
	last_damage = 0.0
	if weapon_of(body) != weapon:
		return Outcome.MISSED
	var target := target_for(body, weapon, candidates)
	return _strike(body, weapon, target) if target != null else Outcome.MISSED


func _close(body: PlayerBody) -> void:
	_open = _open.filter(func(open: Open) -> bool: return is_instance_valid(open.body) and open.body != body)


# The blow itself: `body` strikes `target` with `weapon`.
func _strike(body: PlayerBody, weapon: ItemData, target: Creature) -> Outcome:
	var events := WorldEvents.of(body)
	last_target = target
	last_damage = damage_for(body, weapon, target)
	if events != null:
		events.make_noise(target.global_position, tuning.hit_noise_tiles * noise_factor(body), &"fight")
	var killed: bool = target.struck(last_damage, body)
	# lo-armado-cumple: after the blow, so what it struck still sees the blade that a last use breaks.
	if weapon != null:
		_wear(body, weapon)
	if not killed:
		wound(weapon, target)
	return Outcome.KILLED if killed else Outcome.HIT


## la-herida (creatures-ai "A cut bleeds"): the hit effects of `weapon` that land on `creature`,
## which a blow of it struck and left alive: each APPLY_STATUS whose status bleeds a creature (the
## tuning's `creature_drain_per_s`) cuts it for the effect's time at that rate. Any other hit effect is
## a player's and does nothing here; `chance` and `conditions` are not read (no weapon has either).
func wound(weapon: ItemData, creature: Creature) -> void:
	if weapon == null or creature == null or not is_instance_valid(creature):
		return
	for effect: EffectData in weapon.hit_effects:
		if effect == null or effect.kind != EffectData.Kind.APPLY_STATUS or effect.duration_s <= 0.0:
			continue
		var per_s: float = float(tuning.creature_drain_per_s.get(effect.status, 0.0))
		if per_s > 0.0:
			creature.cut(effect.duration_s, per_s)


# `weapon`, still in hand, loses the tuning's uses for a landed hit.
func _wear(body: PlayerBody, weapon: ItemData) -> void:
	var slot: int = ToolVerbs.held_slot(body)
	if slot == ToolVerbs.NO_SLOT:
		return
	var item_id: StringName = body.inventory.slots[slot].item_id
	var item := body.inventory.item_for(item_id)
	if item == null or item.id != weapon.id or item.durability <= 0:
		return
	for i: int in tuning.wear_per_hit:
		if body.inventory.slots[slot].item_id != item_id:
			break
		body.inventory.spend_use(slot)
