extends GutTest
## la-botija with exactly 1 player, offline, through the game shell (crafting-inventory "The botija",
## "A meter effect for the players nearby"; audio "A noise with a sound is heard on every screen";
## inventory-hud "Effect line"). The lone player blows the botija beside a lit fire on the sandbar: their
## morale rises by 5 once a day, the note is an 8-tile noise on the bus every time and their own screen
## plays the botija's note once a note, and the jug stays in the bag; the next day it lifts them again.
## With no fire within 2 tiles the HUD says a fire is needed, and nothing happens. A lone Músico gains
## 10. Nothing needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BOTIJA: StringName = &"botija"
const NOTE: StringName = &"botija_note"
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_la_botija_solo_settings.cfg")
var shell: GameShell = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	shell = null
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run on the sandbar as `background`, the lone player's input off, no creatures, a botija in the
# bag and morale at 50.
func _run(background: StringName = &"pescador") -> PlayerBody:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	shell.island.with_creatures = false
	var body := shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.inventory.add(BOTIJA, 1)
	body.meters.morale = 50.0
	return body


# A lit fire `tiles` east of `body` (the fire group is what a lit fire's reach reads).
func _fire_beside(body: PlayerBody, tiles: float) -> Node2D:
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	shell.session.add_child(fire)
	fire.global_position = body.global_position + Vector2(tiles * TILE, 0.0)
	return fire


func _sounds() -> CreatureSounds:
	return shell.hud.get_node_or_null(^"CreatureSounds") as CreatureSounds


func _notes() -> int:
	return _sounds().played.count(NOTE)


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_solo_a_note_at_the_fire_lifts_once_a_day_and_always_sounds() -> void:
	var body: PlayerBody = await _run()
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_not_null(_sounds(), "the shell's cues")
	_fire_beside(body, 1.0)
	var events: WorldEvents = shell.session.events
	var noises: int = events.noise_count
	var slot: int = _slot_of(body, BOTIJA)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK, "a fire a tile away")
	assert_true(shell.session.use_for(CoopSession.HOST_ID, slot, 0, 0), "played")
	assert_eq(body.meters.morale, 55.0, "+5, the only player near")
	assert_eq(events.noise_count, noises + 1, "one noise")
	assert_eq(events.last_noise.source, BOTIJA)
	assert_eq(events.last_noise.radius_tiles, 8.0)
	assert_eq(events.last_noise.position, body.global_position, "at the player")
	assert_eq(_notes(), 1, "their own screen plays the note")
	assert_eq(body.inventory.count_id(BOTIJA), 1, "the jug stays in the bag")
	slot = _slot_of(body, BOTIJA)
	assert_true(shell.session.use_for(CoopSession.HOST_ID, slot, 0, 0), "played again: a note still sounds")
	assert_eq(body.meters.morale, 55.0, "no more morale that day")
	assert_eq(events.noise_count, noises + 2, "a second noise")
	assert_eq(_notes(), 2, "and a second note")
	WeatherManager.sky.clock.day += 1
	assert_true(shell.session.use_for(CoopSession.HOST_ID, _slot_of(body, BOTIJA), 0, 0))
	assert_eq(body.meters.morale, 60.0, "the next day, 5 again")


func test_solo_no_fire_no_note() -> void:
	var body: PlayerBody = await _run()
	_fire_beside(body, 3.0)
	var events: WorldEvents = shell.session.events
	var noises: int = events.noise_count
	var slot: int = _slot_of(body, BOTIJA)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "3 tiles is too far")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), "Hace falta un fuego al lado.")
	assert_false(shell.session.use_for(CoopSession.HOST_ID, slot, 0, 0), "refused")
	assert_eq(body.meters.morale, 50.0, "nothing moves")
	assert_eq(events.noise_count, noises, "no noise")
	assert_eq(_notes(), 0, "no note")
	assert_eq(body.inventory.count_id(BOTIJA), 1, "nothing spent")


func test_solo_a_lone_musico_plays_for_ten() -> void:
	var body: PlayerBody = await _run(&"musico")
	assert_eq(body.background_id, &"musico")
	_fire_beside(body, 2.0)
	var slot: int = _slot_of(body, BOTIJA)
	shell.hud.strip.refresh()
	assert_true(shell.session.use_for(CoopSession.HOST_ID, slot, 0, 0))
	assert_eq(body.meters.morale, 60.0, "5, and 5 more: the Músico is among the players near")
	assert_true(shell.session.use_for(CoopSession.HOST_ID, _slot_of(body, BOTIJA), 0, 0))
	assert_eq(body.meters.morale, 60.0, "once a day")


func test_solo_the_line_names_the_note() -> void:
	var body: PlayerBody = await _run()
	_fire_beside(body, 1.0)
	var use: ItemUseData = (GameState.content.get_entry(&"items", BOTIJA) as ItemData).uses[0]
	assert_eq(EffectLine.text(use, body, null, shell.hud.strip.text, "es"), "Ánimo +5 · Hace ruido")
