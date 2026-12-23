class_name TakenWait
extends Label
## sin-gasolina (guardacostas-stealth "Taken captives"): while the local player waits, rowed away by the
## coast guard, one line over the watching line says how long until they are set ashore again.

const NODE_NAME: StringName = &"TakenWait"
## The line sits this far above the watching panel's top.
const RISE_PX: float = 12.0

var hud: RunHud = null


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	visible = false


func _ready() -> void:
	add_theme_color_override(&"font_color", HudStyle.CREAM)
	add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
	add_theme_constant_override(&"outline_size", 2)


func _process(_delta: float) -> void:
	visible = hud != null and is_instance_valid(hud.session) and hud.watching_panel.visible and SinGasolina.of(hud.session).waits(hud.spectate.own)
	if not visible:
		return
	var keeper: SinGasolina = SinGasolina.of(hud.session)
	text = keeper.tuning.of_waiting(keeper.left_s(hud.spectate.own), CoopSession.locale_of(hud.session))
	reset_size()
	var panel: Control = hud.watching_panel
	position = Vector2(roundf(panel.position.x + (panel.size.x - size.x) / 2.0), panel.position.y - RISE_PX)
