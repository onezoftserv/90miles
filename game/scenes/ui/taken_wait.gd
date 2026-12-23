class_name TakenWait
extends Label
## sin-gasolina (guardacostas-stealth "Taken captives"): while the local player waits, rowed away by the
## coast guard, one line over the watching line says how long until they are set ashore again.
## con-nombre-y-apellido: in a window as wide as it is, with the notices over it.

const NODE_NAME: StringName = &"TakenWait"

var hud: RunHud = null


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	visible = false


func _ready() -> void:
	add_theme_color_override(&"font_color", HudStyle.CREAM)
	add_theme_stylebox_override(&"normal", get_theme_stylebox(&"panel", &"HudPanelThin"))
	add_to_group(RunHud.AVOID_GROUP)


func _process(_delta: float) -> void:
	var on: bool = hud != null and is_instance_valid(hud.session) and hud.watching_panel.visible and SinGasolina.of(hud.session).waits(hud.spectate.own) and not hud.spectate.own.meters.dead
	if visible and not on:
		hud.notice.stand_over(INF)
	visible = on
	if not on:
		return
	var keeper: SinGasolina = SinGasolina.of(hud.session)
	text = keeper.tuning.of_waiting(keeper.left_s(hud.spectate.own), CoopSession.locale_of(hud.session))
	Letra.dress(self)
	size = get_combined_minimum_size()
	var under: Control = hud.watching_panel
	position = Vector2(under.position.x + (under.size.x - size.x) / 2.0, under.position.y - AnimaControl.GAP_PX - size.y).round()
	hud.notice.stand_over(position.y - AnimaControl.NOTICE_GAP_PX)
