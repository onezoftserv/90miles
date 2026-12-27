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
## cuarenta-viajes: with the word for what is won, as an ending and a way off have.
const CLOSEST: String = "Pa' la próxima, un recuerdo: %s. %s"
const UNREAD_ENDING: String = "Pa' la próxima, otro final: %s"
## una-meta-a-tu-alcance: the same for a player who has read none.
const FIRST_ENDING: String = "Pa' la próxima, un final: %s"
## la-medalla-avisa: the same goals as the libreta says them during the run, under its own heading.
const GOAL: String = "%s. %s"
const GOAL_UNREAD_ENDING: String = "Otro final: %s"
const GOAL_FIRST_ENDING: String = "Un final: %s"
## lo-visto: a cay the player knows has a way off they have never used.
const UNTRIED_WAY: String = "Pa' la próxima: en %s hay otra manera de salir, y no la has probao."
const GOAL_UNTRIED_WAY: String = "En %s hay otra manera de salir, y no la has probao."
## algo-que-querer: the same where the way off stands in some runs and not in others.
const UNSURE_WAY: String = "Pa' la próxima: en %s hay veces que aparece otra manera de salir, y no la has probao."
const GOAL_UNSURE_WAY: String = "En %s hay veces que aparece otra manera de salir, y no la has probao."
## a-las-claras: both with the way off's own hint, where there is room for it.
const UNTRIED_WAY_HINT: String = "Pa' la próxima: en %s hay otra manera de salir. %s"
const UNSURE_WAY_HINT: String = "Pa' la próxima: en %s hay veces que aparece otra manera de salir. %s"
## Their two places among the goals that take turns.
const WAY_GOALS: Array[StringName] = [&"way_off", &"way_off_sometimes"]
## cuarenta-viajes: the profile's count of how many times each of the two has been in turn.
const WAY_TURNS: String = "turns_%s"
## algo-que-querer: meeting somebody who has to land is this much of it, for the runs in which it is still fresh.
const MET_SHARE: float = 0.5
const MET_RUNS: int = 3
## The profile's count that says which of its runs first met somebody.
const MET_IN: String = "first_met_%s"
## The island a player must have got to before the game sends them after another way off.
const TRY_WAYS_FROM: int = 3
## A closed keepsake whose record this run has completed.
const GOAL_DONE: String = "Ya está: al acabar el viaje, %s entra en tus recuerdos."
## The key a creature killed in the run being played has in `progress`'s `now` (the profile hears of it at the end).
const KILLED_NOW: String = "killed_%s"
## In the same `now`: the id of the oficio being played, which a run cannot change.
const OFICIO_NOW: String = "oficio"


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
## stays at 0 of 1. la-medalla-avisa: `now` (a Perfil count key to a number) counts on top of the profile's
## record: what the run being played has counted so far.
static func progress(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog = null, now: Dictionary = {}) -> Vector2i:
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
				if _killed(perfil, id, now):
					killed += 1
			return Vector2i(killed, mini(needed, maxi(keepsake.unlock_ref_ids.size(), 1)))
		KeepsakeData.UnlockKind.KILL_CREATURE_WITH_TAG:
			return Vector2i(_killed_with_tag(perfil, keepsake.unlock_creature_tag, catalog, now), needed)
		KeepsakeData.UnlockKind.CROSSINGS_BY_ROUTE:
			return Vector2i(_counted(perfil, Perfil.ROUTE_COUNT, keepsake.unlock_ref_ids, now), needed)
		KeepsakeData.UnlockKind.STOOD_UP:
			return Vector2i(_count(perfil, Perfil.STOOD_UP_COUNT, now), needed)
		KeepsakeData.UnlockKind.CAPTURED:
			return Vector2i(_count(perfil, Perfil.CAPTURED_COUNT, now), needed)
		KeepsakeData.UnlockKind.REACH_CHAIN_FAMILY:
			return Vector2i(_count(perfil, Perfil.FAMILY_COUNT % keepsake.unlock_chain_family, now), needed)
		KeepsakeData.UnlockKind.FINISH_WITH_BACKGROUND:
			return Vector2i(_counted(perfil, Perfil.LANDED_AS_COUNT, keepsake.unlock_ref_ids, now), needed)
		KeepsakeData.UnlockKind.NPC_REACHES_LAND:
			return Vector2i(_counted(perfil, Perfil.NPC_LANDED_COUNT, keepsake.unlock_ref_ids, now), needed)
	return Vector2i(0, 1)


## lo-ganado: `keepsake`'s unlock hint, with how far the record is when it asks for more than one
## ("Cruza tres veces en balsa... (2 de 3)").
static func hint_text(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog = null, now: Dictionary = {}) -> String:
	var text: String = Habla.field(keepsake, "unlock_hint")
	if perfil == null:
		return text
	var at: Vector2i = progress(keepsake, perfil, catalog, now)
	if at.y > 1 and at.x > 0 and at.x < at.y:
		text += " " + Habla.t(PROGRESS) % [at.x, at.y]
	return text


## algo-que-querer: one thing left to win: its id, how far it is begun (0 to 1) and its line.
class Goal:
	extends RefCounted
	var id: StringName = &""
	var share: float = 0.0
	var line: String = ""
	## a-las-claras: the same with what it is good for, or what to look for, where there is room for it.
	var full: String = ""


## lo-ganado: the closest thing left to win, in one line for the run summary: the closed keepsake whose record is
## furthest along; with none begun, whatever is in turn (`Perfil.goal`), another each run, so every run ends on
## something to try. "" with nothing left.
## una-meta-a-tu-alcance: only what the player is near enough to try (`in_reach`), or the nearest thing
## when nothing is.
static func closest_text(perfil: Perfil, catalog: ContentCatalog = null) -> String:
	return closest(perfil, catalog).line


## a-las-claras: the same thing whole; one with no words when nothing is left.
static func closest(perfil: Perfil, catalog: ContentCatalog = null) -> Goal:
	return _closest(perfil, catalog, {}, false)


## algo-que-querer: a run ended: what was in turn gives way to the next thing left, so none is ever skipped. While
## something begun is named in its place, it keeps its turn. Once for each run, however often this install closes it
## (dos-ventanas, aunque-se-caiga). a-las-claras: what this run named and has won since gives way all the same, or the
## next run would name again what stands in its place now. Does not save.
static func turn_goal(perfil: Perfil, catalog: ContentCatalog = null) -> void:
	var open: Array[Goal] = _goals(perfil, catalog, {}, false, false)
	if open.is_empty() or _begun(open) != null:
		return
	var turned: bool = perfil.run_key != 0 and perfil.goal_run == perfil.run_key
	perfil.goal_run = perfil.run_key
	var order: Array[StringName] = _order(catalog)
	var next: StringName = _in_turn(open, order, maxi(order.find(StringName(perfil.goal)) + (0 if turned else 1), 0)).id
	if WAY_GOALS.has(next) and not (turned and perfil.goal == String(next)):
		perfil.add_count(WAY_TURNS % next)
	perfil.goal = String(next)


## la-medalla-avisa: what this player can win in the run they are on, for the libreta: a line for every closed
## keepsake whose record the run has completed (it opens at the run's end), then the closest thing left, the
## same one the title and the last summary named. `now` is what the run has counted so far
## (RecuerdosKeeper.run_counts). Nothing before a first run ended.
static func goal_lines(perfil: Perfil, now: Dictionary = {}, catalog: ContentCatalog = null) -> PackedStringArray:
	var lines := PackedStringArray()
	if perfil == null or perfil.runs <= 0:
		return lines
	for keepsake: KeepsakeData in completed(perfil, now, catalog):
		lines.append(Habla.t(GOAL_DONE) % Habla.field(keepsake, "name"))
	var next: String = _closest(perfil, catalog, now, true).line
	if not next.is_empty():
		lines.append(next)
	return lines


## The closed keepsakes whose record the run `now` is of has completed (as in `goal_lines`), in `all` order.
static func completed(perfil: Perfil, now: Dictionary, catalog: ContentCatalog = null) -> Array[KeepsakeData]:
	var found: Array[KeepsakeData] = []
	if perfil == null or perfil.runs <= 0:
		return found
	for keepsake: KeepsakeData in all(catalog):
		if not perfil.has_keepsake(keepsake.id) and _done(keepsake, perfil, catalog, now):
			found.append(keepsake)
	return found


static func _done(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog, now: Dictionary) -> bool:
	# la-foto: a favour done this run opens it too.
	if now.has(String(unlock_flag(keepsake.id))):
		return true
	var at: Vector2i = progress(keepsake, perfil, catalog, now)
	return at.x >= at.y


# Whether the run `now` is of can still win `keepsake`: one that asks to land with an oficio needs that one.
static func _possible(keepsake: KeepsakeData, now: Dictionary) -> bool:
	var playing: String = now.get(OFICIO_NOW, "")
	return keepsake.unlock != KeepsakeData.UnlockKind.FINISH_WITH_BACKGROUND or playing.is_empty() or keepsake.unlock_ref_ids.has(StringName(playing))


# The line of the closest thing left to win; `now` counts too, and what it has completed or cannot win gives its
# place to the next one. `aboard`: as the libreta says it during the run. algo-que-querer: what nobody should go
# looking for comes when there is nothing else at all.
static func _closest(perfil: Perfil, catalog: ContentCatalog, now: Dictionary, aboard: bool) -> Goal:
	if perfil == null:
		return Goal.new()
	var open: Array[Goal] = _goals(perfil, catalog, now, aboard, false)
	var best: Goal = _begun(open)
	if best != null:
		return best
	var order: Array[StringName] = _order(catalog)
	if not open.is_empty():
		return _in_turn(open, order, maxi(order.find(StringName(perfil.goal)), 0))
	var nearest: KeepsakeData = null
	for keepsake: KeepsakeData in all(catalog):
		if _is_open(keepsake, perfil, catalog, now) and not in_reach(keepsake.try_from_island, perfil) and (nearest == null or keepsake.try_from_island < nearest.try_from_island):
			nearest = keepsake
	if nearest != null:
		return _keepsake_goal(nearest, perfil, catalog, now, aboard)
	var last: Array[Goal] = _goals(perfil, catalog, now, aboard, true)
	return last[perfil.runs % last.size()] if not last.is_empty() else Goal.new()


# Everything `perfil` can win and is near enough to try, or (`last`) what is said only when nothing else is left.
static func _goals(perfil: Perfil, catalog: ContentCatalog, now: Dictionary, aboard: bool, last: bool) -> Array[Goal]:
	var open: Array[Goal] = []
	var another: String = (GOAL_FIRST_ENDING if aboard else FIRST_ENDING) if perfil.endings.is_empty() else (GOAL_UNREAD_ENDING if aboard else UNREAD_ENDING)
	for id: StringName in Finales.ids():
		if Finales.LAST_RESORT.has(id) == last and not perfil.endings.has(String(id)) and in_reach(Finales.try_from_island(id), perfil) and not Finales.hint(id, catalog).is_empty():
			open.append(_goal(id, _met_share(perfil, Finales.asks_for(id), now), Habla.t(another) % Finales.hint(id, catalog)))
	for keepsake: KeepsakeData in all(catalog):
		if (keepsake.comes_unasked and perfil.landings > 0) != last or not in_reach(keepsake.try_from_island, perfil) or not _is_open(keepsake, perfil, catalog, now):
			continue
		open.append(_keepsake_goal(keepsake, perfil, catalog, now, aboard))
	if not last and in_reach(TRY_WAYS_FROM, perfil):
		for turn: int in WAY_GOALS.size():
			var untried: Goal = _untried_goal(perfil, now, catalog, aboard, turn)
			if untried != null:
				open.append(untried)
	return open


static func _goal(id: StringName, share: float, line: String, full: String = "") -> Goal:
	var made := Goal.new()
	made.id = id
	made.share = share
	made.line = line
	made.full = full if not full.is_empty() else line
	return made


# a-las-claras: with what the keepsake does, after how to win it.
static func _keepsake_goal(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog, now: Dictionary, aboard: bool) -> Goal:
	var line: String = Habla.t(GOAL if aboard else CLOSEST) % [Habla.field(keepsake, "name"), hint_text(keepsake, perfil, catalog, now)]
	return _goal(keepsake.id, _share(keepsake, perfil, catalog, now), line, line + " " + Habla.field(keepsake, "effect"))


static func _is_open(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog, now: Dictionary) -> bool:
	return not perfil.has_keepsake(keepsake.id) and not _done(keepsake, perfil, catalog, now) and _possible(keepsake, now)


# How far `keepsake` is begun. algo-que-querer: one for somebody who has to land is begun once the player met them.
static func _share(keepsake: KeepsakeData, perfil: Perfil, catalog: ContentCatalog, now: Dictionary) -> float:
	var at: Vector2i = progress(keepsake, perfil, catalog, now)
	if at.x <= 0 and keepsake.unlock == KeepsakeData.UnlockKind.NPC_REACHES_LAND:
		return _met_share(perfil, keepsake.unlock_ref_ids, now)
	return float(at.x) / float(maxi(at.y, 1))


# algo-que-querer: half way to landing with one of `ids`, on the run that met them and the MET_RUNS - 1 after it.
static func _met_share(perfil: Perfil, ids: Array[StringName], now: Dictionary) -> float:
	for id: StringName in ids:
		var key: String = Conocidos.COUNT_KEY % id
		if perfil.count_of(key) == 0 and int(now.get(key, 0)) > 0:
			return MET_SHARE
		var met_in: int = perfil.count_of(MET_IN % id)
		if met_in > 0 and perfil.runs >= met_in and perfil.runs < met_in + MET_RUNS:
			return MET_SHARE
	return 0.0


# The one of `open` furthest begun, or null when none is.
static func _begun(open: Array[Goal]) -> Goal:
	var best: Goal = null
	for goal: Goal in open:
		if goal.share > (best.share if best != null else 0.0):
			best = goal
	return best


# The order things take turns in: the endings, another way off, the keepsakes and another way off again.
static func _order(catalog: ContentCatalog) -> Array[StringName]:
	var order: Array[StringName] = Finales.ids()
	order.append(WAY_GOALS[0])
	for keepsake: KeepsakeData in all(catalog):
		order.append(keepsake.id)
	order.append(WAY_GOALS[1])
	return order


# The first of `open` (never empty) from place `start` of `order` on, and round again.
static func _in_turn(open: Array[Goal], order: Array[StringName], start: int) -> Goal:
	for i: int in order.size():
		for goal: Goal in open:
			if goal.id == order[(start + i) % order.size()]:
				return goal
	return open[0]


# lo-visto: a way off this player has never used from a cay they have stood on, another one each turn while what is left stays the
# same; null for none.
# algo-que-querer: the first turn names one where it always stands, while there is any; the second, one that stands
# only in some runs, and says so. a-las-claras: and what to look for there, in that way off's own words.
# cuarenta-viajes: any way off, not only the first of its cay, which left eight of fourteen never named. Each of the
# two goals counts its own turns (`turn_goal`): the goals come round in step with the run's number, and by it the
# same few would be named for ever. A way off used in this run (`now`) gives its place to the next one, and nobody
# else's turn moves.
static func _untried_goal(perfil: Perfil, now: Dictionary, catalog: ContentCatalog, aboard: bool, turn: int) -> Goal:
	var open: Array[Sight] = []
	var stands: Array[Array] = []
	for way: Sight in LoVisto.ways(catalog):
		# The raft, which everybody knows, has no hint.
		if way.hint.is_empty() or LoVisto.seen(way, perfil):
			continue
		var known: Callable = func(isle: Sight) -> bool: return LoVisto.seen(isle, perfil)
		var at: Array[Sight] = way.always_from.filter(known)
		if turn > 0:
			at = way.from.filter(known) if at.is_empty() else ([] as Array[Sight])
		if not at.is_empty():
			open.append(way)
			stands.append(at)
	if open.is_empty():
		return null
	var turns: int = perfil.count_of(WAY_TURNS % WAY_GOALS[turn])
	for step: int in open.size():
		var here: int = (turns + step) % open.size()
		var way: Sight = open[here]
		if Array(way.keys).any(func(key: String) -> bool: return now.has(key)):
			continue
		# Each time round the list, on another of its cays.
		var at: Array = stands[here]
		@warning_ignore("integer_division")
		var named: String = LoVisto.mid_sentence((at[(turns / open.size()) % at.size()] as Sight).name)
		var words: String = (GOAL_UNTRIED_WAY if aboard else UNTRIED_WAY) if turn == 0 else (GOAL_UNSURE_WAY if aboard else UNSURE_WAY)
		var hinted: String = UNTRIED_WAY_HINT if turn == 0 else UNSURE_WAY_HINT
		return _goal(WAY_GOALS[turn], 0.0, Habla.t(words) % named, Habla.t(hinted) % [named, way.hint])
	return null


## algo-que-querer: whether `perfil`'s player has landed with some oficio and never with `oficio`.
static func is_untried_oficio(oficio: StringName, perfil: Perfil) -> bool:
	return perfil != null and perfil.landings > 0 and not oficio.is_empty() and perfil.count_of(Perfil.LANDED_AS_COUNT % String(oficio)) == 0


## algo-que-querer: another oficio for whoever has just played, or is about to play, `playing`: one they have never
## landed with, a different one each run (cuarenta-viajes: or the one the goal asks for, so that a page does not
## send them to two at once). Null before a first landing, while `playing` is itself untried, and with none left.
static func other_oficio(perfil: Perfil, playing: StringName, catalog: ContentCatalog = null) -> BackgroundData:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	if perfil == null or source == null or perfil.landings <= 0 or is_untried_oficio(playing, perfil):
		return null
	var left: Array[StringName] = source.list_ids(&"backgrounds").filter(func(id: StringName) -> bool: return is_untried_oficio(id, perfil))
	if left.is_empty():
		return null
	var asked: Array[StringName] = _oficios_asked(perfil, source).filter(func(id: StringName) -> bool: return left.has(id))
	return source.get_entry(&"backgrounds", asked[0] if not asked.is_empty() else left[perfil.runs % left.size()]) as BackgroundData


# The oficios to land with that the goal shown now asks for: none, but while it is a keepsake won that way.
static func _oficios_asked(perfil: Perfil, catalog: ContentCatalog) -> Array[StringName]:
	var goal: Goal = closest(perfil, catalog)
	var asked: KeepsakeData = data(goal.id, catalog) if goal != null else null
	return asked.unlock_ref_ids if asked != null and asked.unlock == KeepsakeData.UnlockKind.FINISH_WITH_BACKGROUND else ([] as Array[StringName])


## una-meta-a-tu-alcance: whether a player with this profile has got far enough to try something that asks
## for island `from` (KeepsakeData.ONCE_LANDED: for a landing).
static func in_reach(from: int, perfil: Perfil) -> bool:
	return perfil.landings > 0 or (from < KeepsakeData.ONCE_LANDED and perfil.best_island >= from)


# The profile's counts of `key` (a Perfil key with one id in it) over `ids`, together, and `now`'s.
static func _counted(perfil: Perfil, key: String, ids: Array[StringName], now: Dictionary = {}) -> int:
	var total: int = 0
	for id: StringName in ids:
		total += _count(perfil, key % String(id), now)
	return total


static func _count(perfil: Perfil, key: String, now: Dictionary) -> int:
	return perfil.count_of(key) + int(now.get(key, 0))


static func _killed(perfil: Perfil, id: StringName, now: Dictionary) -> bool:
	return perfil.album_killed.has(String(id)) or now.has(KILLED_NOW % id)


# How many kinds the profile has seen killed that carry `tag`, and the run's own (`now`).
static func _killed_with_tag(perfil: Perfil, tag: DataEnums.CreatureTag, catalog: ContentCatalog, now: Dictionary) -> int:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var found: int = 0
	if source == null:
		return found
	for id: StringName in source.list_ids(&"creatures"):
		if not _killed(perfil, id, now):
			continue
		var creature := source.get_entry(&"creatures", id) as CreatureData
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


## los-recuerdos-hablan, host: a hit of `stat` was made smaller for the vessel of `riders`: whoever's keepsake
## did it hears so.
static func tell_riders(riders: Array, stat: ModifierData.Stat) -> void:
	for rider: Variant in riders:
		if not rider is PlayerBody or not is_instance_valid(rider):
			continue
		var body := rider as PlayerBody
		# What a dead rider carries holds nothing (riders_factor).
		if body.meters != null and body.meters.dead:
			continue
		for keepsake: KeepsakeData in carried(body):
			for modifier: ModifierData in keepsake.modifiers:
				if modifier != null and modifier.stat == stat and modifier.scope == ModifierData.Scope.VESSEL:
					body.hear_keepsake(keepsake.id)


## los-recuerdos-hablan: what keepsake `id` says when it has done its work ("" for one that has nothing to say);
## letra-fresca: in the way of place `nth`.
static func acted_text(id: StringName, nth: int = 0) -> String:
	return LineWays.way(_acted(id), nth, Habla.locale)


## letra-fresca: how many ways `acted_text` has.
static func acted_ways(id: StringName) -> int:
	return LineWays.count(_acted(id))


static func _acted(id: StringName) -> PackedStringArray:
	var keepsake := data(id)
	if keepsake == null or keepsake.acted_es.is_empty():
		return PackedStringArray()
	return PackedStringArray([keepsake.acted_es, keepsake.acted_en]) + keepsake.acted_more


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
