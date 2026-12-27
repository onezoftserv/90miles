extends GutTest
## en-la-mala (harsh review 2026-12-12, "the HUD fails at exactly the moment it is needed"), with
## exactly 1 player, offline: the Ánimo row keeps its name and the notice row says the new mark; the
## notice row ranks its lines (a refusal over an alert over news), one line waits and comes back; the
## island's raid warning keeps news behind it; the speech bubbles stay clear of the sunstroke blur;
## Picao, Envenenao and Quemao have icons.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const BUBBLE_SCENE: PackedScene = preload("res://scenes/ui/speech_bubble.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const P := HudNotice.Priority
const FRAME: float = 1.0 / 60.0
const STEP_S: float = 0.1


class FakeAudio:
	extends Node
	var played: Array[StringName] = []

	func play_sfx(id: StringName, _db_offset: float = 0.0) -> void:
		played.append(id)


var settings_path: String = UserTmp.path("test_en_la_mala_settings.cfg")
var tuning: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning
var net: NetHarness = null


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if net != null:
		net.teardown()
		net = null
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _notice() -> HudNotice:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	return notice


func _shell() -> GameShell:
	NetManager.start_solo()
	WeatherManager.stop()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	WeatherManager.sky.weather.rolls_enabled = false
	# la-travesia: the run opens on the libreta's card in the notice's place; it leaves first.
	for child: Node in shell.hud.get_children():
		if child.has_method(&"card_rect") and child.has_method(&"clear"):
			child.call(&"clear")
	return shell


# --- The Ánimo row keeps its name ---------------------------------------------------------------

func test_solo_the_animo_row_keeps_its_name_and_the_notice_says_the_mark() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var hud := shell.hud
	var me := shell.session.body(1)
	var row := hud.meters.bar_for(DataEnums.Meter.MORALE)
	me.meters.morale = 40.0
	await wait_process_frames(3)
	assert_eq(hud.meters.animo_veil().mark_text(), "Bajón", "the tier's word")
	assert_eq(row.label.text, "Ánimo", "the row still says what it is")
	assert_eq(hud.notice.shown_text(), "Ánimo: Bajón. Enciende candela o busca compañía.", "the notice row says the new mark, and what lifts it")
	assert_eq(hud.notice.shown_priority(), P.NEWS, "as news")
	hud.notice.clear()
	me.meters.morale = 100.0
	await wait_process_frames(3)
	assert_eq(hud.meters.animo_veil().mark_text(), "")
	assert_eq(hud.notice.shown_text(), "", "a lifted mark says nothing")
	me.meters.force_vision()
	await wait_process_frames(3)
	assert_eq(row.label.text, "Ánimo")
	# la-primera-pagina: they come from the sun, a mushroom or the rum, not from the meter, which is full.
	assert_eq(hud.notice.shown_text(), "'Tás viendo visiones: no to' lo que ves 'tá ahí.", "forced visions say what they do")


# --- One notice row, ranked ---------------------------------------------------------------------

func test_solo_news_waits_behind_an_alert() -> void:
	var notice := _notice()
	notice.show_line("Vienen los cangrejos.", 3.0, P.ALERT)
	notice.show_line("Le vas cogiendo la vuelta: Construcción 2", 2.0, P.NEWS)
	assert_eq(notice.shown_text(), "Vienen los cangrejos.", "the alert stays on show")
	assert_eq(notice.waiting_text(), "Le vas cogiendo la vuelta: Construcción 2", "the news waits")
	notice._process(3.0 + FRAME)
	assert_eq(notice.shown_text(), "Le vas cogiendo la vuelta: Construcción 2", "and shows once the row is free")
	assert_eq(notice.shown_priority(), P.NEWS)
	notice._process(2.0 + FRAME)
	assert_eq(notice.shown_text(), "", "for its own time")


func test_solo_a_refusal_shows_over_an_alert_and_the_alert_comes_back() -> void:
	var notice := _notice()
	notice.show_rest("Quita 20 de sed.")
	notice.show_line("Las nubes se 'tán poniendo pesa'ás pa'llá…", 4.0, P.ALERT)
	notice._process(1.0)
	notice.show_line("No puedes.")
	assert_eq(notice.shown_text(), "No puedes.", "the answer to the press shows at once")
	assert_eq(notice.waiting_text(), "Las nubes se 'tán poniendo pesa'ás pa'llá…", "the alert waits")
	notice._process(HudNotice.SHOW_S + FRAME)
	assert_eq(notice.shown_text(), "Las nubes se 'tán poniendo pesa'ás pa'llá…", "and comes back")
	notice._process(4.0 - FRAME)
	assert_eq(notice.shown_text(), "Las nubes se 'tán poniendo pesa'ás pa'llá…", "with its whole time again")
	notice._process(2.0 * FRAME)
	assert_eq(notice.shown_text(), "", "and no more")
	assert_eq(notice.rest_text(), "Quita 20 de sed.", "then the resting line")


func test_solo_a_newer_line_of_the_same_rank_replaces_the_old() -> void:
	var notice := _notice()
	notice.show_line("Te faltan materiales.")
	notice.show_line("No puedes.")
	assert_eq(notice.shown_text(), "No puedes.")
	assert_eq(notice.waiting_text(), "", "a stale refusal does not come back")
	notice.show_line("Receta nueva: soga", 2.0, P.NEWS)
	notice.show_line("Le vas cogiendo la vuelta: Pesca 2", 2.0, P.NEWS)
	assert_eq(notice.waiting_text(), "Le vas cogiendo la vuelta: Pesca 2", "the newer news waits in the one slot")


func test_solo_news_never_pushes_an_alert_out_of_the_slot() -> void:
	var notice := _notice()
	notice.show_line("Vienen los cangrejos.", 3.0, P.ALERT)
	notice.show_line("No puedes.")
	notice.show_line("Le vas cogiendo la vuelta: Pesca 2", 2.0, P.NEWS)
	assert_eq(notice.waiting_text(), "Vienen los cangrejos.", "the alert keeps the slot")


func test_solo_old_news_is_dropped() -> void:
	var notice := _notice()
	notice.show_line("Vienen los cangrejos.", 60.0, P.ALERT)
	notice.show_line("Le vas cogiendo la vuelta: Pesca 2", 2.0, P.NEWS)
	notice._process(HudNotice.WAIT_MAX_S + FRAME)
	assert_eq(notice.waiting_text(), "", "news that waited too long is gone")
	assert_eq(notice.shown_text(), "Vienen los cangrejos.")


func test_solo_a_line_is_dropped_on_show_or_waiting() -> void:
	var notice := _notice()
	notice.show_line("Vienen los cangrejos.", 3.0, P.ALERT)
	notice.show_line("No puedes.")
	assert_true(notice.has_line("Vienen los cangrejos."))
	notice.drop_line("Vienen los cangrejos.")
	assert_false(notice.has_line("Vienen los cangrejos."), "gone from the slot")
	notice.drop_line("No puedes.")
	assert_eq(notice.shown_text(), "", "and from the row")


# --- The raid warning holds news back -----------------------------------------------------------

# A solo run's host on the coast cay as island 3 with a raid gathered at its nest.
func _gathered_raid() -> Array:
	net = NetHarness.new(self)
	var host := net.add_host()
	var spawner := CreatureSpawner.new()
	spawner.stage = 1
	spawner.journey_index = 3
	host.add_child(spawner)
	spawner.setup(host, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	host.body(1).player_input.enabled = false
	host.body(1).global_position = IslandLayout.cell_center(spawner.built.solo_spawn)
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	while spawner.raid.state == RaidDirector.Stage.WAITING:
		spawner.raid.step(STEP_S)
	var notice := _notice()
	var warning := RaidWarning.new()
	var audio := FakeAudio.new()
	add_child_autofree(audio)
	warning.audio = audio
	add_child_autofree(warning)
	warning.set_process(false)
	warning.bind(host, notice, 1)
	return [host, warning, notice]


func test_solo_news_waits_while_the_raid_warning_stands() -> void:
	var parts: Array = _gathered_raid()
	var warning := parts[1] as RaidWarning
	var notice := parts[2] as HudNotice
	warning.step()
	var words: String = tuning.warning_line("es")
	assert_eq(notice.shown_text(), words, "the warning shows")
	notice.show_line("Le vas cogiendo la vuelta: Construcción 2", 2.0, P.NEWS)
	for i: int in 30:
		notice._process(STEP_S)
		warning.step()
		assert_eq(notice.shown_text(), words, "the warning stands over the news (%d)" % i)
	notice.show_line("No puedes.")
	assert_eq(notice.shown_text(), "No puedes.", "a refusal still answers the press")
	notice._process(HudNotice.SHOW_S + FRAME)
	warning.step()
	assert_eq(notice.shown_text(), words, "and the warning is back after it")


# la-tropa-entera: whoever died and looks on is not told where to run.
func test_whoever_died_reads_no_order_as_the_crabs_leave() -> void:
	for dead: bool in [true, false]:
		var parts: Array = _gathered_raid()
		var host := parts[0] as CoopSession
		var warning := parts[1] as RaidWarning
		var notice := parts[2] as HudNotice
		if dead:
			host.body(1).meters.set_block_signals(true)
			host.body(1).meters.dead = true
			host.body(1).meters.set_block_signals(false)
		warning.step()
		assert_eq(notice.shown_text(), tuning.warning_line("es"), "that they come is news to them too")
		var raid: RaidDirector = (host.get_children().filter(func(node: Node) -> bool: return node is CreatureSpawner)[0] as CreatureSpawner).raid
		raid.step(tuning.warning_for(1) + STEP_S)
		assert_eq(raid.state, RaidDirector.Stage.RAID)
		await wait_physics_frames(3)
		notice.clear()
		warning.step()
		assert_eq(notice.shown_text(), "" if dead else tuning.raid_line("es"), "dead: %s" % dead)
		assert_eq((warning.audio as FakeAudio).played.size(), 2, "the sound is for everybody")
		net.teardown()
		net = null


# Whoever died may look at a friend at sea and back: it is one warning all the same.
func test_looking_away_and_back_is_no_new_warning() -> void:
	var parts: Array = _gathered_raid()
	var host := parts[0] as CoopSession
	var warning := parts[1] as RaidWarning
	var notice := parts[2] as HudNotice
	for peer: int in [7, 9]:
		host._add_player(peer)
		host.body(peer).player_input.enabled = false
	host.body(9).left_island = true
	host.body(1).meters.set_block_signals(true)
	host.body(1).meters.dead = true
	host.body(1).meters.set_block_signals(false)
	host.watched = host.body(7)
	warning.step()
	var words: String = notice.shown_text()
	assert_eq(words, tuning.warning_line("es"))
	host.watched = host.body(9)
	warning.step()
	assert_eq(notice.shown_text(), "", "none of it is out there")
	host.watched = host.body(7)
	warning.step()
	assert_eq(notice.shown_text(), words, "the same words")
	assert_eq((warning.audio as FakeAudio).played.size(), 1, "and one sound")


# --- Speech bubbles over the blur ---------------------------------------------------------------

func test_solo_a_speech_bubble_stays_clear_of_the_sunstroke_blur() -> void:
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(meters)
	var speaker := Node2D.new()
	speaker.position = Vector2(200.0, 150.0)
	add_child_autofree(speaker)
	var bubble := BUBBLE_SCENE.instantiate() as SpeechBubble
	bubble.text = "No doy más. Hay que parar un rato y comer algo."
	speaker.add_child(bubble)
	await wait_process_frames(1)
	hud.step(FRAME)
	assert_false(hud.blurred())
	assert_true(hud.blur_clear_rects().is_empty(), "no blur, nothing to clear")
	meters.heat = meters.tuning.sunstroke_at
	meters.sunstroke = true
	hud.bind(meters)
	hud.step(FRAME)
	assert_true(hud.blurred(), "sunstroke blurs the screen")
	var rects: Array[Rect2] = hud.blur_clear_rects()
	assert_eq(rects.size(), 1, "the bubble's plate is kept clear")
	if rects.size() == 1:
		# In the blur's own pixels: the screen rect brought under the blur's transform.
		var blur := hud.get_node(^"Blur") as CanvasItem
		var plate: Rect2 = blur.get_global_transform_with_canvas().affine_inverse() * bubble.screen_rect()
		assert_true(rects[0].encloses(plate), "around the whole plate and tail: %s in %s" % [plate, rects[0]])
		assert_almost_eq(rects[0].size.x, plate.size.x + 2.0 * MetersHud.CLEAR_PAD_PX, 0.01)
	bubble.queue_free()
	await wait_process_frames(1)
	hud.step(FRAME)
	assert_true(hud.blur_clear_rects().is_empty(), "a bubble gone is no longer cleared")


# --- Status icons -------------------------------------------------------------------------------

func test_solo_every_status_row_has_an_icon() -> void:
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	for key: StringName in [&"sunstroke", &"bleeding", &"soaked", &"stung", &"poisoned", &"burnt"]:
		var row: StatusRow = hud.status_row(key)
		assert_not_null(row.icon.texture, "%s has an icon" % key)
		if row.icon.texture != null:
			assert_eq(row.icon.texture.get_size(), Vector2(7.0, 7.0), "%s is 7×7" % key)
	assert_eq(hud.status_row(&"stung").fill_color, StatusIcons.STING_COLOR, "Picao's icon in its row's colour")
	assert_eq(hud.status_row(&"poisoned").fill_color, StatusIcons.POISON_COLOR)
	assert_eq(hud.status_row(&"burnt").fill_color, StatusIcons.BURN_COLOR)
	var flame: Image = StatusIcons.image_of(StatusIcons.BURN_ROWS, StatusIcons.BURN_COLOR)
	# An 8-bit image keeps each channel to 1/255.
	var edge: Color = flame.get_pixel(3, 0)
	for channel: int in 4:
		assert_almost_eq(edge[channel], HudStyle.OUTLINE[channel], 1.5 / 255.0, "outlined in the HUD's dark (%d)" % channel)
	assert_eq(flame.get_pixel(0, 0).a, 0.0, "clear around")
