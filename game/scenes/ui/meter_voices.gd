class_name MeterVoices
extends Node
## meter-voices, ui-shell "Spoken meter lines": when a player's meter falls below a step (50 and 25
## of its wellness; Calor counts down from 100), their character says a short handwritten line over
## their head in the quick-chat speech bubble. The lines are the METER_VOICES dialogue
## (game/resources/dialogue/meter_voices.tres), one state per meter and step; the numbers are
## game/resources/meter_voice_tuning.tres. Which step is due is MeterVoice's logic.
## Every peer runs this over every player it sees, from the meters the host already replicates, so
## a teammate's line shows over them with no message sent; alone it is the same over the one player.
## Feedback only: it reads the meters and adds a bubble, never changes the simulation.
## un-texto-a-la-vez: while somebody is talking to this screen's player, only what cannot wait is said over them:
## a meter at its lowest step, what is killing them, a poison, a bleeding or a sunstroke.
## la-ultima-lectura (ui-shell "One sunstroke, told once" and "The body knows where the water is"): a stroke is one
## piece of news: no heat step is said while it lasts, and the burn that came with it is told once it has passed.
## Nobody complains of the sun in the rain, and whoever is thirsty in it wants something to catch it with; at sea
## nobody asks for a well.

## A line was put over `peer_id`'s player: its set's key and the line's id.
signal line_spoken(peer_id: int, key: StringName, line_id: StringName)

const CONTENT_ID: StringName = &"meter_voices"
const TUNING_PATH: String = "res://resources/meter_voice_tuning.tres"
## la-orilla: the water's line sets in the same dialogue.
const SWIM_KEY: StringName = &"swim_first"
const FAR_OUT_TILES: int = 3
const WINDED_KEY: StringName = &"winded"
## quemao (survival-meters "A burn is said"): said once as a burn starts.
const BURNT_KEY: StringName = &"burnt"
## un-texto-a-la-vez: the same told by night: the sun is gone, and there is no shade to run to.
const BURNT_NIGHT_KEY: StringName = &"burnt_noche"
## una-mata-no-es-el-sol (survival-meters "A burn is said"): said in its place when a plant's sap burned
## them: a sun burn starts with a day to go, a plant's with seconds.
const SAP_KEY: StringName = &"burnt_sap"
const SUN_SHARE: float = 0.5
## lo-que-te-cura (survival-meters "A wound is said"): the line sets of the other wounds, the status each
## speaks of (sunstroke is no status), the worst first; and those said when the cure is in the bag.
const SUNSTROKE_KEY: StringName = &"sunstroke"
const WOUND_KEYS: Dictionary[StringName, DataEnums.Status] = {
	&"poisoned": DataEnums.Status.POISON,
	&"bleeding": DataEnums.Status.BLEEDING,
	BURNT_KEY: DataEnums.Status.SUNBURN,
	SUNSTROKE_KEY: DataEnums.Status.NONE,
	&"stung": DataEnums.Status.STUNG,
}
## la-ultima-lectura: the sets said in any water ashore, wading too: a burn told after a stroke finds its owner
## there. At sea they have words of their own.
const WET_KEYS: Array[StringName] = [BURNT_KEY]
## un-texto-a-la-vez: the wounds whose line waits for a talk to end.
const PATIENT_WOUNDS: Array[StringName] = [BURNT_KEY, &"stung"]
const CURE_KEYS: Dictionary[StringName, StringName] = {
	&"aloe": &"cure_aloe",
	&"noni": &"cure_noni",
}
## agua-dulce (ui-shell "Spoken water know-how"): how to make water, said when the player holds what
## it takes (`_know_how_key`).
const STILL_HINT_KEY: StringName = &"still_hint"
const DISTIL_HINT_KEY: StringName = &"distil_hint"
const RAIN_HINT_KEY: StringName = &"rain_hint"
## dicho-a-tiempo (ui-shell "What is killing them is said"): an empty stomach or a dry throat takes
## health; these name it, said when it starts and in place of every health line while it lasts.
const DRY_KEY: StringName = &"thirst_0"
const STARVED_KEY: StringName = &"hunger_0"
const HEALTH_KEYS: String = "health_"
## al-agua (ui-shell "Heat where there is no shade"): added to a line set's key, the set said in its place on
## an island with no shade at all, where only the sea cools.
const NO_SHADE_SUFFIX: String = "_no_shade"
## lo-que-acaba-de-pasar: the ones for under a norte's grey sky, where nobody complains of a sun they cannot see (the
## heat goes on all the same), and for somebody bleeding, who is not sent into the water.
const CLOUDED_SUFFIX: String = "_nublao"
const BLEEDING_SUFFIX: String = "_bleeding"
## la-ultima-lectura: ashore in the rain, where what a thirsty player lacks is a tarp or a rain catcher.
const RAINING_SUFFIX: String = "_lloviendo"
## habla-claro and sombra-en-el-mar (ui-shell "Heat at sea"): said by a rider on a crossing, where there is neither a
## roof nor a tree to send them to, the water is no place to cool and nothing in the bag can be used, and
## (por-que-se-mueve) where nothing comes back.
const AT_SEA_SUFFIX: String = "_at_sea"
## a-nado: the same for a line set said by a player who is in the water.
const IN_WATER_SUFFIX: String = "_in_water"
## bajo-techo (ui-shell "A palm is no roof"): the set said once a run in place of a heat step's by a player who
## stands by a palm, waiting for a shade it does not give.
const PALM_KEY: StringName = &"heat_by_palm"
const HEAT_KEYS: String = "heat_"
## al-caido-lo-suyo (ui-shell "Heat in the guard's hands"): said by whoever the guard holds, who can go under no roof nor
## into the water, and has their hands tied.
const CAPTIVE_SUFFIX: String = "_preso"
## por-que-se-mueve (ui-shell "The rules of the meters are said"): how often this peer's own player is looked at
## for a lesson, and how long after any line of theirs one may come.
const LESSON_LOOK_S: float = 0.5
const LESSON_GAP_S: float = 8.0
const RAIN_WEATHER_ID: StringName = &"squall"
const JUG_ID: StringName = &"plastic_jug"
const NAILON_ID: StringName = &"nailon"
const POT_ID: StringName = &"caldero"
const CATCHER_KIT_ID: StringName = &"rain_catcher_kit"
## de-noche-no-hay-sol: the recipes whose ground the still's and the catcher's tips ask for.
const STILL_RECIPE_ID: StringName = &"destilador"
const CATCHER_RECIPE_ID: StringName = &"rain_catcher_kit"

var session: CoopSession = null
## The player of this screen: their own body never waits for a friend to finish (de-uno-en-uno).
var local_peer: int = CoopSession.HOST_ID
var tuning: MeterVoiceTuning = load(TUNING_PATH) as MeterVoiceTuning
## The line sets by key (DeathLines keeps any dialogue's states by key and picks by seed and count).
var lines: DeathLines = null
## Whether the HUD wants no new line now (a screen is up).
var held: bool = false

var _voices: Dictionary[PlayerBody, MeterVoice] = {}
## la-orilla: the players who have said their first-swim line this run, and those who said they are
## winded since they last had their breath.
var _swam: Dictionary[int, bool] = {}
var _winded_said: Dictionary[int, bool] = {}
## la-ultima-mirada: how long each player has been in the sea since they went over the side.
var _overboard_s: Dictionary[int, float] = {}
## lo-que-te-cura: "peer/key" for each wound on now whose line has been said (or passed over).
var _wounds_said: Dictionary[String, bool] = {}
## dicho-a-tiempo: what is killing each player now, once said.
var _draining_said: Dictionary[int, StringName] = {}
# el-recomendado: dialogue id -> its line sets, read once.
var _own_lines: Dictionary[StringName, DeathLines] = {}
# agua-dulce: "peer/key/island" for each know-how line said, and the peers who heard the rain line
# in the warning now falling due.
var _hints_said: Dictionary[String, bool] = {}
var _rain_said: Dictionary[int, bool] = {}
# bajo-techo: who has said PALM_KEY this run.
var _palm_said: Dictionary[int, bool] = {}
# por-que-se-mueve: what this peer's own player has yet to learn, when they were last looked at, and when they
# last spoke.
var _lessons: MeterLessons = MeterLessons.new()
var _lesson_look_s: float = 0.0
var _since_line_s: float = 0.0


func bind(run_session: CoopSession) -> void:
	session = run_session
	if lines == null:
		lines = DeathLines.from_catalog(GameState.content, CONTENT_ID)
	if is_instance_valid(session):
		session.yet_to_say = yet_to_say


func _process(delta: float) -> void:
	tick(delta)


## One drawn frame over every player of the session.
func tick(delta: float) -> void:
	if not is_instance_valid(session) or tuning == null or lines == null:
		return
	_since_line_s += delta
	# Untyped: a freed body cannot be assigned to a typed loop variable.
	var gone: bool = false
	for player: Variant in _voices.keys():
		gone = gone or not is_instance_valid(player)
	if gone:
		# A typed dictionary cannot erase a freed key: keep the living ones in a new one.
		var kept: Dictionary[PlayerBody, MeterVoice] = {}
		var players: Array = _voices.keys()
		var voices: Array[MeterVoice] = _voices.values()
		for i: int in players.size():
			if is_instance_valid(players[i]):
				kept[players[i] as PlayerBody] = voices[i]
			elif not _slot_taken(voices[i].slot):
				VoiceTurns.forget(session.world_state, voices[i].slot, CONTENT_ID, GameState.content)
		_voices = kept
	for peer_id: int in _in_turn():
		var player := session.body(peer_id)
		if player == null or player.meters == null:
			continue
		var voice: MeterVoice = _voices.get(player)
		if voice == null:
			voice = MeterVoice.new(tuning)
			_voices[player] = voice
			_pass_over_burn(peer_id, player)
		voice.slot = player.look_slot
		var meters: SurvivalMeters = player.meters
		if meters.dead:
			voice.reset()
			continue
		_step_overboard(peer_id, delta)
		var key: StringName = _water_key(peer_id, player)
		if key == &"":
			key = _wound_key(peer_id, player)
		if key != &"":
			# la-ultima-lectura: the meter that a wound or a swim moves speaks of the same thing right after it.
			voice.rest()
		else:
			key = _draining_key(peer_id, player)
			if key != &"":
				# la-ultima-lectura: the health that goes with it speaks of the same thirst, and not in the same breath;
				# and nobody who said it is killing them says after that they are thirsty.
				voice.rest()
				voice.cover(DataEnums.Meter.THIRST if key == DRY_KEY else DataEnums.Meter.HUNGER, MeterVoice.read(meters))
		# primero-lo-que-pasa: a wound, the sea and what is killing them warn: no storm and no nap takes that off their head.
		var warns: bool = key != &""
		if key == &"":
			key = _know_how_key(peer_id, player)
		if key == &"":
			var values: Dictionary[DataEnums.Meter, float] = MeterVoice.read(meters)
			if meters.sunstroke or session.climate.rain:
				voice.cover(DataEnums.Meter.HEAT, values)
			key = voice.observe(values, _quiet(player), delta, _in_talk(player))
			if key.begins_with(HEALTH_KEYS) and draining_of(meters) != &"":
				key = draining_of(meters)
		if key == &"":
			key = _lesson_key(peer_id, player, delta)
		if key == &"":
			continue
		# el-recomendado: a background with a voice of its own speaks from its own dialogue.
		var spoken: DeathLines = lines_of(player)
		if spoken.count(key) == 0:
			spoken = lines
		key = _where_key(spoken, key, peer_id, player)
		if spoken.count(key) == 0:
			continue
		var turn: int = VoiceTurns.turn(session.world_state, player.look_slot, CONTENT_ID, dialogue_of(spoken, player), key, GameState.content, key == STILL_HINT_KEY)
		var line := spoken.line_for(key, first_of(spoken, key, player), turn)
		if line == null:
			continue
		var bubble := session.show_bubble(player, DeathLines.text(line, CoopSession.locale_of(session), false, player.is_woman()), null, tuning.show_s)
		wrap_bubble(bubble, tuning.wrap_px)
		bubble.warns = warns
		if peer_id == multiplayer.get_unique_id():
			_since_line_s = 0.0
		# el-cuerpo-no-se-repite: a teammate's too: it is read here, and the host's memory chooses for them.
		# lo-que-no-cupo: once it has been, that is: they may stand behind a window.
		if peer_id == local_peer:
			OtrosOjos.keep(session, line.id)
		else:
			bubble.when_read = OtrosOjos.keep.bind(session, line.id)
		line_spoken.emit(peer_id, key, line.id)


## que-cuadre: whether `player`, in view on this screen, cannot speak here now or has a line that waits: the host may
## have counted it.
func yet_to_say(player: PlayerBody) -> bool:
	var voice: MeterVoice = _voices.get(player)
	return voice != null and player.is_visible_in_tree() and (voice.waits or _quiet(player) or _in_talk(player))


# Whether somebody in the run has look slot `slot`: a newcomer to a full party shares a dropped player's.
func _slot_taken(slot: int) -> bool:
	return session.peer_ids().any(func(peer_id: int) -> bool:
		var player := session.body(peer_id)
		return player != null and player.look_slot == slot)


# `key`, or the set `spoken` has in its place for where the player is and how: in the water, at sea, bleeding, in the
# rain, under a grey sky, by a palm, or on an island with no shade. por-que-se-mueve: a swimmer's set may have its own
# twin for a crossing, where nothing in the bag stops the blood.
func _where_key(spoken: DeathLines, key: StringName, peer_id: int, player: PlayerBody) -> StringName:
	var wet := StringName(key + IN_WATER_SUFFIX)
	var swims: bool = spoken.count(wet) > 0 and player.movement_state == MovementStep.Move.SWIM
	if session.off_island(peer_id):
		# What a swimmer says ashore serves out there too, but for the sets that tell them to stay in the water.
		if swims and spoken.count(StringName(wet + AT_SEA_SUFFIX)) > 0:
			return StringName(wet + AT_SEA_SUFFIX)
		if swims and not WET_KEYS.has(key):
			return wet
		var afloat := StringName(key + AT_SEA_SUFFIX)
		var overcast := StringName(afloat + CLOUDED_SUFFIX)
		if spoken.count(overcast) > 0 and _overcast():
			return overcast
		return afloat if spoken.count(afloat) > 0 else key
	var held_fast := StringName(key + CAPTIVE_SUFFIX)
	if player.captive and spoken.count(held_fast) > 0:
		# They speak of a sun in sight: under a grey sky the heat goes unsaid.
		return &"" if key.begins_with(HEAT_KEYS) and _overcast() else held_fast
	if swims or (spoken.count(wet) > 0 and WET_KEYS.has(key) and _wades(player)):
		return wet
	var shade: TerrainQuery.Shade = session.terrain.shade_kind() if session.terrain != null else TerrainQuery.Shade.ROOF
	var open: bool = shade == TerrainQuery.Shade.NONE
	# cinco-dias-despues: the heat's usual lines name a roof, which roots, a pit and the beached car are not; a burn's
	# name none, and a wound's ask for shade.
	var roofless: bool = open if key == BURNT_KEY else shade != TerrainQuery.Shade.ROOF
	var bleeding := StringName(key + BLEEDING_SUFFIX)
	if spoken.count(bleeding) > 0 and player.meters.has_status(DataEnums.Status.BLEEDING):
		return _open_key(spoken, bleeding, open)
	var rained := StringName(key + RAINING_SUFFIX)
	if spoken.count(rained) > 0 and session.climate.rain and not (open and spoken.count(StringName(key + NO_SHADE_SUFFIX)) > 0):
		return rained
	var clouded := StringName(key + CLOUDED_SUFFIX)
	if spoken.count(clouded) > 0 and _overcast():
		return _open_key(spoken, clouded, roofless)
	if key.begins_with(HEAT_KEYS) and spoken.count(PALM_KEY) > 0 and not _palm_said.has(peer_id) and _by_palm(peer_id, player):
		_palm_said[peer_id] = true
		key = PALM_KEY
	return _open_key(spoken, key, roofless)


# `key`, or on an island with no shade or no roof (`open`) the set `spoken` has for there: it names no roof to go to.
func _open_key(spoken: DeathLines, key: StringName, open: bool) -> StringName:
	var bare := StringName(key + NO_SHADE_SUFFIX)
	return bare if open and spoken.count(bare) > 0 else key


# Whether a norte has the sky grey.
func _overcast() -> bool:
	return session.sky != null and NorteTuning.standard().clouds(session.sky.norte)


# la-ultima-lectura: whether `player` stands in the island's water.
func _wades(player: PlayerBody) -> bool:
	return session.terrain != null and TerrainQuery.is_water(session.terrain.terrain_at(player.cell()))


# bajo-techo: whether `player` stands on the island's sand within the tuning's tiles of a palm, under no roof.
func _by_palm(peer_id: int, player: PlayerBody) -> bool:
	if not is_inside_tree() or session.terrain == null or session.off_island(peer_id):
		return false
	var cell: Vector2i = player.cell()
	if session.terrain.is_shaded(cell) or TerrainQuery.is_water(session.terrain.terrain_at(cell)):
		return false
	var reach_px: float = tuning.palm_tiles * PlayerBody.TILE_SIZE
	for node: Node in get_tree().get_nodes_in_group(Palm.GROUP):
		var palm := node as Node2D
		if palm != null and palm.global_position.distance_to(player.global_position) <= reach_px:
			return true
	return false


# Whether nothing to stand on, land or shallows, is within FAR_OUT_TILES of `player`.
static func _far_out(player: PlayerBody) -> bool:
	var here: Vector2i = CreatureNav.cell_of(player.global_position)
	for y: int in range(-FAR_OUT_TILES, FAR_OUT_TILES + 1):
		for x: int in range(-FAR_OUT_TILES, FAR_OUT_TILES + 1):
			var ground: DataEnums.Terrain = player.terrain.terrain_at(here + Vector2i(x, y))
			if not TerrainQuery.is_water(ground) or TerrainQuery.stands_in(ground):
				return false
	return true


## la-orilla (first-time player review, 2026-12-12): the water's two lines, each due once: SWIM_KEY
## the first time a player swims out from the land in a run (aguanta-abajo: not a step from the beach, nor in the
## flooded room of a ship, where "out here" is not true, nor on a crossing, whose sea has no way back to
## a shore) ("swimming tires"), WINDED_KEY when they run dry in the
## water and float (said again only after they got their breath back). "" when neither is due.
func _water_key(peer_id: int, player: PlayerBody) -> StringName:
	if not player.winded:
		_winded_said.erase(peer_id)
	if _quiet(player):
		return &""
	if player.winded and not _winded_said.has(peer_id):
		_winded_said[peer_id] = true
		return WINDED_KEY
	if player.movement_state == MovementStep.Move.SWIM and session.has_left(peer_id):
		# por-que-se-mueve: overboard no float gives the breath back; said once a crossing.
		if not _said(peer_id, SWIM_KEY, _island_number()):
			_hints_said[_hint_key(peer_id, SWIM_KEY, _island_number())] = true
			return SWIM_KEY
	elif player.movement_state == MovementStep.Move.SWIM and not _swam.has(peer_id) and not session.off_island(peer_id) and _far_out(player):
		_swam[peer_id] = true
		return SWIM_KEY
	return &""


# la-ultima-mirada: how long `peer_id` has been in the sea beside their vessel, or what is left of it.
func _step_overboard(peer_id: int, delta: float) -> void:
	var crossing: Crossing = Crossing.ridden_by(session, peer_id) if session.has_left(peer_id) else null
	if crossing == null or crossing.rider_state(peer_id) != Crossing.Rider.IN_WATER:
		_overboard_s.erase(peer_id)
	else:
		_overboard_s[peer_id] = _overboard_s[peer_id] + delta if _overboard_s.has(peer_id) else 0.0


## por-que-se-mueve (ui-shell "The rules of the meters are said"): what this peer's own player has just learnt of
## their body (MeterLessons), or "" (nobody else's: a teammate's hands are not this peer's to know). Never right
## on top of another line of theirs.
func _lesson_key(peer_id: int, player: PlayerBody, delta: float) -> StringName:
	if peer_id != multiplayer.get_unique_id():
		return &""
	_lesson_look_s += delta
	if _lesson_look_s < LESSON_LOOK_S:
		return &""
	var due: StringName = _lessons.due(MeterWhy.of(player.meters, player), _lesson_look_s, _lesson_said.bind(peer_id))
	_lesson_look_s = 0.0
	# la-ultima-lectura: a fire is no company while the guard looks for whoever lit it: that one waits until they are gone.
	# lo-que-hay-aqui: nor in the rain, which puts out a fire with no roof.
	if due == MeterLessons.ALONE and (session.climate.rain or not GuardSounds.guards_about(session).is_empty()):
		return &""
	if due == &"" or _quiet(player) or _in_talk(player) or player.captive or (_since_line_s < LESSON_GAP_S and due != MeterLessons.SPENT):
		return &""
	_lessons.said(due)
	_hints_said[_hint_key(peer_id, due, _lesson_place(due))] = true
	return due


func _lesson_said(key: StringName, peer_id: int) -> bool:
	return _said(peer_id, key, _lesson_place(key))


# Where a lesson counts as said: the island, or the whole run.
func _lesson_place(key: StringName) -> int:
	return _island_number() if MeterLessons.EACH_ISLAND.has(key) else 0


## lo-que-te-cura (survival-meters "A wound is said"): the line for a wound or sickness that has just
## started on `player` (from the synced statuses, so every peer says it over the same player). With its
## cure in a bag this peer knows, the line names it, each time; without, what cures it or how it passes:
## a burn each time (quemao; a plant's in its own words), the others once an island. One that starts while the player cannot speak is
## said once they can, if it is still on; la-ultima-lectura: and the sun's burn once the stroke that came with it has
## passed. "" otherwise.
func _wound_key(peer_id: int, player: PlayerBody) -> StringName:
	var due: StringName = &""
	for wound: StringName in WOUND_KEYS:
		var status: DataEnums.Status = WOUND_KEYS[wound]
		var on: bool = player.meters.sunstroke if wound == SUNSTROKE_KEY else player.meters.has_status(status)
		var mark: String = "%d/%s" % [peer_id, wound]
		if not on:
			_wounds_said.erase(mark)
			continue
		if wound == BURNT_KEY and player.meters.sunstroke and not burnt_by_a_plant(player.meters):
			continue
		if due != &"" or _wounds_said.has(mark) or _quiet(player, true) or (PATIENT_WOUNDS.has(wound) and _in_talk(player)):
			continue
		_wounds_said[mark] = true
		var cure: StringName = cure_key(player, status)
		if cure != &"":
			due = cure
		elif wound == BURNT_KEY:
			due = BURNT_NIGHT_KEY if _is_night() else wound
			if burnt_by_a_plant(player.meters):
				due = SAP_KEY
		elif not _said(peer_id, wound, _island_number()):
			_hints_said[_hint_key(peer_id, wound, _island_number())] = true
			due = wound
	return due


# una-mata-no-es-el-sol: a burn already on when this screen first meets `player` (a run taken up again, a
# friend found on joining) was said when it began, and by now nobody can tell whose it was.
func _pass_over_burn(peer_id: int, player: PlayerBody) -> void:
	if player.meters.has_status(WOUND_KEYS[BURNT_KEY]):
		_wounds_said["%d/%s" % [peer_id, BURNT_KEY]] = true


## una-mata-no-es-el-sol: whether the burn now on `meters` is a plant's (the guao, a manchineel's drip).
static func burnt_by_a_plant(meters: SurvivalMeters) -> bool:
	return meters.has_status(DataEnums.Status.SUNBURN) and meters.burn_left_s > 0.0 \
			and meters.burn_left_s < meters.tuning.sunburn_s * SUN_SHARE


## lo-que-te-cura: the line set naming the thing in `player`'s bag that cures `status`, or "" (also for
## a plant the party does not know yet).
static func cure_key(player: PlayerBody, status: DataEnums.Status) -> StringName:
	# a-bordo-no: at sea nothing in the bag can be used, so it is no cure there; nor with tied hands (al-caido-lo-suyo).
	if player.inventory == null or status == DataEnums.Status.NONE or player._departed() or player.captive:
		return &""
	for item_id: StringName in CURE_KEYS:
		if player.inventory.count_id(item_id) < 1:
			continue
		var item: ItemData = player.inventory.item_for(item_id)
		# A plant the party has not named stays unnamed (fruta-roja).
		if _cures(item, status) and not PlantLooks.hides(item, player):
			return CURE_KEYS[item_id]
	return &""


static func _cures(item: ItemData, status: DataEnums.Status) -> bool:
	if item == null:
		return false
	for action: ItemUseData in item.uses:
		if action == null:
			continue
		for effect: EffectData in action.effects:
			if effect != null and effect.kind == EffectData.Kind.CURE_STATUS and effect.status == status:
				return true
	return false


## What is taking `meters`' health now because it ran out: DRY_KEY (thirst, the faster), STARVED_KEY,
## or "" while there is some of both.
static func draining_of(meters: SurvivalMeters) -> StringName:
	if meters.thirst <= 0.0:
		return DRY_KEY
	return STARVED_KEY if meters.hunger <= 0.0 else &""


# The line for what has just started to kill `player`, once each time it runs out.
func _draining_key(peer_id: int, player: PlayerBody) -> StringName:
	var now: StringName = draining_of(player.meters)
	if now == &"":
		_draining_said.erase(peer_id)
		return &""
	if _draining_said.get(peer_id, &"") == now or _quiet(player):
		return &""
	_draining_said[peer_id] = now
	return now


## agua-dulce (ui-shell "Spoken water know-how"): the line that tells `player` how to make water with
## what they carry, each due once per island (the rain line once per squall warning): RAIN_HINT_KEY in
## a squall's warning with the packed catcher in the bag; STILL_HINT_KEY thirsty with a nailon and a
## jug and no still standing, with sun for one (el-destilador-a-su-hora), on ground that takes one and is not going under
## and never more often in a run than it has ways (la-ultima-lectura); DISTIL_HINT_KEY thirsty near a lit fire with a
## jug and the pot (carried or standing on that fire). "" when none is due or the player cannot speak now. A peer reads
## the bag it knows (its own player's; every bag on the host). habla-claro: the last two wait for land, where the sun
## and the sand to build on are.
func _know_how_key(peer_id: int, player: PlayerBody) -> StringName:
	var warned: bool = _squall_warned()
	if not warned:
		_rain_said.clear()
	if _quiet(player) or player.inventory == null or _in_talk(player) or player.captive:
		return &""
	var bag: Inventory = player.inventory
	# A catcher stands on the ground too (el-destilador-a-su-hora): aboard the raft there is nowhere to set it up.
	if warned and not _rain_said.has(peer_id) and bag.count_id(CATCHER_KIT_ID) > 0 and not session.off_island(peer_id) and _ground_takes(player, CATCHER_RECIPE_ID):
		_rain_said[peer_id] = true
		return RAIN_HINT_KEY
	if player.meters.thirst >= tuning.hint_thirst or bag.count_id(JUG_ID) <= 0 or session.off_island(peer_id):
		return &""
	var island: int = _island_number()
	if bag.count_id(NAILON_ID) > 0 and not _said(peer_id, STILL_HINT_KEY, island) and not _still_standing() \
			and _sun_for_a_still(peer_id, player) and not _going_under() and _has_ways_left(STILL_HINT_KEY, player):
		_hints_said[_hint_key(peer_id, STILL_HINT_KEY, island)] = true
		return STILL_HINT_KEY
	if not _said(peer_id, DISTIL_HINT_KEY, island) and _pot_fire_near(player, bag.count_id(POT_ID) > 0):
		_hints_said[_hint_key(peer_id, DISTIL_HINT_KEY, island)] = true
		return DISTIL_HINT_KEY
	return &""


func _is_night() -> bool:
	return session.sky != null and session.sky.clock.phase() == DataEnums.DayPhase.NIGHT


# Whether a squall is warned and not yet falling (the sky every peer holds).
func _squall_warned() -> bool:
	var sky: WorldSky = WeatherManager.sky if WeatherManager != null else null
	if sky == null or sky.weather == null or sky.weather.pending == null:
		return false
	return sky.weather.pending.id == RAIN_WEATHER_ID


# el-destilador-a-su-hora: whether weather that leaves a still with no sun is announced: a squall, the hurricane
# (which also carries the still off, with its jug and its nailon) or a bank of fog.
func _sunless_warned() -> bool:
	var sky: WorldSky = WeatherManager.sky if WeatherManager != null else null
	var pending: WeatherData = sky.weather.pending if sky != null and sky.weather != null else null
	return pending != null and (pending.rain or not pending.direct_sun)


# The island the run is on, as a key: every island loads a fresh terrain, so its instance id changes
# with each landing (no class reference to IslandTravel here: it preloads the island scene, and the
# island scene's HUD reaching back to it would load that scene empty).
func _island_number() -> int:
	return session.terrain.get_instance_id() if session != null and session.terrain != null else 0


func _hint_key(peer_id: int, key: StringName, island: int) -> String:
	return "%d/%s/%d" % [peer_id, key, island]


func _said(peer_id: int, key: StringName, island: int) -> bool:
	return _hints_said.has(_hint_key(peer_id, key, island))


# el-destilador-a-su-hora: whether a still set up here and now would drip: ashore and out of the water, by day,
# with no rain, fog or grey sky, and no squall, hurricane or fog on its way, on ground that takes one (not the
# buoy's steel). Until then the tip waits, and is said once it does (still thirsty, that is).
func _sun_for_a_still(peer_id: int, player: PlayerBody) -> bool:
	if session.off_island(peer_id) or player.movement_state in [MovementStep.Move.SWIM, MovementStep.Move.FLOAT, MovementStep.Move.DIVE]:
		return false
	if _sunless_warned() or not _ground_takes(player, STILL_RECIPE_ID):
		return false
	var level: int = session.sky.norte if session.sky != null else 0
	return SolarStill.sun_out(session.climate, level, NorteTuning.standard())


# Whether what the recipe `id` builds may stand where `player` does.
func _ground_takes(player: PlayerBody, id: StringName) -> bool:
	var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
	if recipe == null or player.terrain == null:
		return true
	return SitePlacer.ground_fits(player.cell(), recipe, player.terrain, [] as Array[Vector2])


# Whether a solar still stands on the island now.
func _still_standing() -> bool:
	return not get_tree().get_nodes_in_group(SolarStill.GROUP).is_empty() if is_inside_tree() else false


# la-ultima-lectura: whether the island is the last bar, which the tide takes before a still has dripped a cup.
func _going_under() -> bool:
	var tide := TideKeeper.of(session)
	return tide != null and tide.bar_floods


# la-ultima-lectura: whether `player` has spoken from the common set `key` fewer times this run than it has lines,
# and one of them is not yet among what this peer's player has heard: a run left for later and taken up again keeps
# that, not the count.
func _has_ways_left(key: StringName, player: PlayerBody) -> bool:
	if VoiceTurns.times(session.world_state, player.look_slot, CONTENT_ID, CONTENT_ID, key, GameState.content) >= lines.count(key):
		return false
	var recuerdos := RecuerdosKeeper.of(session)
	var heard: PackedStringArray = recuerdos.heard() if recuerdos != null else PackedStringArray()
	return lines.pool(key).any(func(line: DialogueLineData) -> bool: return not heard.has(String(line.id)))


# Whether a lit fire stands within the tuning's tiles of `player` with a pot on it, or any pot at
# all when `carries_pot`.
func _pot_fire_near(player: PlayerBody, carries_pot: bool) -> bool:
	if not is_inside_tree():
		return false
	var reach_px: float = tuning.hint_fire_tiles * PlayerBody.TILE_SIZE
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire == null or fire.global_position.distance_to(player.global_position) > reach_px:
			continue
		var pot := fire.get_node_or_null(NodePath(Caldero.NODE_NAME)) as Caldero
		if carries_pot or (pot != null and pot.mounted):
			return true
	return false


## el-recomendado: the line sets `player` speaks from: their background's own dialogue when it has
## one (`Oficio.voice_of`) and that dialogue has lines, else the common ones.
func lines_of(player: PlayerBody) -> DeathLines:
	var voice_id: StringName = Oficio.voice_of(player)
	if voice_id.is_empty():
		return lines
	if not _own_lines.has(voice_id):
		_own_lines[voice_id] = DeathLines.from_catalog(GameState.content, voice_id)
	return _own_lines[voice_id]


## The place in the set `key` of `spoken` where `player`'s turns begin: where the host's profile says the set
## goes on (el-cuerpo-no-se-repite, VoiceTurns), or the run's seed in a run with no such word; and the
## player's look slot on from there (VoiceTurns.apart). So every peer picks the same line (but where two friends speak at once: VoiceTurns.turn) and two players do not
## start on the same one, nor come to it when one of them has spoken more often (VoiceTurns.turn steps over a friend's
## last line, where the set has one to spare).
func first_of(spoken: DeathLines, key: StringName, player: PlayerBody) -> int:
	var start: int = VoiceTurns.start_of(session.world_state.get(VoiceTurns.STATE_KEY), CONTENT_ID, dialogue_of(spoken, player), key, GameState.content)
	return (start if start >= 0 else int(session.world_state.get("run_seed", 0))) + VoiceTurns.apart(player.look_slot, spoken.count(key))


## The dialogue `spoken`, one of `lines_of(player)`'s, was read from.
func dialogue_of(spoken: DeathLines, player: PlayerBody) -> StringName:
	return CONTENT_ID if spoken == lines else Oficio.voice_of(player)


## The MeterVoice that watches `player`, or null before its first frame.
func voice_of(player: PlayerBody) -> MeterVoice:
	return _voices.get(player)


## Lets `bubble`'s label wrap at `width` pixels at most, kept centred over the speaker; the bubble places
## itself by the label's height, so a line of several rows grows upwards.
static func wrap_bubble(bubble: SpeechBubble, width: float) -> void:
	if bubble == null or bubble.label == null or width <= 0.0:
		return
	bubble.fit(width)


# de-uno-en-uno: this screen's own player first, then the others in their order.
func _in_turn() -> Array[int]:
	var peers: Array[int] = []
	peers.assign(session.peer_ids())
	if peers.has(local_peer):
		peers.erase(local_peer)
		peers.push_front(local_peer)
	return peers


# de-uno-en-uno (ui-shell "Friends complain one at a time"): whether somebody beside `player` is speaking.
# This screen's own player waits for nobody.
func _waits_a_turn(player: PlayerBody) -> bool:
	if player == session.body(local_peer):
		return false
	var reach_px: float = tuning.turn_tiles * PlayerBody.TILE_SIZE
	return session.peer_ids().any(func(peer_id: int) -> bool:
		var friend := session.body(peer_id)
		return friend != null and friend != player and friend.has_node(NodePath(CoopSession.BUBBLE_NAME)) \
			and friend.is_visible_in_tree() and friend.global_position.distance_to(player.global_position) <= reach_px)


# un-texto-a-la-vez: whether somebody is talking to `player` on this screen.
func _in_talk(player: PlayerBody) -> bool:
	return player == session.body(local_peer) and OwnVoice.in_talk(session)


# Whether `player` cannot speak now: down, hidden (at sea, staged), asleep, already speaking, beside a friend who
# is speaking, or held. `cuts_in`: what they say now does not wait for a line that waited its own turn.
# primero-lo-que-pasa: nor does anybody on this screen while the storm is seen to come in and its own line is still to be
# said: a joke about thirst lay over the raft it took.
func _quiet(player: PlayerBody, cuts_in: bool = false) -> bool:
	var meters: SurvivalMeters = player.meters
	var asleep: bool = player.rest_state != 0 and player.rest_state != PlayerBody.REST_TABLE
	# te-llevan-preso: whoever the guard is taking is not where their body waits.
	# la-ultima-mirada: nor does anybody speak while they fall into the sea.
	var falls: bool = _overboard_s.get(session.peer_of(player), INF) < tuning.overboard_s
	return held or asleep or falls or meters.downed or meters.last_stand or player.led_away or not player.is_visible_in_tree() \
		or _speaking(player, cuts_in) or _waits_a_turn(player) or HurricaneWatch.owes(session)


# acaba-de-decirlo: whether `player` has a line over their head. A wound (`cuts_in`) goes over one that waited
# its turn (the sky, the tide), and that one is said again after it (CoopSession.show_bubble).
func _speaking(player: PlayerBody, cuts_in: bool) -> bool:
	var up := player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return up != null and not (cuts_in and up.in_turn)
