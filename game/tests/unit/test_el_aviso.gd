extends GutTest
## el-aviso (Don't Starve Together's spoken refusals, which pop up and fade), with exactly 1 player,
## offline: a refusal rises into its row in whole pixels, holds, and fades over its last FADE_S; the
## resting line sits still at full strength; what the row says and for how long do not change.

const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const FRAME: float = 1.0 / 60.0


func _notice() -> HudNotice:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	return notice


func test_a_refusal_rises_holds_and_fades() -> void:
	var notice := _notice()
	notice.show_line("Te faltan materiales.")
	assert_eq(notice.panel.position.y, HudNotice.ROW_Y + HudNotice.POP_PX, "it starts low")
	var seen: Dictionary[float, bool] = {}
	for i: int in 12:
		notice._process(FRAME)
		seen[notice.line.position.y] = true
	for y: float in seen.keys():
		assert_eq(y, roundf(y), "whole pixels only")
	assert_eq(notice.line.position.y, HudNotice.ROW_Y, "and rises into its row")
	assert_eq(notice.line.modulate.a, 1.0, "at full strength")
	notice._process(HudNotice.SHOW_S - 12.0 * FRAME - HudNotice.FADE_S / 2.0)
	assert_eq(notice.shown_text(), "Te faltan materiales.", "still shown as it fades")
	assert_almost_eq(notice.line.modulate.a, 0.5, 0.05, "half way through its fade")
	notice._process(HudNotice.FADE_S)
	assert_eq(notice.shown_text(), "", "gone on time")


func test_the_resting_line_sits_still() -> void:
	var notice := _notice()
	notice.show_rest("Quita 20 de sed.")
	assert_eq(notice.rest_text(), "Quita 20 de sed.")
	assert_eq(notice.line.position.y, HudNotice.ROW_Y)
	assert_eq(notice.line.modulate.a, 1.0)
	notice.show_line("No puedes.")
	notice._process(HudNotice.SHOW_S + FRAME)
	assert_eq(notice.rest_text(), "Quita 20 de sed.", "the resting line comes back")
	assert_eq(notice.line.position.y, HudNotice.ROW_Y, "in its row")
	assert_eq(notice.line.modulate.a, 1.0, "at full strength")
