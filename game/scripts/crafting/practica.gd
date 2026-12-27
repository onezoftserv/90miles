class_name Practica
extends Node
## la-practica: a player's skills that grow with use inside one run. A child of every player's
## Oficio (beside Sabor), made on every peer so the state has the same home everywhere.
## - Host: `practise` adds the XP of a practice event where the action completes (the Crafter's
##   finished work, a catch, a medicine used, a crossing landed); levels follow from the tuning's
##   XP table. A background's own skills start at the tuning's level and stop at its own cap;
##   every other skill stops at the lower cap.
## - Every other peer hears the XP from the host through the session (`CoopSession.tell_practica`),
##   now and whenever a peer joins. Clients never report XP: there is no message to the host.
## - What the levels do is read where the number is already computed (`work_factor`,
##   `fishing_factor`, `healing_factor`, `sea_factor`), on any peer, from the copy it holds.
## la-herencia: a run can start with XP a run before left (`carry`, host); what a run earned goes
## back to the profile at its end (Herencia). The same with exactly one player offline: that peer
## is the host.

## This peer's copy changed.
signal changed
## `skill` reached `level` by practice (the host, and every peer that heard it as news).
signal leveled(skill: DataEnums.Skill, level: int)

const NODE_NAME: StringName = &"Practica"
## la-leccion: an ADD_SKILL_LEVEL effect with this param makes the skill one of the player's own.
const OWN_PARAM: StringName = &"own"
const BACKGROUNDS: StringName = &"backgrounds"
## A host message carries one XP count per DataEnums.Skill value.
const SKILL_COUNT: int = 8
## los-nombretes: what a practice event counts as. A trap's catch is none: a snare ashore gives hutías and crabs.
const DEEDS: Dictionary[StringName, Fechorias.Deed] = {
	PracticaTuning.CRAFT: Fechorias.Deed.BUILT, PracticaTuning.VESSEL_BUILT: Fechorias.Deed.BUILT, PracticaTuning.MEND: Fechorias.Deed.BUILT,
	PracticaTuning.CAST_CATCH: Fechorias.Deed.FISHED, PracticaTuning.LINE_CATCH: Fechorias.Deed.FISHED,
	PracticaTuning.NASA_CATCH: Fechorias.Deed.FISHED,
	PracticaTuning.HEAL: Fechorias.Deed.HEALED,
}

var body: PlayerBody
var tuning: PracticaTuning = null
# Skill -> XP. Host state; every peer holds a copy.
var _xp: Dictionary[DataEnums.Skill, int] = {}
# Skill -> the cap the host used (own or other): a peer that is not told the background still
# shows the right levels.
var _own: Dictionary[DataEnums.Skill, bool] = {}
var _tells_joiners: bool = false
# un-texto-a-la-vez: skill -> the level it last rose from (a lesson lifts two at a time), for its notice.
var _rose_from: Dictionary[DataEnums.Skill, int] = {}


## The Practica of `player`, or null (a body with no crafter).
static func of(player: PlayerBody) -> Practica:
	var oficio := Oficio.of(player)
	return oficio.practica if oficio != null else null


## Host: `player` practised `event` of `skill` (see `practise`); nothing for a body without one.
static func award(player: PlayerBody, skill: DataEnums.Skill, event: StringName, length_s: float = 0.0) -> void:
	if DEEDS.has(event):
		Fechorias.tally(player, DEEDS[event])
	var practica := of(player)
	if practica != null:
		practica.practise(skill, event, length_s)


## How many times as fast `player` works `recipe` (a bench craft, a build, a mend) for their level
## of Construcción (1 with none).
static func work_factor(player: PlayerBody, recipe: RecipeData) -> float:
	var practica := of(player)
	if practica == null or recipe == null:
		return 1.0
	return practica.factor(DataEnums.Skill.BUILDING)


## How many times as fast `player` casts, and as good their odds at la nasa are (1 with no level).
static func fishing_factor(player: PlayerBody) -> float:
	var practica := of(player)
	return practica.factor(DataEnums.Skill.FISHING) if practica != null else 1.0


## How many times the health of a medicine `player` uses gives (1 with no level).
static func healing_factor(player: PlayerBody) -> float:
	var practica := of(player)
	return practica.factor(DataEnums.Skill.MEDICINE) if practica != null else 1.0


## What divides the energy `player` loses when thrown into the water on a crossing (1 with no level).
static func sea_factor(player: PlayerBody) -> float:
	var practica := of(player)
	return practica.factor(DataEnums.Skill.NAVIGATION) if practica != null else 1.0


func _ready() -> void:
	if tuning == null:
		tuning = PracticaTuning.standard()


func xp(skill: DataEnums.Skill) -> int:
	return _xp.get(skill, 0)


## The level of `skill` now: what its XP is worth, at most its cap.
func level(skill: DataEnums.Skill) -> int:
	return tuning.level_for(xp(skill), cap(skill)) if tuning != null else 0


## The highest level `skill` reaches for this player: the own cap for a skill of their background.
func cap(skill: DataEnums.Skill) -> int:
	if tuning == null:
		return 0
	return tuning.own_cap if is_own(skill) else tuning.other_cap


## Whether `skill` is one of this player's background.
func is_own(skill: DataEnums.Skill) -> bool:
	return _own.has(skill)


## 1 plus the tuning's share for each level of `skill`.
func factor(skill: DataEnums.Skill) -> float:
	return tuning.factor(skill, level(skill)) if tuning != null else 1.0


## Host: the background is set, so its own skills start at the tuning's level (never lowering
## what practice already gave). The other peers are told, with no notice.
func seed_own() -> void:
	if not _is_host() or tuning == null or body == null or body.background_id.is_empty() or GameState.content == null:
		return
	var data := GameState.content.get_entry(BACKGROUNDS, body.background_id) as BackgroundData
	if data == null:
		return
	for skill: DataEnums.Skill in data.skills:
		if not tuning.skills.has(skill):
			continue
		_own[skill] = true
		_xp[skill] = maxi(xp(skill), tuning.xp_for(tuning.own_start_level))
	changed.emit()
	_tell(true)


## la-herencia, host: the player starts the run with `row` (one XP count per DataEnums.Skill value,
## from their profile). Each growing skill takes the larger of what it has and what is carried, but
## carried XP never lifts a skill past `cap_level` (nor its own cap). A malformed row changes
## nothing. The other peers are told, with no notice. Returns whether anything changed.
func carry(row: PackedInt32Array, cap_level: int) -> bool:
	if not _is_host() or tuning == null or row.size() != SKILL_COUNT:
		return false
	var moved: bool = false
	for skill: DataEnums.Skill in tuning.skills:
		var count: int = row[int(skill)]
		if count <= 0:
			continue
		var ceiling: int = tuning.xp_for(mini(cap(skill), cap_level))
		var now: int = maxi(xp(skill), mini(count, ceiling))
		if now != xp(skill):
			_xp[skill] = now
			moved = true
	if moved:
		changed.emit()
		_tell(true)
	return moved


## The XP `skill` starts a run with before any practice: what was carried (as `carry` clamps it)
## and the background's start, whichever is larger.
func start_xp(skill: DataEnums.Skill, carried: int, cap_level: int) -> int:
	if tuning == null:
		return 0
	var seeded: int = tuning.xp_for(tuning.own_start_level) if is_own(skill) else 0
	return maxi(seeded, mini(maxi(carried, 0), tuning.xp_for(mini(cap(skill), cap_level))))


## Host: one practice event of `skill`. Adds the event's XP (a crossing: plus its minutes), never
## past the cap's XP. Returns the levels gained. Nothing, and 0, on a peer that is not the host,
## for a skill that does not grow or for a player who is dead.
func practise(skill: DataEnums.Skill, event: StringName, length_s: float = 0.0) -> int:
	if not _is_host() or tuning == null or body == null or not tuning.skills.has(skill) or body.meters.dead:
		return 0
	var gain: int = tuning.xp_of(event, length_s)
	var before: int = level(skill)
	var now: int = mini(xp(skill) + gain, tuning.xp_for(cap(skill)))
	if gain <= 0 or now == xp(skill):
		return 0
	_xp[skill] = now
	changed.emit()
	var after: int = level(skill)
	if after > before:
		_rose_from[skill] = before
		leveled.emit(skill, after)
	_tell(false)
	return after - before


## la-leccion, host: a teacher lifts `skill` by `levels` (an ADD_SKILL_LEVEL effect). With `own` the
## skill becomes one of this player's own for the rest of the run (the own cap). The XP becomes the
## start of the level reached, never past the cap and never lowering what practice gave; the level
## notice fires and every other peer hears it as news, as with practice. Returns the levels gained.
## Nothing, and 0, on a peer that is not the host, for no levels, for a skill that does not grow or
## for a player who is dead.
func teach(skill: DataEnums.Skill, levels: int, own: bool = false) -> int:
	if not _is_host() or tuning == null or body == null or levels <= 0 or not tuning.skills.has(skill) or body.meters.dead:
		return 0
	var before: int = level(skill)
	var made_own: bool = own and not is_own(skill)
	if made_own:
		_own[skill] = true
	var now: int = maxi(xp(skill), tuning.xp_for(mini(before + levels, cap(skill))))
	if now == xp(skill) and not made_own:
		return 0
	_xp[skill] = now
	changed.emit()
	var after: int = level(skill)
	if after > before:
		_rose_from[skill] = before
		leveled.emit(skill, after)
	_tell(false)
	return after - before


## The XP of every skill and which are the background's own, as the host sends them: one count per
## DataEnums.Skill value, an own skill's count negative minus one (so 0 XP of an own skill is −1).
func to_net() -> PackedInt32Array:
	var row := PackedInt32Array()
	row.resize(SKILL_COUNT)
	for index: int in SKILL_COUNT:
		var skill: DataEnums.Skill = index as DataEnums.Skill
		row[index] = -xp(skill) - 1 if is_own(skill) else xp(skill)
	return row


## A peer that is not the host, from the host (the session checked the sender): the XP. `quiet`
## for a state that is no news (the start of the run, a peer that joined). Anything malformed is
## dropped whole.
func take_state(row: PackedInt32Array, quiet: bool) -> void:
	if tuning == null or row.size() != SKILL_COUNT:
		return
	var top: int = tuning.xp_for(tuning.max_level())
	var fresh: Dictionary[DataEnums.Skill, int] = {}
	var own: Dictionary[DataEnums.Skill, bool] = {}
	for index: int in SKILL_COUNT:
		var skill: DataEnums.Skill = index as DataEnums.Skill
		var count: int = row[index]
		if count < 0:
			own[skill] = true
			count = -count - 1
		if count > top or (not tuning.skills.has(skill) and (count != 0 or own.has(skill))):
			return
		if count > 0:
			fresh[skill] = count
	var before: Dictionary[DataEnums.Skill, int] = {}
	for skill: DataEnums.Skill in tuning.skills:
		before[skill] = level(skill)
	_xp = fresh
	_own = own
	changed.emit()
	if quiet:
		return
	for skill: DataEnums.Skill in tuning.skills:
		if level(skill) > before[skill]:
			_rose_from[skill] = before[skill]
			leveled.emit(skill, level(skill))


## The run menu's row for this player in `locale`: each growing skill's short name and level.
func row_text(locale: String) -> String:
	if tuning == null:
		return ""
	var parts := PackedStringArray()
	for skill: DataEnums.Skill in tuning.skills:
		parts.append(tuning.row_entry % [tuning.short_name(skill, locale), level(skill)])
	return tuning.row_separator.join(parts)


## The notice for `skill` reaching `reached` in `locale`, the last level in its way number `way`.
func gained_line(skill: DataEnums.Skill, reached: int, locale: String, way: int = 0) -> String:
	return tuning.gained_line(skill, reached, reached >= cap(skill), locale, way) if tuning != null else ""


## lo-que-ya-sabes: the notice whole: `gained_line`, and what the levels give this player now. cada-loco-con-su-tema:
## a Maestro has held the course from the first day, so no level of theirs gives it.
func news_line(skill: DataEnums.Skill, reached: int, locale: String, way: int = 0) -> String:
	var gained: String = gained_line(skill, reached, locale, way)
	var from: int = _rose_from.get(skill, reached - 1)
	if body != null and body.background_id == DriftTuning.standard().navigator_background_id:
		from = reached
	return "%s. %s" % [gained, tuning.gives_line(skill, reached, locale, from)] if not gained.is_empty() else ""


# Host: every other peer hears this player's XP, now and whenever a peer joins. Nothing outside a
# session.
func _tell(quiet: bool) -> void:
	if not is_inside_tree() or body == null or not is_instance_valid(body):
		return
	var session := CoopSession.of(body)
	if session == null:
		return
	if not _tells_joiners:
		_tells_joiners = true
		session.join_state_sent.connect(_on_joined)
	session.tell_practica(session.peer_of(body), to_net(), quiet)


func _on_joined(_peer_id: int) -> void:
	_tell(true)


func _is_host() -> bool:
	if not is_inside_tree():
		return false
	var peer: MultiplayerPeer = multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.is_server()
