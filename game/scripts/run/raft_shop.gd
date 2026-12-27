class_name RaftShop
extends RefCounted
## la-balsa-con-nombre (endings-progression "A name for the raft"): once every boost is bought, Experiencia points
## buy names for the raft and things to fly from its pole (LaBalsa.wares), on the Recuerdos page. What is bought is
## kept for good and one of each is on at a time. Each player spends their own; the same alone and offline.

## The lifetime count that says the page was open when a boost was given back.
const OPENED: String = "raft_page_open"


## Whether `perfil`'s page sells: with every boost bought, so a point never has to choose between a joke and a
## rope; and from then on, whatever is given back.
static func is_open(perfil: Perfil) -> bool:
	return perfil != null and (not perfil.raft_wares.is_empty() or perfil.count_of(OPENED) > 0 or not Puntos.left_to_buy(perfil))


## A boost is about to be given back (not saved): a page that is open stays so.
static func stay_open(perfil: Perfil) -> void:
	if is_open(perfil) and perfil.count_of(OPENED) == 0:
		perfil.add_count(OPENED)


static func owns(perfil: Perfil, id: StringName) -> bool:
	return perfil != null and perfil.raft_wares.has(String(id))


## Whether `id` is on: the name painted, or the thing that flies.
static func is_on(perfil: Perfil, id: StringName) -> bool:
	return owns(perfil, id) and (perfil.raft_name == String(id) or perfil.raft_flag == String(id))


static func can_buy(perfil: Perfil, id: StringName) -> bool:
	var wanted := LaBalsa.ware(id)
	return wanted != null and is_open(perfil) and not owns(perfil, id) and perfil.puntos >= wanted.cost


## Whether the page sells `perfil` something it does not have, whatever it has banked.
static func left_to_buy(perfil: Perfil) -> bool:
	return is_open(perfil) and LaBalsa.wares().all().any(func(entry: RaftWare) -> bool: return not owns(perfil, entry.id))


## cada-cosa-su-nombre: what the cheapest thing the page still sells `perfil` costs; 0 when it sells nothing.
static func cheapest(perfil: Perfil) -> int:
	var least: int = 0
	if is_open(perfil):
		for entry: RaftWare in LaBalsa.wares().all():
			if not owns(perfil, entry.id) and (least == 0 or entry.cost < least):
				least = entry.cost
	return least


## Whether the page has just opened for `perfil`: it sells, and nothing was bought there yet.
static func can_start(perfil: Perfil) -> bool:
	return is_open(perfil) and perfil.raft_wares.is_empty()


## cada-cosa-su-nombre: a name `perfil` does not have and can pay for now, another each run; "" for none.
static func name_in_reach(perfil: Perfil) -> String:
	var ware: RaftWare = next_name(perfil)
	return ware.name_es if ware != null else ""


## a-las-claras: that name with all that is known of it; null for none.
static func next_name(perfil: Perfil) -> RaftWare:
	var open: Array[RaftWare] = LaBalsa.wares().names.filter(func(entry: RaftWare) -> bool: return can_buy(perfil, entry.id))
	return open[perfil.runs % open.size()] if not open.is_empty() else null


## The page's press on `id`: buys it and puts it on; one already bought goes on, or comes off when it was on.
## Saves. False, changing nothing, when it cannot be paid.
static func press(perfil: Perfil, id: StringName) -> bool:
	if perfil == null or LaBalsa.ware(id) == null:
		return false
	perfil.refresh()
	var was_on: bool = is_on(perfil, id)
	if not owns(perfil, id):
		if not can_buy(perfil, id):
			return false
		perfil.puntos -= LaBalsa.ware(id).cost
		perfil.raft_wares.append(String(id))
	if LaBalsa.ware(id).is_name():
		perfil.raft_name = "" if was_on else String(id)
	else:
		perfil.raft_flag = "" if was_on else String(id)
	perfil.save()
	return true


## The id of the thing `perfil` flies, "" for none.
static func flown_by(perfil: Perfil) -> String:
	return perfil.raft_flag if perfil != null and owns(perfil, StringName(perfil.raft_flag)) and LaBalsa.flag_ware(StringName(perfil.raft_flag)) != null else ""


## The id of the name `perfil` has on, "" for none.
static func painted_by(perfil: Perfil) -> String:
	return perfil.raft_name if perfil != null and owns(perfil, StringName(perfil.raft_name)) and LaBalsa.name_ware(StringName(perfil.raft_name)) != null else ""
