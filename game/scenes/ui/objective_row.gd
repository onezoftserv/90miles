class_name ObjectiveRow
extends PanelContainer
## hud-clarity, ui-shell "Objective row" (la-travesia moved it one row down, under the journey row):
## one thin dark row under the clock and journey rows naming the local
## player's goal (Objective), sized to its line and centred under the clock, inside BAND. An empty
## line hides it. RunHud decides the line each frame and when the row yields (a sign note, a screen);
## the row only redraws when its line changes. Drawing only.

## The row's whole band: x 206 to 434 under the top window, y 32 to 42.
const BAND: Rect2 = Rect2(206.0, 32.0, 228.0, 10.0)

var _urgent: bool = false

@onready var label: Label = $Row/Line


## Shows `line`, or hides the row when it is empty. `urgent` (en-el-suelo) writes it in the sun yellow of
## what is picked, for a player whose seconds are counted.
func show_line(line: String, urgent: bool = false) -> void:
	visible = not line.is_empty()
	if urgent != _urgent:
		_urgent = urgent
		if urgent:
			label.add_theme_color_override(&"font_color", HudStyle.SUN)
		else:
			label.remove_theme_color_override(&"font_color")
	if line == label.text:
		return
	label.text = line
	if line.is_empty():
		return
	var width: float = minf(get_combined_minimum_size().x, BAND.size.x)
	size = Vector2(width, BAND.size.y)
	position = Vector2(BAND.position.x + floorf((BAND.size.x - width) / 2.0), BAND.position.y)
