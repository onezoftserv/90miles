class_name MenuLook
extends RefCounted
## The dark run look for a menu screen built on paper (run-menu design D4; the Fable review's MN-01):
## inside a run, the settings screen, the Controles card and a question are drawn as HUD windows,
## from the same scenes the title shows on paper. One walk swaps the paper theme variations for
## their run ones, so the two looks never drift apart.

## Paper variation (by node class) → run variation. A PanelContainer with no variation is paper.
const LABELS: Dictionary[StringName, StringName] = {
	&"PanelLabel": &"",
	&"PanelHeading": &"HeadingLabel",
	&"PanelQuiet": &"HudQuiet",
	&"CreditsLabel": &"",
}
## a-la-entrada: the HUD's dark window with a menu window's room round what it holds.
const PANEL: StringName = &"HudWindow"
const INSET: StringName = &"HudPanelTight"
const CHECK_BOX: StringName = &"HudCheckBox"
const LEVEL: StringName = &"HudLevel"
const RULE: StringName = &"HudRule"
const BANDS: StringName = &"HudBands"
## How far the focus ring stands out of its row: the ring, and the dark line round it.
const RING_PX: float = 2.0


## Turns `root` and everything under it to the run look.
static func to_run(root: Node) -> void:
	_swap(root)
	for node: Node in root.find_children("*", "", true, false):
		_swap(node)


## el-mando-entero: a window opened over `panel` keeps the focus: with the arrows or a gamepad it
## never walks to the buttons behind. con-ojos-frescos: and it stands alone, so no half of a word of `panel`
## sticks out round it. `on` false gives them back, before the focus goes to one of them.
static func hold_behind(panel: Control, on: bool) -> void:
	panel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if on else Control.FOCUS_BEHAVIOR_INHERITED
	panel.visible = not on


## con-ojos-frescos: no paragraph under `root` ends in a row with one short word (HudStyle.kept_px).
static func keep_rows(root: Node) -> void:
	for label: Label in root.find_children("*", "Label", true, false):
		if label.autowrap_mode != TextServer.AUTOWRAP_OFF:
			HudStyle.keep_rows(label)


## con-ojos-frescos: the ring round a focused row is wider than the row by RING_PX, so a list that scrolls with the
## focus goes that much further, and the ring shows whole. To be asked once for each row.
static func follow_ring(scroll: ScrollContainer, row: Control) -> void:
	row.focus_entered.connect(show_ring.bind(scroll, row))


## Scrolls as little as shows `row` and its ring. Not while a finger holds the list still (PhoneFrame).
static func show_ring(scroll: ScrollContainer, row: Control) -> void:
	if not scroll.follow_focus:
		return
	var held := scroll.get_child(0) as Control
	var top: float = row.get_global_rect().position.y - held.get_global_rect().position.y
	# The list's own edge pushes what it holds down.
	var edge: float = scroll.get_theme_stylebox(&"panel").get_margin(SIDE_TOP)
	var lowest: int = ceili(top + row.size.y + RING_PX + edge - scroll.size.y)
	scroll.scroll_vertical = clampi(scroll.scroll_vertical, lowest, maxi(floori(top - RING_PX), lowest))


static func _swap(node: Node) -> void:
	var label := node as Label
	if label != null:
		if LABELS.has(label.theme_type_variation):
			label.theme_type_variation = LABELS[label.theme_type_variation]
		return
	var check := node as CheckBox
	if check != null:
		if check.theme_type_variation == &"":
			check.theme_type_variation = CHECK_BOX
		return
	var button := node as Button
	if button != null:
		# con-ojos-frescos: a button that is off is dark on paper, and pale in the dark window.
		if button.theme_type_variation == &"":
			button.add_theme_color_override(&"font_disabled_color", HudStyle.QUIET)
		return
	var bar := node as LevelBar
	if bar != null:
		bar.theme_type_variation = LEVEL
		return
	var rule := node as HSeparator
	if rule != null:
		rule.theme_type_variation = RULE
		return
	if node is GridContainer and (node as GridContainer).theme_type_variation == &"PaperBands":
		(node as GridContainer).theme_type_variation = BANDS
		return
	var panel := node as PanelContainer
	if panel != null:
		if panel.theme_type_variation == &"PaperInset":
			panel.theme_type_variation = INSET
		elif panel.theme_type_variation == &"" or panel.theme_type_variation == &"PanelContainer":
			panel.theme_type_variation = PANEL
		return

