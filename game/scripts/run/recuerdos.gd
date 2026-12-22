class_name Recuerdos
extends RefCounted
## los-recuerdos (endings-progression "Keepsakes"): memories a player unlocks across runs and brings
## into a run, at most two. A keepsake is a KeepsakeData file in game/resources/items/ (an item
## like any other: it rides in the inventory, is never lost overboard, never handed over and never
## taken by a capture), so a new keepsake is a data file.
## - Unlocks live in this install's profile (`Perfil.keepsakes`); `newly_unlocked` reads the
##   profile's lifetime counts at a run's end and returns what opened.
## - The choice lives in the profile too (`Perfil.chosen_keepsakes`); the owning peer sends it to
##   the host when its body appears, the host checks every id is a keepsake file, at most two and
##   no repeats (`checked`), and `equip`s them: the items go in the inventory, and what the meters
##   need to know is set on them (`morale_drain_factor`, `free_revives`). A client's profile is its
##   own: the host cannot check that a keepsake was earned, and nothing is gained by cheating it.
## - Effects read the items the body carries (`holder_factor`, `riders_factor`) or are plain data
##   (the gull's counter names the feather). Everything works the same with exactly one player
##   offline: the peer is the host and equips at once.

const CONTENT_TYPE: StringName = &"items"
## At most this many keepsakes go into one run.
const MAX_CHOSEN: int = 2
## la-foto: the run flag an UNLOCK_KEEPSAKE effect sets (a favour that opens a keepsake: Ramón's photo
## opens the fisherman's knot); `open_from_flags` opens it at the run's end.
const UNLOCK_FLAG: String = "keepsake_%s"
## lo-ganado: how far a closed keepsake is, and the run summary's line for what is close.
const PROGRESS: String = "(%d de %d)"
const CLOSEST: String = "Pa' la próxima: %s. %s"
const UNREAD_ENDING: String = "Pa' la próxima, otro final: %s"
## una-meta-a-tu-alcance: the same for a player who has read none.
const FIRST_ENDING: String = "Pa' la próxima, un final: %s"


## Every keepsake file, sorted by Spanish name.
static func all(catalog: ContentCatalog = null) -> Array[KeepsakeData]:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var found: Array[KeepsakeData] = []
	if source == null:
		return found
	for id: StringName in source.list_ids(CONTENT_TYPE):
		var data := source.get_entry(CONTENT_TYPE, id) as KeepsakeData
		if data != null:
			found.append(data)
	found.sort_custom(func(a: KeepsakeData, b: KeepsakeData) -> bool: return a.name_es.naturalnocasecmp_to(b.name_es) < 0)
	return found


## The keepsake file `id`, or null.
static func data(id: StringName, catalog: ContentCatalog = null) -> KeepsakeData:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	if source == null or id.is_empty():
		return null
	return source.get_entry(CONTENT_TYPE, id) as KeepsakeData


## `ids` as the host accepts them: keepsake files only, no repeats, at most MAX_CHOSEN, in order.
static func checked(ids: Array, catalog: ContentCatalog = null) -> Array[StringName]:
	var kept: Array[StringName] = []
	for raw: Variant in ids:
		if kept.size() >= MAX_CHOSEN:
			break
		if not (raw is String or raw is StringName) or String(raw).length() > GameSettings.MAX_BACKGROUND_LENGTH:
			continue
		var id := StringName(raw)
		if data(id, catalog) != null and not kept.has(id):
			kept.append(id)
	return kept


## Whether the profile's lifetime record meets `keepsake`'s unlock. QUEST_COMPLETED, which the game
## does not count, never opens.
static func earned(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog = null) -> bool:
	if keepsake == null or perfil == null:
		return false
	var at: Vector2i = progress(keepsake, perfil, catalog)
	return at.x >= at.y


## lo-ganado: how far the profile's record is toward `keepsake`: x done of y asked. QUEST_COMPLETED
## stays at 0 of 1.
static func progress(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog = null) -> Vector2i:
	var needed: int = maxi(keepsake.unlock_count, 1)
	match keepsake.unlock:
		KeepsakeData.UnlockKind.NONE:
			return Vector2i(needed, needed)
		KeepsakeData.UnlockKind.FINISH_RUN:
			return Vector2i(perfil.runs, needed)
		KeepsakeData.UnlockKind.LAND:
			return Vector2i(perfil.landings, needed)
		KeepsakeData.UnlockKind.KILL_CREATURE:
			var killed: int = 0
			for id: StringName in keepsake.unlock_ref_ids:
				if perfil.album_killed.has(String(id)):
					killed += 1
			return Vector2i(killed, mini(needed, maxi(keepsake.unlock_ref_ids.size(), 1)))
		KeepsakeData.UnlockKind.KILL_CREATURE_WITH_TAG:
			return Vector2i(_killed_with_tag(perfil, keepsake.unlock_creature_tag, catalog), needed)
		KeepsakeData.UnlockKind.CROSSINGS_BY_ROUTE:
			return Vector2i(_counted(perfil, Perfil.ROUTE_COUNT, keepsake.unlock_ref_ids), needed)
		KeepsakeData.UnlockKind.STOOD_UP:
			return Vector2i(perfil.count_of(Perfil.STOOD_UP_COUNT), needed)
		KeepsakeData.UnlockKind.CAPTURED:
			return Vector2i(perfil.count_of(Perfil.CAPTURED_COUNT), needed)
		KeepsakeData.UnlockKind.REACH_CHAIN_FAMILY:
			return Vector2i(perfil.count_of(Perfil.FAMILY_COUNT % keepsake.unlock_chain_family), needed)
		KeepsakeData.UnlockKind.FINISH_WITH_BACKGROUND:
			return Vector2i(_counted(perfil, Perfil.LANDED_AS_COUNT, keepsake.unlock_ref_ids), needed)
		KeepsakeData.UnlockKind.NPC_REACHES_LAND:
			return Vector2i(_counted(perfil, Perfil.NPC_LANDED_COUNT, keepsake.unlock_ref_ids), needed)
	return Vector2i(0, 1)


## lo-ganado: `keepsake`'s unlock hint, with how far the record is when it asks for more than one
## ("Cruza tres veces en balsa... (2 de 3)").
static func hint_text(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog = null) -> String:
	var text: String = Habla.field(keepsake, "unlock_hint")
	if perfil == null:
		return text
	var at: Vector2i = progress(keepsake, perfil, catalog)
	if at.y > 1 and at.x > 0 and at.x < at.y:
		text += " " + Habla.t(PROGRESS) % [at.x, at.y]
	return text


## lo-ganado: the closest thing left to win, in one line for the run summary: the closed keepsake whose
## record is furthest along; with none begun, one closed keepsake or unread ending, a different one each run
## (the profile's run count picks it), so every run ends on something to try. "" with nothing left.
## una-meta-a-tu-alcance: only what the player is near enough to try (`in_reach`), or the nearest thing
## when nothing is.
static func closest_text(perfil: Perfil, catalog: ContentCatalog = null) -> String:
	if perfil == null:
		return ""
	var best: KeepsakeData = null
	var best_share: float = 0.0
	var lines: Array[String] = []
	var nearest: KeepsakeData = null
	for keepsake: KeepsakeData in all(catalog):
		if perfil.has_keepsake(keepsake.id):
			continue
		if not in_reach(keepsake.try_from_island, perfil):
			if nearest == null or keepsake.try_from_island < nearest.try_from_island:
				nearest = keepsake
			continue
		var at: Vector2i = progress(keepsake, perfil, catalog)
		var share: float = float(at.x) / float(maxi(at.y, 1))
		if share > best_share:
			best = keepsake
			best_share = share
		lines.append(Habla.t(CLOSEST) % [Habla.field(keepsake, "name"), hint_text(keepsake, perfil, catalog)])
	if best != null:
		return Habla.t(CLOSEST) % [Habla.field(best, "name"), hint_text(best, perfil, catalog)]
	for id: StringName in Finales.ids():
		if not perfil.endings.has(String(id)) and in_reach(Finales.try_from_island(id), perfil) and not Finales.hint(id, catalog).is_empty():
			lines.append(Habla.t(FIRST_ENDING if perfil.endings.is_empty() else UNREAD_ENDING) % Finales.hint(id, catalog))
	if lines.is_empty() and nearest != null:
		return Habla.t(CLOSEST) % [Habla.field(nearest, "name"), hint_text(nearest, perfil, catalog)]
	return lines[perfil.runs % lines.size()] if not lines.is_empty() else ""


## una-meta-a-tu-alcance: whether a player with this profile has got far enough to try something that asks
## for island `from` (KeepsakeData.ONCE_LANDED: for a landing).
static func in_reach(from: int, perfil: Perfil) -> bool:
	return perfil.landings > 0 or (from < KeepsakeData.ONCE_LANDED and perfil.best_island >= from)


# The profile's counts of `key` (a Perfil key with one id in it) over `ids`, together.
static func _counted(perfil: Perfil, key: String, ids: Array[StringName]) -> int:
	var total: int = 0
	for id: StringName in ids:
		total += perfil.count_of(key % String(id))
	return total


# How many kinds the profile has seen killed that carry `tag`.
static func _killed_with_tag(perfil: Perfil, tag: DataEnums.CreatureTag, catalog: ContentCatalog) -> int:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var found: int = 0
	for id: String in perfil.album_killed:
		var creature := source.get_entry(&"creatures", StringName(id)) as CreatureData if source != null else null
		if creature != null and creature.creature_tags.has(tag):
			found += 1
	return found


## Opens in `perfil` every keepsake its record has earned and it does not hold yet; saves once.
## Returns the ids that opened now, in `all` order.
static func newly_unlocked(perfil: Perfil, catalog: ContentCatalog = null) -> Array[StringName]:
	var opened: Array[StringName] = []
	if perfil == null:
		return opened
	for keepsake: KeepsakeData in all(catalog):
		if perfil.has_keepsake(keepsake.id) or not earned(keepsake, perfil, catalog):
			continue
		perfil.keepsakes.append(String(keepsake.id))
		perfil.mark_unseen(String(keepsake.id))
		opened.append(keepsake.id)
	if not opened.is_empty():
		perfil.save()
	return opened


## la-foto: the run flag that opens keepsake `id` when the run ends.
static func unlock_flag(id: StringName) -> StringName:
	return StringName(UNLOCK_FLAG % String(id))


## la-foto: opens in `perfil` every keepsake that one of a run's `flags` names (`keepsake_<id>`, set
## by an UNLOCK_KEEPSAKE effect) and it does not hold yet; an id that is no keepsake opens nothing.
## Saves once when something opened. Returns the ids that opened now, in `all` order. Each peer opens
## its own profile from the flags it holds, so every player of the party gets it.
static func open_from_flags(perfil: Perfil, flags: Dictionary[StringName, bool], catalog: ContentCatalog = null) -> Array[StringName]:
	var opened: Array[StringName] = []
	if perfil == null or flags.is_empty():
		return opened
	for keepsake: KeepsakeData in all(catalog):
		if perfil.has_keepsake(keepsake.id) or not flags.get(unlock_flag(keepsake.id), false):
			continue
		perfil.keepsakes.append(String(keepsake.id))
		perfil.mark_unseen(String(keepsake.id))
		opened.append(keepsake.id)
	if not opened.is_empty():
		perfil.save()
	return opened


## Host: puts the keepsakes `ids` (already `checked`) on `body`: each item goes in the inventory
## (one that does not fit is left out), and the meters learn the Ánimo factor and the free revives.
## A body that already has keepsakes this run changes nothing. Returns the ids equipped.
static func equip(body: PlayerBody, ids: Array[StringName]) -> Array[StringName]:
	var equipped: Array[StringName] = []
	if body == null or body.inventory == null or not body.keepsake_ids.is_empty():
		return equipped
	for id: StringName in ids:
		var keepsake := data(id)
		if keepsake == null or body.inventory.add(id, 1) < 1:
			continue
		equipped.append(id)
		if body.meters != null:
			body.meters.free_revives += maxi(keepsake.free_revives_per_run, 0)
	body.keepsake_ids = equipped
	if body.meters != null:
		body.meters.morale_drain_factor = holder_factor(body, ModifierData.Stat.MORALE_DRAIN)
	return equipped


## The product of every MULTIPLY modifier of `stat` that the keepsakes `body` carries hold for
## their holder (1 with none).
static func holder_factor(body: PlayerBody, stat: ModifierData.Stat) -> float:
	return _factor(body, stat, ModifierData.Scope.HOLDER)


## The product of every MULTIPLY modifier of `stat` scoped to the vessel that the keepsakes the
## living `riders` carry hold (1 with none): the knot's VESSEL_HAZARD_DAMAGE.
static func riders_factor(riders: Array, stat: ModifierData.Stat) -> float:
	var product: float = 1.0
	for rider: Variant in riders:
		if rider is PlayerBody and is_instance_valid(rider):
			var body := rider as PlayerBody
			if body.meters == null or not body.meters.dead:
				product *= _factor(body, stat, ModifierData.Scope.VESSEL)
	return product


static func _factor(body: PlayerBody, stat: ModifierData.Stat, scope: ModifierData.Scope) -> float:
	var product: float = 1.0
	if body == null or not is_instance_valid(body) or body.inventory == null:
		return product
	for keepsake: KeepsakeData in carried(body):
		for modifier: ModifierData in keepsake.modifiers:
			if modifier != null and modifier.stat == stat and modifier.scope == scope and modifier.op == ModifierData.Op.MULTIPLY:
				product *= modifier.value
	return product


## The keepsakes `body` carries, one per id.
static func carried(body: PlayerBody) -> Array[KeepsakeData]:
	var found: Array[KeepsakeData] = []
	if body == null or body.inventory == null:
		return found
	for slot: InventorySlot in body.inventory.slots:
		if slot == null or slot.is_empty():
			continue
		var keepsake := data(slot.item_id)
		if keepsake != null and not found.has(keepsake):
			found.append(keepsake)
	return found
