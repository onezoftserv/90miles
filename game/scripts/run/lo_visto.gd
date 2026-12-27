class_name LoVisto
extends RefCounted
## lo-visto (endings-progression "What has been seen"): what this install's player has seen of the journey
## and what is left: every cay a run can stop at, each variant apart, and every way off one. It reads the
## journey, the chains, the islands and the routes, so a new cay or a new way off is on the page with no
## script change. The secret cay is on none of them and is never named nor counted. quien-es-quien: and everybody
## a run may meet, who they are once met and where to look for them before.
## The page (LoVistoPage), the run summary's prizes and the closest goal read it. The same with exactly one
## player offline; in co-op each peer reads its own profile.

## A cay's place in the profile's counts: "<island or chain id>" or "<id>.<variant id>" (Perfil.ISLE_COUNT).
const VARIANT_MARK: String = "."

const NOT_SEEN_AT: String = "Queda por la milla %s."
const NOT_SEEN_FORK: String = "Queda por la milla %s. Escógelo donde el camino se parte en dos."
## The same cay stands there in another way.
const OTHER_FACE: String = "Donde viste %s hay veces que encuentras otra cosa."
const WAY_FROM: String = "En %s hay otra manera de salir."
## lo-que-te-falta: the same from a cay where it stands in some runs only.
const WAY_FROM_SOMETIMES: String = "En %s hay veces que aparece otra manera de salir."
const WAY_FROM_UNSEEN: String = "Se sale así de un cayo que falta en esta lista, por la milla %s."
const OR: String = "%s o la %s"
## la-ultima-lectura: the name of a cay the arrow already sent this player to by that name, when it had another face.
const OTHER_ONE: String = "%s (el otro)"
const ISLE_TIMES: String = "Pasaste por ahí %d veces."
const ISLE_ONCE: String = "Pasaste por ahí una vez."
const WAY_TIMES: String = "Saliste así %d veces."
const WAY_ONCE: String = "Saliste así una vez."
## quien-es-quien: where somebody not met yet may be, and the runs they were met in and landed in.
## falta-en-la-lista: "missing from this list", for the profile counts a run once it is over, and in one put away for
## another day the player has met people and seen cays that are not here yet. And the landings are the party's, met or
## not, alive or not, so they are said as that person's.
const PERSON_AT: String = "En %s, por la milla %d, puede haber alguien que falta en esta lista."
const PERSON_UNSEEN: String = "En un cayo que falta en esta lista, por la milla %d, puede haber alguien que falta también."
const MET_TIMES: String = "Se han visto en %d travesías."
const MET_ONCE: String = "Se han visto en una travesía."
const LANDED_TIMES: String = "Ya ha llegado a la Florida %d veces."
const LANDED_ONCE: String = "Ya llegó a la Florida una vez."


## Every cay of the journey, in the order a run meets them, each variant after its standard.
static func isles(catalog: ContentCatalog = null) -> Array[Sight]:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var found: Array[Sight] = []
	if source == null:
		return found
	var stops: Dictionary[StringName, PackedInt32Array] = {}
	for index: int in range(1, Journey.island_count() + 1):
		for id: StringName in Journey.pool(index):
			var at: PackedInt32Array = stops.get(id, PackedInt32Array())
			at.append(index)
			stops[id] = at
	for id: StringName in stops:
		var entry: ContentData = _isle_entry(id, source)
		if entry == null:
			continue
		found.append(_isle(entry, null, stops[id]))
		for variant: ChainVariantData in entry.get(&"variants"):
			if variant != null and not variant.id.is_empty():
				found.append(_isle(entry, variant, stops[id]))
	return found


## Every way off a cay, by name (La Esperanza II is one, whoever mends it), in the order the journey offers
## them; the ones no cay's table lists go last.
static func ways(catalog: ContentCatalog = null) -> Array[Sight]:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var found: Array[Sight] = []
	if source == null:
		return found
	var by_name: Dictionary[String, Sight] = {}
	for isle: Sight in isles(source):
		var offered: Dictionary[StringName, bool] = _offered(isle, source)
		for id: StringName in offered:
			var way: Sight = _way(id, source, by_name, found)
			if way != null and not way.from.has(isle):
				way.from.append(isle)
			if way != null and offered[id] and not way.always_from.has(isle):
				way.always_from.append(isle)
	for id: StringName in source.list_ids(&"routes"):
		_way(id, source, by_name, found)
	return found


## How many times `sight` was seen (a cay) or used (a way off). A cay counted before the variants were is the
## standard one.
static func times(sight: Sight, perfil: Perfil) -> int:
	if perfil == null:
		return 0
	var total: int = 0
	for key: String in sight.keys:
		total += perfil.count_of(key)
	if sight.family >= 0 and sight.variant.is_empty():
		total += maxi(perfil.count_of(Perfil.FAMILY_COUNT % sight.family) - _isle_visits(sight, perfil), 0)
	return total


static func seen(sight: Sight, perfil: Perfil) -> bool:
	return times(sight, perfil) > 0


## x seen of y.
static func count(sights: Array[Sight], perfil: Perfil) -> Vector2i:
	return Vector2i(sights.filter(func(sight: Sight) -> bool: return seen(sight, perfil)).size(), sights.size())


## lo-que-te-falta: everybody a run may meet who remembers this player, by the count Conocidos keeps. Whoever waits
## on no cay (the captain, met by being caught) or only on the secret one is on it once met and not before, so no
## total sends a player after them. quien-es-quien: in the order the journey may bring them, those last.
static func people(perfil: Perfil, catalog: ContentCatalog = null) -> Array[Sight]:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var found: Array[Sight] = []
	if source == null:
		return found
	var all: Array[Sight] = isles(source)
	var routes: Array[Array] = []
	for isle: Sight in all:
		routes.append(_offered(isle, source).keys())
	var in_order: Array[StringName] = source.list_ids(Conocidos.CONTENT_TYPE)
	for id: StringName in in_order:
		var npc := source.get_entry(Conocidos.CONTENT_TYPE, id) as NpcData
		if npc == null or not npc.remembers_across_runs:
			continue
		var somebody := Sight.new()
		somebody.npc = id
		somebody.name = Habla.field(npc, "name")
		somebody.about = Habla.field(npc, "description")
		somebody.hint = Habla.field(npc, "unmet_hint")
		somebody.keys = PackedStringArray([Conocidos.COUNT_KEY % id])
		for i: int in all.size():
			var stop: int = _first_stop(npc, all[i], routes[i], source)
			if stop > 0:
				somebody.from.append(all[i])
				somebody.from_stops.append(stop)
		if seen(somebody, perfil) or npc.spawn_rules.any(func(rule: NpcSpawnRuleData) -> bool: return _on_the_way(rule, source)):
			found.append(somebody)
	found.sort_custom(func(a: Sight, b: Sight) -> bool:
		var stop_a: int = _earliest(a)
		var stop_b: int = _earliest(b)
		return stop_a < stop_b if stop_a != stop_b else in_order.find(a.npc) < in_order.find(b.npc))
	return found


## lo-que-te-falta: whether this player had stood on the cay `isle` before this run and it still has a face they
## have not seen, in this run either (`now`: what it has counted so far).
static func has_other_face(isle: StringName, perfil: Perfil, all: Array[Sight], now: Dictionary[String, int] = {}) -> bool:
	var faces: Array[Sight] = all.filter(func(sight: Sight) -> bool: return sight.isle == isle)
	return faces.any(func(sight: Sight) -> bool: return seen(sight, perfil)) and faces.any(func(sight: Sight) -> bool:
		return not seen(sight, perfil) and not now.has(sight.keys[0]))


## What the page says of `sight`: what it is and how many times, or where to look for it.
static func words(sight: Sight, perfil: Perfil, known: Array[Sight]) -> String:
	var often: int = times(sight, perfil)
	if often <= 0:
		return _where(sight, perfil, known)
	if not sight.npc.is_empty():
		return _met(often, perfil.count_of(Perfil.NPC_LANDED_COUNT % sight.npc))
	var is_way: bool = sight.family < 0
	if often == 1:
		return Habla.t(WAY_ONCE if is_way else ISLE_ONCE)
	return Habla.t(WAY_TIMES if is_way else ISLE_TIMES) % often


## The first mile a cay not seen yet may be at (0 for a way off).
static func first_mile(sight: Sight) -> int:
	return Journey.mile_at(sight.stops[0]) if not sight.stops.is_empty() else 0


## The count key of the island on `layout`, or "" for the secret cay.
static func key_of(layout: IslandLayoutData) -> String:
	if layout == null or layout.off_graph:
		return ""
	return _key(IslandSource.source_id(layout), ChainVariants.variant_id(layout))


## What a cay is called in the middle of a sentence: "el cayo del faro".
static func mid_sentence(text: String) -> String:
	return text.left(1).to_lower() + text.substr(1)


static func _where(sight: Sight, perfil: Perfil, known: Array[Sight]) -> String:
	if not sight.npc.is_empty():
		return " ".join(PackedStringArray([_person_at(sight, perfil), sight.hint])).strip_edges()
	if sight.family < 0:
		return " ".join(PackedStringArray([_way_from(sight, perfil), sight.hint])).strip_edges()
	for other: Sight in known:
		if other.isle == sight.isle and other != sight and seen(other, perfil):
			return Habla.t(OTHER_FACE) % mid_sentence(other.name)
	var miles: String = str(first_mile(sight))
	for i: int in range(1, sight.stops.size()):
		var next: String = str(Journey.mile_at(sight.stops[i]))
		miles = Habla.t(OR) % [miles, next] if i == sight.stops.size() - 1 else "%s, %s" % [miles, next]
	var fork: bool = Array(sight.stops).all(func(index: int) -> bool: return Journey.pool(index).size() > 1)
	return Habla.t(NOT_SEEN_FORK if fork else NOT_SEEN_AT) % miles


# The cay a way off not used leaves from: one the player knows where it always stands, else one they know, else the
# mile of the first; "" for one that no cay offers.
static func _way_from(way: Sight, perfil: Perfil) -> String:
	for sure: bool in [true, false]:
		for isle: Sight in way.always_from if sure else way.from:
			if seen(isle, perfil):
				return Habla.t(WAY_FROM if sure else WAY_FROM_SOMETIMES) % mid_sentence(isle.name)
	return Habla.t(WAY_FROM_UNSEEN) % Journey.mile_at(way.from[0].stops[0]) if not way.from.is_empty() else ""


# quien-es-quien: the runs somebody was met in, and those of this player that they landed in.
static func _met(often: int, landed: int) -> String:
	var said: String = Habla.t(MET_ONCE) if often == 1 else Habla.t(MET_TIMES) % often
	if landed <= 0:
		return said
	return said + " " + (Habla.t(LANDED_ONCE) if landed == 1 else Habla.t(LANDED_TIMES) % landed)


# Where somebody not met yet may be: the first of their cays that the player knows, else the mile of the first of
# all; "" for one who waits on no cay.
static func _person_at(sight: Sight, perfil: Perfil) -> String:
	for i: int in sight.from.size():
		if seen(sight.from[i], perfil):
			return Habla.t(PERSON_AT) % [mid_sentence(sight.from[i].name), Journey.mile_at(sight.from_stops[i])]
	return Habla.t(PERSON_UNSEEN) % Journey.mile_at(_earliest(sight)) if not sight.from.is_empty() else ""


# The first island number somebody may be met at; after every other for one who waits on no cay.
static func _earliest(sight: Sight) -> int:
	return Array(sight.from_stops).min() if not sight.from_stops.is_empty() else Journey.island_count() + 1


# The first island number at which `npc` may stand on the cay `isle`, which offers `offered`, 0 for none: the rules
# NpcKeeper goes by.
static func _first_stop(npc: NpcData, isle: Sight, offered: Array, source: ContentCatalog) -> int:
	var variant: ChainVariantData = _variant_of(isle, source)
	if variant != null and variant.absent_npc_ids.has(npc.id):
		return 0
	var routes: Array[StringName] = []
	routes.assign(offered)
	for index: int in isle.stops:
		if NpcPlacement.rule_for(npc, isle.isle, index, routes) != null:
			return index
	return 0


# Whether `rule` may stand somebody on a cay that is not the secret one.
static func _on_the_way(rule: NpcSpawnRuleData, source: ContentCatalog) -> bool:
	return rule != null and (rule.layout_ids.is_empty() or rule.layout_ids.any(func(id: StringName) -> bool:
		var layout := source.get_entry(&"islands", id) as IslandLayoutData
		return layout != null and not layout.off_graph))


static func _isle_entry(id: StringName, source: ContentCatalog) -> ContentData:
	for kind: StringName in [&"islands", &"chains"]:
		var entry := source.get_entry(kind, id) as ContentData
		if entry != null:
			return entry
	return null


static func _isle(entry: ContentData, variant: ChainVariantData, stops: PackedInt32Array) -> Sight:
	var made := Sight.new()
	made.isle = entry.id
	made.variant = variant.id if variant != null else &""
	made.stops = stops
	made.family = (entry as ChainData).family if entry is ChainData else (entry as IslandLayoutData).chain_family
	made.keys = PackedStringArray([_key(made.isle, made.variant)])
	made.name = Habla.field(variant, "name") if variant != null else ""
	if made.name.is_empty():
		made.name = Habla.field(entry, "name")
	made.about = Habla.field(variant, "description") if variant != null else ""
	if made.about.is_empty():
		made.about = Habla.field(entry, "description")
	return made


static func _key(isle: StringName, variant: StringName) -> String:
	return Perfil.ISLE_COUNT % (String(isle) if variant.is_empty() else String(isle) + VARIANT_MARK + String(variant))


# The visits to every variant of `sight`'s cay that were counted apart.
static func _isle_visits(sight: Sight, perfil: Perfil) -> int:
	var total: int = 0
	var own: String = _key(sight.isle, &"")
	for key: String in perfil.counts:
		if key == own or key.begins_with(own + VARIANT_MARK):
			total += perfil.counts[key]
	return total


# The variant that `isle` is, or null for the standard cay.
static func _variant_of(isle: Sight, source: ContentCatalog) -> ChainVariantData:
	for listed: ChainVariantData in _isle_entry(isle.isle, source).get(&"variants"):
		if listed != null and listed.id == isle.variant and not isle.variant.is_empty():
			return listed
	return null


# The route ids `isle` offers, its variant's own among them, and whether each stands there in every run.
static func _offered(isle: Sight, source: ContentCatalog) -> Dictionary[StringName, bool]:
	var ids: Dictionary[StringName, bool] = {}
	var entry: ContentData = _isle_entry(isle.isle, source)
	var variant: ChainVariantData = _variant_of(isle, source)
	var rows: Array[ChainRouteEntryData] = []
	if entry is ChainData:
		rows.append_array((entry as ChainData).routes)
	else:
		var layout: IslandLayoutData = variant.layout if variant != null and variant.layout != null else entry as IslandLayoutData
		for id: StringName in layout.route_ids:
			ids[id] = true
		rows.append_array(layout.route_rows)
	if variant != null:
		# Only the chain's own rows are left out: the yachts put a launch of their own in the freighter's place.
		rows = rows.filter(func(row: ChainRouteEntryData) -> bool: return row != null and not variant.absent_route_ids.has(row.route_id))
		rows.append_array(variant.routes)
	for row: ChainRouteEntryData in rows:
		if row != null:
			ids[row.route_id] = ids.get(row.route_id, false) or (row.guaranteed and row.chance >= 1.0)
	return ids


# The way off `id`, made and put at the end of `found` the first time its name comes.
static func _way(id: StringName, source: ContentCatalog, by_name: Dictionary[String, Sight], found: Array[Sight]) -> Sight:
	var route := source.get_entry(&"routes", id) as RouteData
	if route == null:
		return null
	var way: Sight = by_name.get(route.name_es)
	if way == null:
		way = Sight.new()
		way.name = Habla.field(route, "name")
		way.about = Habla.field(route, "description")
		way.hint = Habla.field(route, "untried_hint")
		way.known_from_start = route.starts_discovered
		by_name[route.name_es] = way
		found.append(way)
	way.known_from_start = way.known_from_start and route.starts_discovered
	var key: String = Perfil.ROUTE_COUNT % String(id)
	if not way.keys.has(key):
		way.keys.append(key)
	return way
