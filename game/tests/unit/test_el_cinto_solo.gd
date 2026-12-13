extends GutTest
## el-cinto with exactly 1 player, offline, through the game shell: the Ex-militar starts a run with
## his belt on, so his strip shows fourteen slots; full pockets refuse Quitarse with its line; with
## room in the bag it comes off and the strip goes back to twelve.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BELT: StringName = &"military_belt"

var settings_path: String = UserTmp.path("test_el_cinto_solo_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = &"ex_militar"
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	return shell


func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_solo_the_ex_militar_wears_his_belt_and_carries_two_more() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var body := shell.session.body(1)
	var belt: int = _slot_of(body, BELT)
	assert_gte(belt, 0, "the belt in his kit")
	assert_true(body.inventory.slots[belt].worn, "round his waist from the start")
	assert_eq(body.inventory.slots.size(), 14)
	shell.hud.strip.refresh()
	assert_eq(shell.hud.strip.slot_count(), 14, "the strip shows fourteen")
	assert_true(shell.hud.strip.strip_rect().position.x >= 0.0, "and still fits the screen")
	# Fill every slot: the belt stays on and says why.
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].is_empty():
			body.inventory.slots[i].item_id = &"rope"
			body.inventory.slots[i].count = 1
	body.inventory.changed.emit()
	assert_false(shell.session.use_for(1, belt, 0, 0), "Quitarse is refused")
	assert_eq(ItemUser.check(body, belt, 0), ItemUser.Reason.NOTHING_TO_DO)
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.NOTHING_TO_DO, belt, 0), "Lo que llevas en el cinto no cabe en otro lao.")
	body.inventory.take_stack(_slot_of(body, &"rope"))
	body.inventory.take_stack(_slot_of(body, &"rope"))
	assert_true(shell.session.use_for(1, belt, 0, 0), "with room in the bag it comes off")
	assert_eq(body.inventory.slots.size(), 12)
	await wait_process_frames(1)
	shell.hud.strip.refresh()
	assert_eq(shell.hud.strip.slot_count(), 12, "back to twelve")
