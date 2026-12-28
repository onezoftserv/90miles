extends GutTest
## la-letra-al-momento with exactly 1 player, offline: whoever changes the size of the letters with a line of news or a
## found note on show reads the rest of it in the new ones, laid out as if it had just come.

const LINE: String = "Getting the hang of it: Navigation 2. The Gulf Stream can't push you off course now."

var rig: PeopleRig = PeopleRig.new(self, "test_la_letra_al_momento_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()
	Letra.size = Letra.Size.NORMAL


func test_solo_what_is_on_show_takes_the_new_letters() -> void:
	var shell := rig.shell()
	await wait_process_frames(3)
	var hud: RunHud = shell.hud
	hud.set_process(false)
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL] as Array[Letra.Size]:
		hud.notice.clear()
		hud.notice.show_line(LINE, 30.0)
		hud.note_label.show_text(LINE)
		Letra.size = size
		hud.refresh()
		var left_s: float = hud.note_label.time_left_s
		var changed: Array = _laid_out(hud)
		assert_eq(hud.notice.shown_text(), LINE)
		assert_eq(hud.notice.line.get_theme_font_size(&"font_size"), Letra.font_px())
		assert_eq(hud.note_label.label.get_theme_font_size(&"font_size"), Letra.font_px())
		hud.notice.clear()
		hud.notice.show_line(LINE, 30.0)
		hud.note_label.show_text(LINE)
		assert_eq(changed, _laid_out(hud), "as if it had just come")
		assert_almost_eq(left_s, hud.note_label.time_left_s, 1.0, "its time goes on")


func _laid_out(hud: RunHud) -> Array:
	hud.notice._up_s = 10.0
	hud.notice._place()
	return [hud.notice.panel.get_rect(), hud.notice.line.get_rect(), hud.notice.line.text, hud.note_label.get_rect()]
