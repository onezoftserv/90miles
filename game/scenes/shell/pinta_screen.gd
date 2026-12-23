class_name PintaScreen
extends Control
## la-pinta "Tu pinta": a paper window where a player picks their look: body, skin and hair, each a
## row that steps through its list on a press (or Enter, or right) and back on left, with the
## figure drawn beside them as it walks. "La de siempre" goes back to the slot's own look. Every
## change is saved at once (`changed`); Esc or "Volver" closes. It opens over Ajustes and over the
## lobby. pelos-ganados: the hair row goes on with the hairs and hats this install's profile has won;
## the ones left to win are never named. se-ve-el-cambio: the window shows the seat the player has (the first
## one's outside a lobby), in its colour; a change of body brings that body's usual hair, unless the player picked
## theirs, and going back gives back the one it had.

## The window is done and can go.
signal closed
## The install's pinta changed (already saved): the lobby tells the host.
signal changed(pinta: String)

## The rows, top to bottom (`step`).
enum Row { BODY, SKIN, HAIR }

const HEADING: String = "Tu pinta"
const BODY_ROW: String = "Cuerpo: %s"
const SKIN_ROW: String = "Piel: %s"
const HAIR_ROW: String = "Pelo: %s"
const SLOT_TEXT: String = "La de siempre"
const SLOT_NOTE: String = "Ahora: la pinta de siempre."
const OWN_NOTE: String = "Ahora: tu pinta. La ropa lleva el color de tu puesto."
const TO_WIN_NOTE: String = "Hay pelos y sombreros que se ganan en el camino."
const LOOK_SCENE: String = "res://scenes/art/player_look.tscn"
## The preview's scale.
const PREVIEW_SCALE: float = 3.0
const PREVIEW_ANIMATION: StringName = &"walk_down"
## What steps a row, and which way.
const STEPS: Dictionary[StringName, int] = {&"ui_left": -1, &"ui_right": 1}

var settings: GameSettings
## The install's profile, beside its settings: what it has won.
var perfil: Perfil = null
## The look slot the player has (0-3): whose usual look and colour the window shows.
var seat: int = 0

@onready var body_button: Button = %BodyRow
@onready var skin_button: Button = %SkinRow
@onready var hair_button: Button = %HairRow
@onready var slot_button: Button = %SlotLook
@onready var note: Label = %Note
@onready var back_button: Button = %Back
@onready var preview_box: Control = %Preview

var preview: AnimatedSprite2D = null
# The hair each body had when the player last changed from it.
var _hair_left: Dictionary[StringName, StringName] = {}


func _ready() -> void:
	(%Heading as Label).text = HEADING
	slot_button.text = SLOT_TEXT
	preview = AnimatedSprite2D.new()
	preview.name = &"Figure"
	preview.scale = Vector2(PREVIEW_SCALE, PREVIEW_SCALE)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.material = _preview_material()
	preview_box.add_child(preview)
	# The box has its size only once the window is laid out.
	preview_box.resized.connect(_stand)
	_stand()
	for row: int in 3:
		var button: Button = rows()[row]
		button.pressed.connect(step.bind(row, 1))
		button.gui_input.connect(_on_row_input.bind(row))
	slot_button.pressed.connect(use_slot_look)
	back_button.pressed.connect(close)


## The three row buttons: body, skin, hair.
func rows() -> Array[Button]:
	return [body_button, skin_button, hair_button]


## Shows `source`'s pinta, on whoever has look slot `slot`, and saves into it from now on.
func ask(source: GameSettings, slot: int = 0) -> void:
	settings = source
	perfil = Perfil.load_from(Perfil.path_beside(source.path))
	sit(slot)
	body_button.grab_focus()


## The player has look slot `slot` now (somebody left the lobby, and they moved up).
func sit(slot: int) -> void:
	seat = clampi(slot, 0, NetPeers.MAX_PLAYERS - 1)
	if preview.material is ShaderMaterial:
		# Row 0 of player_ramps.png is the key ramp.
		(preview.material as ShaderMaterial).set_shader_parameter(&"slot_row", seat + 1)
	_show()


## The pinta the rows show: the install's own, or the look of the player's seat.
func shown_pinta() -> String:
	if settings != null and not settings.pinta.is_empty():
		return settings.pinta
	return Pinta.from_look(BodyArt.standard().look_for_slot(seat))


## Steps row `row` (`Row`) by `direction` and saves.
func step(row: int, direction: int) -> void:
	var was: String = shown_pinta()
	var now: String = Pinta.stepped(was, row, direction, Estrenos.offered(perfil))
	match row:
		Row.BODY:
			_hair_left[Pinta.body_of(was)] = Pinta.hair_of(was)
			var body: StringName = Pinta.body_of(now)
			var hair: StringName = _hair_left.get(body, Pinta.hair_on(body, Pinta.body_of(was), Pinta.hair_of(was)))
			now = Pinta.make(body, Pinta.skin_of(now), hair)
		Row.HAIR:
			_hair_left.clear()
	_keep(now)


## Back to the slot's own look.
func use_slot_look() -> void:
	_hair_left.clear()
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
	var look := Pinta.apply(BodyArt.standard().look_for_slot(seat), pinta)
	var composed := LookComposer.compose(look)
	if preview != null and composed != null and composed.frames != null:
		preview.sprite_frames = composed.frames
		if composed.frames.has_animation(PREVIEW_ANIMATION):
			preview.play(PREVIEW_ANIMATION)


func _stand() -> void:
	preview.position = preview_box.size * 0.5 + Vector2(0.0, 12.0 * PREVIEW_SCALE)


# The player look's own shader, dry; `sit` gives it the seat's clothing colour.
func _preview_material() -> ShaderMaterial:
	var look := (load(LOOK_SCENE) as PackedScene).instantiate()
	var sprite := look.get_node_or_null(^"Sprite") as AnimatedSprite2D
	var material: ShaderMaterial = null
	if sprite != null and sprite.material is ShaderMaterial:
		material = (sprite.material as ShaderMaterial).duplicate() as ShaderMaterial
		material.set_shader_parameter(&"water_line_on", false)
	look.free()
	return material


func _on_row_input(event: InputEvent, row: int) -> void:
	for action: StringName in STEPS:
		if not event.is_action_pressed(action):
			continue
		# A stick reports a press with every move past its dead zone: only the first is one.
		if not event is InputEventJoypadMotion or Input.is_action_just_pressed_by_event(action, event):
			step(row, STEPS[action])
		accept_event()
		return


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
