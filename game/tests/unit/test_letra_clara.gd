extends GutTest
## letra-clara (owner's playtest, 2026-12-11: "the text covers the animation", "too hard to read"),
## with exactly 1 player, offline: at sea the lashing's prompt sits under the rider, clear of the
## body and of the sea ahead; a float holds whole before it fades and its rise eases out; the raft
## chip's words have a row of their own.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STEP_S: float = 0.1

# Freed before the session it reads.
var hud: RunHud = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()
	hud = null
	WeatherManager.stop()
	NetManager.leave()


func test_at_sea_the_prompt_goes_under_the_rider_solo() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 60.0, 90.0)
	var rider := crossing.body_of(1)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(CoopSession.of(crossing), CoopSession.HOST_ID, true)
	rider.global_position = crossing.deck_center()
	hud.prompt.tick(STEP_S)
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Amarrarse a la balsa"]))
	var rect: Rect2 = hud.prompt.prompt_rect()
	var drawn: Rect2 = hud.prompt.body_rect(rider)
	assert_false(rect.intersects(drawn), "%s clear of the rider %s" % [rect, drawn])
	assert_gt(rect.position.y, drawn.end.y, "under the rider, so the sea ahead stays in view")
	assert_eq(hud.prompt.mark_position(), InteractPrompt.NO_MARK, "no mark on the rider's own body")


func test_a_float_holds_then_fades_and_its_rise_eases_out() -> void:
	assert_eq(ChangeFloats.alpha_at(0.0), 1.0)
	assert_eq(ChangeFloats.alpha_at(ChangeFloats.HOLD_SHARE), 1.0, "whole until the hold ends")
	assert_almost_eq(ChangeFloats.alpha_at(0.8), 0.5, 0.01, "then fades")
	assert_eq(ChangeFloats.alpha_at(1.0), 0.0)
	assert_eq(ChangeFloats.rise_at(0.0), 0.0)
	assert_gt(ChangeFloats.rise_at(0.25), 0.25, "faster than linear at first")
	assert_eq(ChangeFloats.rise_at(1.0), 1.0)
	assert_gte(HurtCues.tuning().float_s, 1.4, "long enough to read")


func test_the_raft_chip_words_have_their_own_row() -> void:
	var chip := RaftChip.new()
	add_child_autofree(chip)
	var readout := RaftReadout.of_vessel("Balsa 120/120", 120.0, 120.0, [] as Array[StringName], true)
	chip.show_readout(readout, null, Vector2(4.0, 52.0), 132.0)
	await wait_process_frames(2)
	var words := chip.get_node(^"Column/Head/Words") as Label
	assert_gte(words.size.x, HudStyle.text_px("Balsa 120/120"), "the longest words fit")


func test_the_rest_hint_steps_under_the_libreta_card_solo() -> void:
	# The owner's captures showed the rest hint's strip drawn behind the libreta's card.
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	session.climate = ClimateState.new()
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [])
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	var overlay: RestOverlay = keeper.overlay
	overlay.note("No se puede acostar aquí.", 5.0)
	overlay._process(0.0)
	assert_eq(overlay.line_rect().position.y, RestOverlay.LINE_RECT.position.y, "on its strip with nothing over it")
	var on_its_strip: Rect2 = overlay.line_rect()
	var card := (load("res://scenes/ui/libreta_card.tscn") as PackedScene).instantiate() as LibretaCard
	hud.add_child(card)
	card.show_page("Día 1 · Milla 0", "Son noventa millas.")
	await wait_process_frames(2)
	overlay._process(0.0)
	var card_rect: Rect2 = card.card_rect()
	assert_false(overlay.line_rect().intersects(card_rect), "%s clear of the card %s" % [overlay.line_rect(), card_rect])
	assert_gt(overlay.line_rect().position.y, card_rect.end.y, "under it")
	card.clear()
	overlay._process(0.0)
	assert_eq(overlay.line_rect(), on_its_strip, "back up when the card leaves")
	# el-sueno-que-paga: a line wide enough to reach the meters goes under them; the standing hints fit.
	var meters: Rect2 = hud.meters.panel_rect()
	overlay.note(keeper.note_text(RestKeeper.Note.NO_FIRE), 5.0)
	await wait_process_frames(2)
	overlay._process(0.0)
	assert_false(overlay.line_rect().intersects(meters), "%s clear of the meters %s" % [overlay.line_rect(), meters])
	var lines: Array[String] = []
	var texts := HudText.load_default()
	for locale: String in ["es", "en"]:
		lines.append(texts.line(&"rest_night_tip", locale) % "R")
		lines.append(texts.line(&"rest_night_tip_party", locale) % "R")
		lines.append(texts.line(&"rest_party_more", locale) % [2, 4, "R"])
		for hint: StringName in [&"rest_hint_sleep", &"rest_hint_siesta"]:
			lines.append(texts.line(hint, locale) % "R" + SleepLines.offer(100.0, texts, locale))
	for line: String in lines:
		overlay.note(line, 5.0)
		await wait_process_frames(2)
		overlay._process(0.0)
		assert_eq(overlay.line_rect().position.y, RestOverlay.LINE_RECT.position.y, line)
	# al-despertar: the longest offer there is, with the meters' own words on show: under them, and read.
	overlay.note("", 0.0)
	keeper.set_process(false)
	var body := session.body(CoopSession.HOST_ID)
	body.set_physics_process(false)
	session.climate.phase = DataEnums.DayPhase.NIGHT
	body.meters.energy = 22.0
	body.meters.health = 40.0
	for i: int in 80:
		body.meters.tick(0.1, body._meter_context())
		hud.meters.step(0.1)
	assert_true(hud.meters.why_tags().visible, "alone in the dark, and it says so")
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for locale: String in ["es", "en"]:
			var offer: String = texts.line(&"rest_hint_sleep", locale) % "R" + SleepLines.offer(78.0, texts, locale, 60.0, 25.0)
			overlay.hint(offer)
			await wait_process_frames(2)
			overlay._process(0.0)
			assert_eq(overlay.line_shown(), offer, "read all the same")
			for window: Rect2 in hud.panel_rects():
				assert_false(overlay.line_rect().intersects(window), "%s clear of %s" % [overlay.line_rect(), window])
	Letra.size = Letra.Size.NORMAL
