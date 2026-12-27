class_name PeopleRig
extends RefCounted
## What the people changes' tests share (trade, el-chivato, el-lanchero, candado-de-domino): a
## 1-player offline shell put on an island of the journey, a talk as the host's hold ends it, and
## the checks every handwritten dialogue file passes.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"
## Words the Cuban voice does not use where its contraction exists (CLAUDE.md "Cuban speech").
const TEXTBOOK: Array[String] = [" para ", " nada ", " todo ", " todos ", " está ", " estoy "]

var test: GutTest
var settings_path: String


func _init(of_test: GutTest, tag: String) -> void:
	test = of_test
	settings_path = UserTmp.path("%s_settings.cfg" % tag)


func before() -> void:
	forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after() -> void:
	test.get_tree().paused = false
	WeatherManager.stop()
	WeatherManager.sky.set_norte(0)
	NetManager.leave()
	forget()


func forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## A solo run in the shell: exactly one player, offline, no creatures, the player's own input off,
## and empty hands: the background's kit (oficio-cierto) is taken back, because the people tests
## count what the player holds.
func shell(run_seed: int = 7) -> GameShell:
	var made := SHELL_SCENE.instantiate() as GameShell
	made.settings_path = settings_path
	made.seed_source = func() -> int: return run_seed
	test.add_child_autofree(made)
	(made.screen as TitleScreen).solo_requested.emit()
	empty_hands(made.session.body(1))
	made.session.body(1).player_input.enabled = false
	made.island.with_creatures = false
	return made


## Travels `made` on to island number `index` of the journey along its main line (1 the sandbar, 2
## the coast cay, 3 to 5 the reefs, 6 the final bar), the libreta's arrival card put away.
func go_to(made: GameShell, index: int) -> void:
	while made.travel.history.current_index() < index:
		made.travel.travel(Journey.island_id(made.travel.history.current_index() + 1))
		await test.wait_process_frames(2)
	LibretaKeeper.of(made.session).card.clear()


## The host's completed hold on NPC `id`'s talk point by `body` (the solo player by default). The
## talk panel is closed early, so nothing follows it. Returns the line ids heard.
static func talk(made: GameShell, id: StringName, body: PlayerBody = null) -> Array[StringName]:
	var keeper := NpcKeeper.of(made.session)
	var player: PlayerBody = body if body != null else made.session.body(1)
	var npc := keeper.body_of(id)
	player.global_position = npc.global_position + Vector2(8.0, 0.0)
	keeper.last_heard = []
	npc.interactable.use(player)
	var heard: Array[StringName] = keeper.last_heard.duplicate()
	keeper.panel.close()
	return heard


## vente-conmigo: `player`, who has just talked to `standing`, a rescued balsero, says "Vente conmigo" to
## the question the talk ended with. Returns whether the host took it. Whoever plays here has heard them out
## first (que-cuadre: the words of somebody who joins stay on the screen), since the question comes after the last one.
static func say_yes(player: PlayerBody, standing: NpcBody) -> bool:
	var of_session := CoopSession.of(player)
	var keeper := NpcKeeper.of(of_session)
	var choices := keeper.choices
	var peer: int = of_session.peer_of(player)
	if peer == of_session.multiplayer.get_unique_id() and keeper.panel != null and is_instance_valid(keeper.panel):
		keeper.panel.close()
	return choices.decide(peer, standing.data.id, StringName(choices.offer_of(peer).get("line", &"")), &"come")


## Takes every stack out of `body`'s inventory (the background's kit with it).
static func empty_hands(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


## Puts `count` of `item_id` in `body`'s hand: added, and its slot selected as the strip would.
static func hold(body: PlayerBody, item_id: StringName, count: int = 1) -> void:
	body.inventory.add(item_id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == item_id:
			body.held_slot = index
			return


## Checks the dialogue `id`: every line has Spanish and English, soft lines both, spoken lines fit
## the talk panel, call lines (states starting "call_") fit a call window, trade answers fit the
## trade panel's two rows, nothing is said in digits, and the Spanish is spoken Cuban. A line a
## variant reuses (the same line in two entries) counts once.
func check_dialogue(id: StringName, speaker: StringName) -> int:
	var talk_data := GameState.content.get_entry(&"dialogue", id) as DialogueData
	test.assert_not_null(talk_data, "resources/dialogue/%s.tres" % id)
	if talk_data == null:
		return 0
	test.assert_eq(talk_data.npc_id, speaker)
	var seen: Dictionary[StringName, DialogueLineData] = {}
	var count: int = 0
	var digits := RegEx.create_from_string("[0-9]")
	for state: DialogueStateData in talk_data.states:
		var named: String = String(state.state)
		for line: DialogueLineData in state.lines:
			# la-esperanza: a state's variant may say some of the same lines (the same line, not a copy).
			if seen.get(line.id) == line:
				continue
			count += 1
			test.assert_false(seen.has(line.id), "%s is one line" % line.id)
			seen[line.id] = line
			test.assert_false(line.text_es.strip_edges().is_empty(), "%s has Spanish" % line.id)
			test.assert_false(line.text_en.strip_edges().is_empty(), "%s has English beside it" % line.id)
			test.assert_eq(line.text_es_soft.is_empty(), line.text_en_soft.is_empty(), "%s: a soft line has both languages" % line.id)
			for text: String in [line.text_es, line.text_en, line.text_es_soft, line.text_en_soft]:
				if text.is_empty():
					continue
				test.assert_null(digits.search(text), "%s says no number in digits: %s" % [line.id, text])
				if named.begins_with("call_"):
					for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
						Letra.size = size
						test.assert_lte(CallWindows.rows(text).size(), CallWindows.MAX_ROWS, "%s fits a call window, %s: %s" % [line.id, Letra.LABELS[size], text])
				elif named.begins_with("trade_"):
					test.assert_lte(TradePanel.wrapped(text).size(), TradePanel.ANSWER_LINES, "%s fits the trade panel: %s" % [line.id, text])
				elif named.ends_with("_notice"):
					test.assert_lte(text.length(), 80, "%s fits the notice row: %s" % [line.id, text])
				elif not named.ends_with("prompt"):
					test.assert_lte(ScenePanel.wrap_count(text), NpcTalkPanel.MAX_LINES, "%s fits the talk panel: %s" % [line.id, text])
			var spoken: String = " %s " % line.text_es.to_lower()
			for word: String in TEXTBOOK:
				test.assert_false(spoken.contains(word), "%s speaks Cuban, not textbook: '%s'" % [line.id, word.strip_edges()])
	return count
