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

## A line was put over `peer_id`'s player: its set's key and the line's id.
signal line_spoken(peer_id: int, key: StringName, line_id: StringName)

const CONTENT_ID: StringName = &"meter_voices"
const TUNING_PATH: String = "res://resources/meter_voice_tuning.tres"
## la-orilla: the water's line sets in the same dialogue.
const SWIM_KEY: StringName = &"swim_first"
const WINDED_KEY: StringName = &"winded"

var session: CoopSession = null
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
# el-recomendado: dialogue id -> its line sets, read once.
var _own_lines: Dictionary[StringName, DeathLines] = {}


func bind(run_session: CoopSession) -> void:
	session = run_session
	if lines == null:
		lines = DeathLines.from_catalog(GameState.content, CONTENT_ID)


func _process(delta: float) -> void:
	tick(delta)


## One drawn frame over every player of the session.
func tick(delta: float) -> void:
	if not is_instance_valid(session) or tuning == null or lines == null:
		return
	# Untyped: a freed body cannot be assigned to a typed loop variable.
	var gone: bool = false
	for player: Variant in _voices.keys():
		gone = gone or not is_instance_valid(player)
	if gone:
		# A typed dictionary cannot erase a freed key: keep the living ones in a new one.
		var kept: Dictionary[PlayerBody, MeterVoice] = {}
		for player: Variant in _voices.keys():
			if is_instance_valid(player):
				kept[player as PlayerBody] = _voices[player]
		_voices = kept
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player == null or player.meters == null:
			continue
		var voice: MeterVoice = _voices.get(player)
		if voice == null:
			voice = MeterVoice.new(tuning)
			_voices[player] = voice
		var meters: SurvivalMeters = player.meters
		if meters.dead:
			voice.reset()
			continue
		var key: StringName = _water_key(peer_id, player)
		if key == &"":
			key = voice.observe(MeterVoice.read(meters), _quiet(player), delta)
		if key == &"":
			continue
		# el-recomendado: a background with a voice of its own speaks from its own dialogue.
		var spoken: DeathLines = lines_of(player)
		if spoken.count(key) == 0:
			spoken = lines
		var nth: int = voice.said_counts.get(key, 1) - 1
		var line := spoken.line_for(key, pick_seed(player), nth) if spoken.count(key) > 0 else null
		if line == null:
			continue
		var bubble := session.show_bubble(player, DeathLines.text(line, CoopSession.locale_of(session)), null, tuning.show_s)
		wrap_bubble(bubble, tuning.wrap_px)
		line_spoken.emit(peer_id, key, line.id)


## la-orilla (first-time player review, 2026-12-12): the water's two lines, each due once: SWIM_KEY
## the first time a player swims in a run ("swimming tires"), WINDED_KEY when they run dry in the
## water and float (said again only after they got their breath back). "" when neither is due.
func _water_key(peer_id: int, player: PlayerBody) -> StringName:
	if not player.winded:
		_winded_said.erase(peer_id)
	if _quiet(player):
		return &""
	if player.winded and not _winded_said.has(peer_id):
		_winded_said[peer_id] = true
		return WINDED_KEY
	if player.movement_state == MovementStep.Move.SWIM and not _swam.has(peer_id):
		_swam[peer_id] = true
		return SWIM_KEY
	return &""


## el-recomendado: the line sets `player` speaks from: their background's own dialogue when it has
## one (`Oficio.voice_of`) and that dialogue has lines, else the common ones.
func lines_of(player: PlayerBody) -> DeathLines:
	var voice_id: StringName = Oficio.voice_of(player)
	if voice_id.is_empty():
		return lines
	if not _own_lines.has(voice_id):
		_own_lines[voice_id] = DeathLines.from_catalog(GameState.content, voice_id)
	return _own_lines[voice_id]


## The seed `player`'s lines are picked from: the run's seed and the player's look slot, so every
## peer picks the same variant and two players do not start on the same one.
func pick_seed(player: PlayerBody) -> int:
	return int(session.world_state.get("run_seed", 0)) + player.look_slot


## The MeterVoice that watches `player`, or null before its first frame.
func voice_of(player: PlayerBody) -> MeterVoice:
	return _voices.get(player)


## Lets `bubble`'s label wrap at `width` pixels, kept centred over the speaker; the bubble places
## itself by the label's height, so a line of several rows grows upwards.
static func wrap_bubble(bubble: SpeechBubble, width: float) -> void:
	if bubble == null or bubble.label == null or width <= 0.0:
		return
	var label: Label = bubble.label
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position.x = -width / 2.0
	label.size.x = width
	label.custom_minimum_size.x = width


# Whether `player` cannot speak now: down, hidden (at sea, staged), already speaking, or held.
func _quiet(player: PlayerBody) -> bool:
	var meters: SurvivalMeters = player.meters
	return held or meters.downed or meters.last_stand or not player.is_visible_in_tree() \
		or player.has_node(NodePath(CoopSession.BUBBLE_NAME))
