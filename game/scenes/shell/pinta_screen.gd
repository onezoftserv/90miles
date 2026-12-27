class_name PintaScreen
extends Control
## la-pinta "Tu pinta": a paper window where a player picks their look: body, skin and hair, each a
## row that steps through its list on a press (or Enter, or right) and back on left or on its left
## arrow (StepRow), with the figure walking in the mirror beside them and turning round
## (cada-oficio-su-lugar). "La de siempre" goes back to the slot's own look. Every
## change is saved at once (`changed`); Esc or "Volver" closes. It opens over Ajustes and over the
## lobby. pelos-ganados: the hair row goes on with the hairs and hats this install's profile has won;
## the ones left to win are never named. se-ve-el-cambio: the window shows the seat the player has (the first
## one's outside a lobby), in its colour; a change of body brings that body's usual hair, unless the player picked
## theirs, and going back gives back the one it had. cual-es-cual: over a lobby, the friends aboard stand in a row
## under it as they look now, and the note says whose hair one has: it is all that is seen of a friend in the water.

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
## cual-es-cual: the host dealt another hair because somebody aboard has the usual one (CrewLooks.unlike), and whoever
## picked the hair of a friend.
const DEALT_NOTE: String = "Ahora: la pinta de siempre con otro pelo, para que nadie te confunda."
const SAME_HAIR_NOTE: String = "Llevas el mismo pelo que %s: en el agua y de noche se ven iguales."
const AND_NOTE: String = "%s y %s"
const AND_NOTE_BEFORE_I: String = "%s e %s"
const TO_WIN_NOTE: String = "Hay pelos y sombreros que se ganan en el camino."
const LOOK_SCENE: String = "res://scenes/art/player_look.tscn"
## The preview's scale.
const PREVIEW_SCALE: float = 3.0
## cada-oficio-su-lugar: the ways the figure turns, and where its feet are on the mirror's picture
## (MIRROR_FEET of tools/art/oficios.py), which is MIRROR_PX big and shown at the figure's own scale.
const PREVIEW_WAYS: Array[Facing.Dir] = [Facing.Dir.DOWN, Facing.Dir.LEFT, Facing.Dir.UP, Facing.Dir.RIGHT]
const MIRROR_FEET: Vector2 = Vector2(18.0, 37.0)
const MIRROR_PX: Vector2 = Vector2(36.0, 42.0)
## cual-es-cual: a friend's place in the row, and where their feet are in it.
const FRIEND_PX: Vector2 = Vector2(22.0, 32.0)
const FRIEND_FEET: Vector2 = Vector2(11.0, 31.0)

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
@onready var friends_row: Control = %Friends

var preview: AnimatedSprite2D = null

# Which way the figure faces (an index of PREVIEW_WAYS).
var _facing: int = 0
# cual-es-cual: the look the host dealt the player, "" where none did, and the friends aboard: [name, look slot, pinta].
var _dealt: String = ""
var _friends: Array[Array] = []


func _ready() -> void:
	MenuLook.keep_rows(self)
	(%Heading as Label).text = HEADING
	slot_button.text = SLOT_TEXT
	preview = AnimatedSprite2D.new()
	preview.name = &"Figure"
	preview.centered = false
	preview.offset = PlayerPose.OFFSET
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.material = _preview_material()
	preview_box.add_child(preview)
	size_mirror(PREVIEW_SCALE)
	for row: int in 3:
		(rows()[row] as StepRow).stepped.connect(func(direction: int) -> void: step(row, direction))
	(%Turn as Timer).timeout.connect(turn)
	slot_button.pressed.connect(use_slot_look)
	back_button.pressed.connect(close)


## Shows the mirror and the figure in it `times` as big as they are drawn, the figure on its floor.
func size_mirror(times: float) -> void:
	preview_box.custom_minimum_size = MIRROR_PX * times
	preview.scale = Vector2(times, times)
	preview.position = (MIRROR_FEET - Vector2(0.0, PlayerLook.FEET_PX)) * times


## The three row buttons: body, skin, hair.
func rows() -> Array[Button]:
	return [body_button, skin_button, hair_button]


## Shows `source`'s pinta, on whoever has look slot `slot`, and saves into it from now on. `dealt` is the look the host
## gave them, "" where there is no host to say.
func ask(source: GameSettings, slot: int = 0, dealt: String = "") -> void:
	settings = source
	perfil = Perfil.load_from(Perfil.path_beside(source.path))
	sit(slot, dealt)
	body_button.grab_focus()


## The player has look slot `slot` now, and the look the host `dealt` them.
func sit(slot: int, dealt: String = "") -> void:
	seat = clampi(slot, 0, NetPeers.MAX_PLAYERS - 1)
	_dealt = Pinta.look_of(dealt)
	if preview.material is ShaderMaterial:
		# Row 0 of player_ramps.png is the key ramp.
		(preview.material as ShaderMaterial).set_shader_parameter(&"slot_row", seat + 1)
	_show()


## cual-es-cual: the friends aboard, each [name, look slot, pinta], as they look now. None: no row.
func meet(friends: Array[Array]) -> void:
	if friends == _friends:
		return
	_friends = friends.duplicate(true)
	for child: Node in friends_row.get_children():
		friends_row.remove_child(child)
		child.queue_free()
	for friend: Array in _friends:
		friends_row.add_child(_place_of(friend))
	friends_row.visible = not _friends.is_empty()
	_show()


func _place_of(friend: Array) -> Control:
	var place := HBoxContainer.new()
	place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var stand := Control.new()
	stand.custom_minimum_size = FRIEND_PX
	var figure: AnimatedSprite2D = LobbyCrew.figure_of(friend[1], friend[2])
	figure.offset = PlayerPose.OFFSET
	figure.position = FRIEND_FEET - Vector2(0.0, PlayerLook.FEET_PX)
	stand.add_child(figure)
	place.add_child(stand)
	var named := Label.new()
	named.theme_type_variation = &"PanelLabel"
	named.text = friend[0]
	named.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	named.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	named.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	place.add_child(named)
	return place


## cual-es-cual: the names of the friends aboard whose hair the player has.
func same_hair() -> PackedStringArray:
	var names := PackedStringArray()
	for friend: Array in _friends:
		if CrewLooks.hair_in(friend[1], friend[2]) == Pinta.hair_of(shown_pinta()):
			names.append(friend[0])
	return names


## The pinta the rows show: the install's own, or the look the host dealt, or the look of the player's seat.
func shown_pinta() -> String:
	if settings != null and not settings.pinta.is_empty():
		return settings.pinta
	return _dealt if not _dealt.is_empty() else Pinta.from_look(BodyArt.standard().look_for_slot(seat))


## Steps row `row` (`Row`) by `direction` and saves.
func step(row: int, direction: int) -> void:
	if settings == null:
		return
	var was: String = shown_pinta()
	var now: String = Pinta.stepped(was, row, direction, Estrenos.offered(perfil))
	match row:
		Row.BODY:
			settings.hair_left[Pinta.body_of(was)] = Pinta.hair_of(was)
			var body: StringName = Pinta.body_of(now)
			var hair: StringName = settings.hair_left.get(body, Pinta.hair_on(body, Pinta.body_of(was), Pinta.hair_of(was)))
			now = Pinta.make(body, Pinta.skin_of(now), hair)
		Row.HAIR:
			settings.hair_left.clear()
	_keep(now)


## Turns the figure a quarter round.
func turn() -> void:
	_facing = (_facing + 1) % PREVIEW_WAYS.size()
	_walk()


## Back to the slot's own look.
func use_slot_look() -> void:
	if settings == null:
		return
	settings.hair_left.clear()
	_keep("")


func close() -> void:
	closed.emit()


func _keep(pinta: String) -> void:
	settings.pinta = Pinta.checked(pinta)
	settings.save()
	# What the host makes of it comes back with the lobby's list.
	_dealt = ""
	# Whoever is seen from behind turns to the front for a change.
	_facing = 0
	(%Turn as Timer).start()
	_show()
	changed.emit(settings.pinta)


func _show() -> void:
	var pinta: String = shown_pinta()
	var words := Pinta.words(pinta)
	body_button.text = Habla.t(BODY_ROW) % words[0]
	skin_button.text = Habla.t(SKIN_ROW) % words[1]
	hair_button.text = Habla.t(HAIR_ROW) % words[2]
	var own: bool = settings != null and not settings.pinta.is_empty()
	var alike: PackedStringArray = same_hair()
	if own and not alike.is_empty():
		note.text = Habla.t(SAME_HAIR_NOTE) % _together(alike)
	else:
		note.text = Habla.t(OWN_NOTE if own else DEALT_NOTE if pinta != Pinta.from_look(BodyArt.standard().look_for_slot(seat)) else SLOT_NOTE)
		if Estrenos.left_to_win(perfil):
			note.text += " " + Habla.t(TO_WIN_NOTE)
	slot_button.disabled = not own
	var look := Pinta.apply(BodyArt.standard().look_for_slot(seat), pinta)
	var composed := LookComposer.compose(look)
	if preview != null and composed != null and composed.frames != null:
		preview.sprite_frames = composed.frames
		_walk()


# "José", "José y Dayana", "José, Dayana e Iván".
static func _together(names: PackedStringArray) -> String:
	if names.size() < 2:
		return "".join(names)
	var sounds: String = names[-1].to_lower().replace("í", "i").trim_prefix("h")
	var before_i: bool = sounds.begins_with("i") and not sounds.begins_with("ie") and not sounds.begins_with("ia")
	return Habla.t(AND_NOTE_BEFORE_I if before_i else AND_NOTE) % [", ".join(names.slice(0, -1)), names[-1]]


func _walk() -> void:
	var way: Facing.Dir = PREVIEW_WAYS[_facing]
	var walk: StringName = PlayerPose.animation(PlayerPose.Pose.WALK, way)
	preview.flip_h = way == Facing.Dir.LEFT
	if preview.sprite_frames != null and preview.sprite_frames.has_animation(walk):
		preview.play(walk)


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


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
