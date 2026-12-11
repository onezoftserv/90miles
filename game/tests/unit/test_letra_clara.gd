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
	assert_ne(hud.prompt.mark_position(), InteractPrompt.NO_MARK, "a mark shows what it names")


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
	var words := chip.get_node(^"Column/Words") as Label
	assert_gte(words.size.x, HudStyle.GLYPH_PX * "Balsa 120/120".length(), "the longest words fit")
