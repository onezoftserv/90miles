class_name Puntos
extends RefCounted
## los-puntos (endings-progression "Experiencia points"): every run banks one point per island it
## reached (the sandbar counts; at most 12 banked), and the points buy ranks of small boosts on the
## Recuerdos page that last for good: seconds when you go down, thirst that bites less, a thing to
## set out with. A rank can be given back for its points at any time between runs (Don't Starve
## Together's free re-spend). The table is puntos_tuning.tres.
## The owning peer sends its ranks with the rest of what its profile carries
## (`CoopSession.ask_carried`); the host keeps known boosts only, each at most its top rank
## (`checked`), and `apply`s them once. The same with exactly one player offline.

const TUNING_PATH: String = "res://resources/puntos_tuning.tres"
## A boost's rank in the bring message: "<boost id>:<rank>".
const RANK_MARK: String = ":"

static var _tuning: PuntosTuning = null


static func tuning() -> PuntosTuning:
	if _tuning == null:
		_tuning = load(TUNING_PATH) as PuntosTuning
	return _tuning


## al-despertar: the least that the boosts one can buy leave of the Sed's pace. Which ones a player carries is the
## host's to know, so what is worked out on another peer goes by this.
static func least_thirst_factor() -> float:
	var least: float = 1.0
	for boost: StringName in tuning().thirst_factor:
		least *= minf(pow(tuning().thirst_factor[boost], tuning().max_rank.get(boost, 0)), 1.0)
	return least


## A run that reached `islands_reached` islands banks its points in `perfil` (not saved), but for the `paid` it
## banked already (irse-tambien-cuenta). Returns the points it earned (what the bank had room for).
static func earn(perfil: Perfil, islands_reached: int, paid: int = 0) -> int:
	var t := tuning()
	if perfil == null or t == null:
		return 0
	var room: int = maxi(t.max_banked - perfil.puntos, 0)
	var earned: int = mini(maxi(maxi(islands_reached, 0) * t.points_per_island - paid, 0), room)
	perfil.puntos += earned
	return earned


## The rank `perfil` owns of `boost`.
static func rank(perfil: Perfil, boost: StringName) -> int:
	return perfil.boost_ranks.get(String(boost), 0) if perfil != null else 0


## Whether `perfil` can buy one more rank of `boost` now.
static func can_buy(perfil: Perfil, boost: StringName) -> bool:
	var t := tuning()
	if perfil == null or t == null or not t.boosts.has(boost):
		return false
	return rank(perfil, boost) < t.max_rank.get(boost, 0) and perfil.puntos >= t.cost.get(boost, 0)


## lo-ganado: whether `perfil` has a rank left to buy of any boost, whatever it has banked.
static func left_to_buy(perfil: Perfil) -> bool:
	var t := tuning()
	if perfil == null or t == null:
		return false
	for boost: StringName in t.boosts:
		if rank(perfil, boost) < t.max_rank.get(boost, 0):
			return true
	return false


## cada-cosa-su-nombre: what the cheapest thing `perfil` has left to buy costs, a boost or something for the raft;
## 0 with nothing left.
static func cheapest(perfil: Perfil) -> int:
	var t := tuning()
	var least: int = RaftShop.cheapest(perfil)
	if perfil == null or t == null:
		return least
	for boost: StringName in t.boosts:
		var price: int = t.cost.get(boost, 0)
		if rank(perfil, boost) < t.max_rank.get(boost, 0) and (least == 0 or price < least):
			least = price
	return least


## la-balsa-con-nombre: whether `perfil`'s points still buy anything: a boost, or after them something for the raft.
static func anything_left(perfil: Perfil) -> bool:
	return left_to_buy(perfil) or RaftShop.left_to_buy(perfil)


## siempre-a-la-vista: whether what `perfil` has banked buys a boost now, or the raft's page has just opened.
static func can_spend(perfil: Perfil) -> bool:
	return tuning() != null and (tuning().boosts.any(func(boost: StringName) -> bool: return can_buy(perfil, boost)) or RaftShop.can_start(perfil))


## Buys one rank of `boost` and saves. False, changing nothing, when it cannot.
static func buy(perfil: Perfil, boost: StringName) -> bool:
	if perfil != null:
		perfil.refresh()
	if not can_buy(perfil, boost):
		return false
	perfil.puntos -= tuning().cost[boost]
	perfil.boost_ranks[String(boost)] = rank(perfil, boost) + 1
	perfil.save()
	return true


## Gives back one rank of `boost` for its points and saves (the bank may pass its cap this way).
## False when none is owned.
static func refund(perfil: Perfil, boost: StringName) -> bool:
	if perfil != null:
		perfil.refresh()
	if rank(perfil, boost) <= 0 or not tuning().cost.has(boost):
		return false
	RaftShop.stay_open(perfil)
	perfil.puntos += tuning().cost[boost]
	perfil.boost_ranks[String(boost)] = rank(perfil, boost) - 1
	if perfil.boost_ranks[String(boost)] <= 0:
		perfil.boost_ranks.erase(String(boost))
	perfil.save()
	return true


## The ranks `perfil` owns as the bring message carries them, in table order.
static func to_list(perfil: Perfil) -> PackedStringArray:
	var out := PackedStringArray()
	var t := tuning()
	if perfil == null or t == null:
		return out
	for boost: StringName in t.boosts:
		if rank(perfil, boost) > 0:
			out.append("%s%s%d" % [boost, RANK_MARK, rank(perfil, boost)])
	return out


## `list` as the host accepts it: known boosts only, once each, every rank 1..its top.
static func checked(list: PackedStringArray) -> Dictionary[StringName, int]:
	var kept: Dictionary[StringName, int] = {}
	var t := tuning()
	if t == null:
		return kept
	for entry: String in list.slice(0, t.boosts.size()):
		var parts: PackedStringArray = entry.split(RANK_MARK)
		if parts.size() != 2 or not parts[1].is_valid_int():
			continue
		var boost := StringName(parts[0])
		var ranks: int = parts[1].to_int()
		if t.boosts.has(boost) and not kept.has(boost) and ranks >= 1 and ranks <= t.max_rank.get(boost, 0):
			kept[boost] = ranks
	return kept


## Host: puts `ranks` on `body` once a run: downed seconds, the thirst factor and the start items.
static func apply(body: PlayerBody, ranks: Dictionary[StringName, int]) -> void:
	var t := tuning()
	if body == null or body.meters == null or t == null or body.boosts_applied:
		return
	body.boosts_applied = true
	for boost: StringName in ranks:
		var count: int = ranks[boost]
		if t.downed_s.has(boost):
			body.boost_downed_s += t.downed_s[boost] * count
		if t.thirst_factor.has(boost):
			body.meters.thirst_boost_factor *= pow(t.thirst_factor[boost], count)
		if t.start_item.has(boost) and body.inventory != null:
			body.inventory.add(t.start_item[boost], count)
	Experiencia.apply_to(body)
