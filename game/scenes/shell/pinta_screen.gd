class_name PintaScreen
extends Control
## la-pinta "Tu pinta": a paper window where a player picks their look: body, skin and hair, each a
## row that steps through its list on a press (or Enter, or right) and back on left, with the
## figure drawn beside them as it walks. "La de siempre" goes back to the slot's own look. Every
## change is saved at once (`changed`); Esc or "Volver" closes. It opens over Ajustes and over the
## lobby. pelos-ganados: the hair row goes on with the hairs and hats this install's profile has won;
## the ones left to win are never named. The clothing keeps the slot's colour in the run; the window shows the first slot's.

## The window is done and can go.
signal closed
## The install's pinta changed (already saved): the lobby tells the host.
signal changed(pinta: String)

const HEADING: String = "Tu pinta"
const BODY_ROW: String = "Cuerpo: %s"
const SKIN_ROW: String = "Piel: %s"
const HAIR_ROW: String = "Pelo: %s"
const SLOT_TEXT: String = "La de siempre"
const SLOT_NOTE: String = "Ahora: la pinta de siempre."
const OWN_NOTE: String = "Ahora: tu pinta. La ropa lleva el color de tu puesto."
const TO_WIN_NOTE: String = "Hay pelos y sombreros que se ganan en el camino."
const LOOK_SCENE: String = "res://scenes/art/player_look.tscn"
## The preview's scale and the slot whose colour it wears (slot 0, ramp row 1).
const PREVIEW_SCALE: float = 3.0
const PREVIEW_SLOT_ROW: int = 1
const PREVIEW_ANIMATION: StringName = &"walk_down"

var settings: GameSettings
## The install's profile, beside its settings: what it has won.
var perfil: Perfil = null

@onready var body_button: Button = %BodyRow
@onready var skin_button: Button = %SkinRow
@onready var hair_button: Button = %HairRow
@onready var slot_button: Button = %SlotLook
@onready var note: Label = %Note
@onready var back_button: Button = %Back
@onready var preview_box: Control = %Preview

var preview: AnimatedSprite2D = null


func _ready() -> void:
	(%Heading as Label).text = HEADING
	slot_button.text = SLOT_TEXT
	preview = AnimatedSprite2D.new()
	preview.name = &"Figure"
	preview.scale = Vector2(PREVIEW_SCALE, PREVIEW_SCALE)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.material = _preview_material()
	preview_box.add_child(preview)
	for row: int in 3:
		var button: Button = rows()[row]
		button.pressed.connect(step.bind(row, 1))
		button.gui_input.connect(_on_row_input.bind(row))
	slot_button.pressed.connect(use_slot_look)
	back_button.pressed.connect(close)


## The three row buttons: body, skin, hair.
func rows() -> Array[Button]:
	return [body_button, skin_button, hair_button]


## Shows `source`'s pinta and saves into it from now on.
func ask(source: GameSettings) -> void:
	settings = source
	perfil = Perfil.load_from(Perfil.path_beside(source.path))
	_show()
	body_button.grab_focus()


## The pinta the rows show: the install's own, or (for the slot's look) the first slot's.
func shown_pinta() -> String:
	if settings != null and not settings.pinta.is_empty():
		return settings.pinta
	return Pinta.from_look(BodyArt.standard().look_for_slot(0))


## Steps row `row` (0 body, 1 skin, 2 hair) by `direction` and saves.
func step(row: int, direction: int) -> void:
	_keep(Pinta.stepped(shown_pinta(), row, direction, Estrenos.offered(perfil)))


## Back to the slot's own look.
func use_slot_look() -> void:
	_keep("")


func close() -> void:
	closed.emit()


func _keep(pinta: String) -> void:
	if settings == null:
		return
	settings.pinta = Pinta.checked(pinta)
	settings.save()
	_show()
	changed.emit(settings.pinta)


func _show() -> void:
	var pinta: String = shown_pinta()
	var words := Pinta.words(pinta)
	body_button.text = Habla.t(BODY_ROW) % words[0]
	skin_button.text = Habla.t(SKIN_ROW) % words[1]
	hair_button.text = Habla.t(HAIR_ROW) % words[2]
	var own: bool = settings != null and not settings.pinta.is_empty()
	note.text = Habla.t(OWN_NOTE if own else SLOT_NOTE)
	if Estrenos.left_to_win(perfil):
		note.text += " " + Habla.t(TO_WIN_NOTE)
	slot_button.disabled = not own
	var look := Pinta.apply(BodyArt.standard().look_for_slot(0), pinta)
	var composed := LookComposer.compose(look)
	if preview != null and composed != null and composed.frames != null:
		preview.sprite_frames = composed.frames
		if composed.frames.has_animation(PREVIEW_ANIMATION):
			preview.play(PREVIEW_ANIMATION)
		preview.position = preview_box.size * 0.5 + Vector2(0.0, 12.0 * PREVIEW_SCALE)


# The player look's own shader, with the first slot's clothing colour.
func _preview_material() -> ShaderMaterial:
	var look := (load(LOOK_SCENE) as PackedScene).instantiate()
	var sprite := look.get_node_or_null(^"Sprite") as AnimatedSprite2D
	var material: ShaderMaterial = null
	if sprite != null and sprite.material is ShaderMaterial:
		material = (sprite.material as ShaderMaterial).duplicate() as ShaderMaterial
		material.set_shader_parameter(&"slot_row", PREVIEW_SLOT_ROW)
		material.set_shader_parameter(&"water_line_on", false)
	look.free()
	return material


func _on_row_input(event: InputEvent, row: int) -> void:
	if event.is_action_pressed(&"ui_left"):
		step(row, -1)
		accept_event()
	elif event.is_action_pressed(&"ui_right"):
		step(row, 1)
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
