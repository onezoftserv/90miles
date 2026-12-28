class_name NpcTalkPanel
extends Control
## The talk panel (first-voices "Talking to Ramón"): the capture scene's staged dialogue card
## (ScenePanel: the same card, portrait frame, name and text reveal at 40 chars/s) for a talk with
## a standing NPC, on the HUD of the player who talked and nobody else's. Nothing pauses and nothing
## is sent: the keeper hands it the lines the host chose and it paces them here. Each line stays
## the capture scene's hold (1 s plus 1 s per 15 characters, never less than its reveal plus 2 s);
## an interact press shows the whole line, and a second goes to the next. It closes after the last
## line, on pause, when the player walks more than LEAVE_PX away, is hit, goes down, lies down to rest or leaves, when a
## screen or the capture scene takes the HUD, or when the NPC goes. While it is open, and until
## interact is let go after it closes, the player's intent carries no interact press
## (`PlayerBody.hud_holds_interact`), as under a sign note. Its bottom sits above the inventory band.
## la-habladera: as the line shows, whoever says it is heard saying it on their instrument (Habladera); a press
## that shows the whole line hushes them.

signal opened
signal closed
## The talk ran to its last line and closed by itself (never on an early close): what follows a
## talk, like a trader's panel, waits for this.
signal finished

const WIDTH: float = ScenePanel.WIDTH
const LEFT: float = ScenePanel.LEFT
## The y the card's bottom sits on: above the inventory band (the prompt's own lower bound).
const BOTTOM: float = 298.0
const LARGE_RISE_PX: float = 16.0
const OVER_NOTICE_PX: float = 2.0
const PADDING: Vector2 = ScenePanel.PADDING
const LINE_HEIGHT: float = ScenePanel.LINE_HEIGHT
## The most lines a talk line may take; a data test holds every NPC line to it. The capture
## panel's own cap is 7 lines of the same width; a talk stays shorter so the world shows round it.
const MAX_LINES: int = 4
const PORTRAIT_SIZE: Vector2 = ScenePanel.PORTRAIT_SIZE
const FRAME_SIZE: Vector2 = ScenePanel.FRAME_SIZE
const TEXT_LEFT: float = ScenePanel.TEXT_LEFT
const TEXT_WIDTH: float = ScenePanel.TEXT_WIDTH
const KEY_FORMAT: String = "[%s]"
const INTERACT_ACTION: StringName = &"interact"
## Whose lines are told and not said: nobody talks.
const NARRATOR: StringName = &"narrator"
## The talk ends when the player is farther than this from the NPC (3 tiles).
const LEAVE_PX: float = 48.0
## So much health gone at once is a hit, and ends the talk.
const HIT_HEALTH: float = 2.0
## A press this soon after the panel opens is the hold that opened it: it skips nothing.
const SKIP_AFTER_S: float = 0.2

var session: CoopSession = null
var hud: RunHud = null
## ultima-vuelta: the language of its words, asked each time (unless one was set by hand): the pause menu may change it
## in the middle of a run.
var locale: String = "":
	get:
		return CoopSession.locale_of(session) if locale.is_empty() else locale
## Seconds since the current line was shown.
var elapsed_s: float = 0.0

var _npc: NpcData = null
var _speaker: Node2D = null
# que-cuadre: a speaker who joined the party has no place of their own any more: where the player stood then, and
# whether that one is still on the island.
var _read_from: Vector2 = Vector2.ZERO
var _is_here: Callable = Callable()
var _lines: Array[DialogueLineData] = []
var _index: int = -1
var _open: bool = false
var _open_s: float = 0.0
var _hold_s: float = 0.0
# la-habladera: the tune of the line on show and whose instrument it is said on.
var _saying: Habladera = null
var _voice: HablaVoice = null
# The body whose interact press this panel holds, until interact is let go.
var _held_body: PlayerBody = null
# la-cama-de-verdad: the health the player had a frame ago; below 0, not read yet.
var _health: float = -1.0
var _card: PanelContainer = PanelContainer.new()
var _frame: PanelContainer = PanelContainer.new()
var _portrait: TextureRect = TextureRect.new()
var _name: Label = Label.new()
var _text: Label = Label.new()
var _arrow: TextureRect = TextureRect.new()
var _key: Label = Label.new()
var _hud_text: HudText = HudText.load_default()


func _init() -> void:
	name = "NpcTalkPanel"
	# un-texto-a-la-vez: while it is open, what the player themselves has to say waits (OwnVoice).
	add_to_group(OwnVoice.TALK_GROUP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so the panel closes under the run menu.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_card.theme_type_variation = ScenePanel.CARD_VARIATION
	_frame.theme_type_variation = ScenePanel.FRAME_VARIATION
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP
	_portrait.size = PORTRAIT_SIZE
	_arrow.texture = ScenePanel.ARROW_TEXTURE
	_arrow.size = ScenePanel.ARROW_TEXTURE.get_size()
	_arrow.self_modulate = ScenePanel.ARROW_TINT
	for node: Control in [_card, _frame, _portrait, _name, _text, _arrow, _key]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(node)
	for label: Label in [_name, _text, _key]:
		label.theme_type_variation = ScenePanel.NAME_VARIATION if label == _name else ScenePanel.TEXT_VARIATION
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_key.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_layout(1)


## Follows `run_session`'s local player, on `run_hud` (null in a test with no HUD).
func bind(run_session: CoopSession, run_hud: RunHud = null) -> void:
	session = run_session
	hud = run_hud


## Plays `lines` as `npc` says them, standing at `speaker` (null: no distance check).
func play(npc: NpcData, lines: Array[DialogueLineData], speaker: Node2D = null) -> void:
	if lines.is_empty() or npc == null:
		return
	var was_open: bool = _open
	_npc = npc
	_speaker = speaker
	_is_here = Callable()
	_lines = lines
	_index = -1
	_open = true
	_open_s = 0.0
	_health = -1.0
	_hold()
	_name.text = npc.get_display_name(locale)
	_portrait.texture = NpcBody.portrait_of(npc)
	_next()
	visible = true
	if not was_open:
		HudPop.play(self, HudPop.SLIDE, Vector2.DOWN)
		opened.emit()


func close() -> void:
	if not _open:
		return
	_open = false
	# primero-lo-que-pasa: not as they lie down: the picture that darkens would keep the copy half way.
	if _body() == null or _body().rest_state == 0:
		HudGhost.leave(self, Vector2.DOWN)
	visible = false
	_lines = []
	_index = -1
	closed.emit()


func is_open() -> bool:
	return _open


## la-ultima-lectura: whose talk it is (an NpcData id), or "" while closed.
func talker_id() -> StringName:
	return _npc.id if _open and _npc != null else &""


## la-gente-tambien: the NPC whose words are coming out now (their body moves its hands): none once the line
## is all said, and none for the narrator's lines and the player's own.
func talking_id() -> StringName:
	if not _open or _npc == null or _index < 0 or _index >= _lines.size() or revealed_chars() >= _text.text.length():
		return &""
	var said_by: StringName = _lines[_index].speaker_id
	if said_by.is_empty() or said_by == _npc.id:
		return _npc.id
	var other: NpcData = voice_of(_lines[_index], _npc)
	return other.id if other != _npc else &""


## The speaker's name, the line on show and its id; "" while closed.
func shown_name() -> String:
	return _name.text if _open else ""


func shown_text() -> String:
	return _text.text if _open else ""


func shown_id() -> StringName:
	return _lines[_index].id if _open and _index >= 0 and _index < _lines.size() else &""


func shown_portrait() -> Texture2D:
	return _portrait.texture if _open else null


## The characters of the current line revealed now: 40 a second, all of them at the end.
func revealed_chars() -> int:
	return mini(floori(elapsed_s * CaptureScene.REVEAL_CHARS_PER_S), _text.text.length())


## The seconds the current line stays without a press.
func hold_s() -> float:
	return _hold_s


## The card's rectangle in the HUD. (Not named `card_rect`: RunHud takes a piece with that and
## `is_showing` for a paper card over its top rows, and this card sits at the bottom.)
func panel_rect() -> Rect2:
	return Rect2(_card.position, _card.size)


## An interact press: the whole line shows, or (already shown) the next line comes.
func press() -> void:
	if not _open:
		return
	if revealed_chars() < _text.text.length():
		elapsed_s = float(_text.text.length()) / CaptureScene.REVEAL_CHARS_PER_S
		_text.visible_characters = -1
		_saying.hush()
	else:
		_next()


func _process(delta: float) -> void:
	step(delta)


## One frame: reveals more of the line, goes to the next when its hold is over, and closes when
## the talk may not go on.
func step(delta: float) -> void:
	if _held_body != null and not _open and not Input.is_action_pressed(INTERACT_ACTION):
		_let_go()
	if not _open:
		return
	if not _may_stay_open() or _was_hit():
		close()
		return
	_open_s += delta
	elapsed_s += delta
	if elapsed_s >= _hold_s:
		_next()
		if not _open:
			return
	_text.visible_characters = revealed_chars()
	_voice.say(_saying.due(elapsed_s * CaptureScene.REVEAL_CHARS_PER_S))
	PortraitTalk.show_on(_portrait, _text.text, revealed_chars(), elapsed_s)
	var revealed: bool = revealed_chars() >= _text.text.length()
	var lit: bool = HurtCues.reduce_flashes or fposmod(elapsed_s, ScenePanel.ARROW_ON_S + ScenePanel.ARROW_OFF_S) < ScenePanel.ARROW_ON_S
	_arrow.visible = revealed and lit
	_key.visible = revealed
	var device: InputLabels.Device = hud.device if hud != null else InputLabels.Device.KEYBOARD
	_key.text = KEY_FORMAT % InputLabels.label_for(INTERACT_ACTION, device, _hud_text, locale)


# Pause and interact first, before the pause menu and before anything else takes the press.
func _input(event: InputEvent) -> void:
	if not _open or event.is_echo() or PlayerInput.is_to_get_up(event, _body()):
		return
	if not event.is_action_pressed(INTERACT_ACTION) and InputLabels.closes(event):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(INTERACT_ACTION):
		if _open_s >= SKIP_AFTER_S:
			press()
		get_viewport().set_input_as_handled()


func _next() -> void:
	_index += 1
	if _index >= _lines.size():
		close()
		finished.emit()
		return
	elapsed_s = 0.0
	# la-farera (npcs-dialogue "Another voice in a talk"): a line spoken by another NPC shows under them.
	var voice: NpcData = voice_of(_lines[_index], _npc)
	_name.text = voice.get_display_name(locale)
	_portrait.texture = NpcBody.portrait_of(voice)
	_text.text = DeathLines.text(_lines[_index], locale)
	_text.visible_characters = 0
	_saying = Habladera.of(_text.text, _lines[_index].emotion)
	_voice = _voice_for(_lines[_index], voice)
	# The hold of the Spanish text, as the capture scene's, whatever this peer reads.
	_hold_s = CaptureScene.hold_s(Habla.said(_lines[_index].text_es, false))
	for label: Label in [_name, _text, _key]:
		Letra.dress(label)
	_layout(clampi(ScenePanel.wrap_count(_text.text), 1, MAX_LINES + (ScenePanel.EXTRA_LARGE_LINES if Letra.is_large() else 0)))


## la-farera: who says `line` in a talk with `npc`: the NPC of the catalog its speaker names when that
## is another NPC; else `npc` (its own lines, the narrator's and the player's).
static func voice_of(line: DialogueLineData, npc: NpcData) -> NpcData:
	if line == null or line.speaker_id.is_empty() or npc == null or line.speaker_id == npc.id or GameState.content == null:
		return npc
	var other := GameState.content.get_entry(&"npcs", line.speaker_id) as NpcData
	return other if other != null else npc


# la-habladera: the instrument `line` is said on: this peer's own player's for a line of theirs, nobody's for the
# narrator's, `who`'s for the rest.
func _voice_for(line: DialogueLineData, who: NpcData) -> HablaVoice:
	if line.speaker_id == NARRATOR:
		return HablaVoice.new()
	if line.speaker_id == CaptureScene.PLAYER_SPEAKER:
		return HablaVoice.of(_body())
	return HablaVoice.of_npc(who)


## que-cuadre: `speaker`, whose words are on show, is about to leave their place for good but not the player (they
## joined the party): the talk closes no more as they go, but as the player walks off, or once `is_here` says that they
## have left the island.
func go_on_without(speaker: Node2D, is_here: Callable) -> void:
	if speaker == null or _speaker != speaker:
		return
	_speaker = null
	_is_here = is_here
	_read_from = _body().global_position if _body() != null else speaker.global_position


func _may_stay_open() -> bool:
	if hud != null and (not is_instance_valid(hud) or not hud.input_open()):
		return false
	if session != null and session.capture != null and session.capture.playing:
		return false
	var body := _body()
	if body == null:
		return hud == null
	# primero-lo-que-pasa: nor over closed eyes, where it would take the press that gets them up.
	if body.downed or body.left_island or body.meters.dead or body.rest_state != 0:
		return false
	if _is_here.is_valid():
		return _is_here.call() == true and _read_from.distance_to(body.global_position) <= LEAVE_PX
	if _speaker == null:
		return true
	return is_instance_valid(_speaker) and _speaker.is_inside_tree() and NpcBody.gap(_speaker, body.global_position) <= LEAVE_PX


# la-cama-de-verdad: whether something has just hit the player: they must see it and move, not read on. What
# drains slowly (thirst, a burn) ends no talk.
func _was_hit() -> bool:
	var body := _body()
	if body == null:
		return false
	var before: float = _health
	_health = body.meters.health
	return before >= 0.0 and _health <= before - HIT_HEALTH


func _body() -> PlayerBody:
	if session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return null
	return session.body(session.multiplayer.get_unique_id())


# The card, as ScenePanel's: the name row, `lines` text lines and a cue row, its bottom on BOTTOM.
func _layout(lines: int) -> void:
	var row: float = Letra.row_px()
	var height: float = maxf(PADDING.y * 2.0 + row * (lines + 2) + 2.0, FRAME_SIZE.y + PADDING.y * 2.0)
	# comodidad: large notices take two taller rows under the card.
	var bottom: float = BOTTOM - (LARGE_RISE_PX if Letra.is_large() else 0.0)
	# la-jaba-dice-que-no: on a phone, whose letters are large, clear of a notice of two rows.
	if TouchNames.on:
		bottom = minf(bottom, HudNotice.two_rows_y() - OVER_NOTICE_PX)
	var top := Vector2(LEFT, bottom - height)
	_card.position = top
	_card.size = Vector2(WIDTH, height)
	_frame.position = top + PADDING
	_frame.size = FRAME_SIZE
	_portrait.position = _frame.position + (FRAME_SIZE - PORTRAIT_SIZE) / 2.0
	_name.position = top + Vector2(TEXT_LEFT, PADDING.y)
	_name.size = Vector2(TEXT_WIDTH, row)
	_text.position = top + Vector2(TEXT_LEFT, PADDING.y + row + 2.0)
	_text.size = Vector2(text_px(_text.text, lines), row * lines)
	var bottom_right := Vector2(LEFT + WIDTH - PADDING.x, bottom - PADDING.y)
	_arrow.position = bottom_right - _arrow.size - Vector2(0.0, 1.0)
	_key.size = Vector2(ScenePanel.KEY_WIDTH_PX, row)
	_key.position = Vector2(_arrow.position.x - 2.0 - _key.size.x, bottom_right.y - row)


## con-ojos-frescos: as wide as `words` need for the `lines` rows they take, so none holds one short word. Words that
## fill their rows to the end keep the whole width.
static func text_px(words: String, lines: int) -> float:
	var wide: float = Letra.label_px(words, TEXT_WIDTH)
	return wide if Letra.wrap(words, wide - Letra.width_px(" ")).size() <= lines else TEXT_WIDTH


func _hold() -> void:
	var body := _body()
	if _held_body != body:
		_let_go()
	_held_body = body
	if body != null:
		body.hold_interact(self)


func _let_go() -> void:
	if is_instance_valid(_held_body):
		_held_body.release_interact(self)
	_held_body = null
