class_name StripSlot
extends Panel
## One 26x26 slot of the inventory strip (inventory-hud "Slot contents", design D1; hud-window-kit
## design D6, owner answer Q11 a): a recessed well (the kit's `slot_well`) holding the item's 16x16
## icon at (5,4) or, until it has one, the first three letters of its name. Bottom-right, in the kit's
## 3x5 digits, the stack's count or a tool's uses left (orange on its last use, as SPD's ItemSlot
## warns); top-left, on the selected slot only and while the keyboard is the last device, the slot's
## key. No digit pixel lies inside the icon's square, but with large letters. The selected slot wears the sun-yellow and
## orange ring, and a ring inside it fills while the use button is held on it. A slot whose use the
## button would refuse now is dimmed, never hidden (SPD's `itemSelectable`, DCSS's invalid mark). It
## takes clicks, never focus; its tooltip names the item and its verb for the mouse.
## Drawn in DCSS's layer order (`InventoryRegion::pack_buffers`): well and ring, icon, letters, digits.

## A left click landed on this slot.
signal clicked
## la-pantalla-responde: the item in it was refused (its icon shakes), or some of it was used up or went
## (its icon dips; the last of it dips out). For a sound.
signal refused
signal spent

const SIZE: Vector2 = Vector2(26.0, 26.0)
const LETTERS: int = 3
## The letters of an item with no icon, in the 8 px font across the interior.
const NAME_RECT: Rect2 = Rect2(1.0, 9.0, 24.0, 8.0)
const ICON_RECT: Rect2 = Rect2(5.0, 4.0, 16.0, 16.0)
## The count's glyphs end at x 23 (their right edge at 24) on rows 20 to 24, below the icon.
const COUNT_END: Vector2 = Vector2(24.0, 20.0)
## que-se-vea-de-lejos: with large letters the count is twice as large, its outline on the well's own edge, and the
## picture stands this much up and to the left, out from under it.
const LARGE_COUNT_END: Vector2 = Vector2(24.0, 19.0)
const LARGE_LIFT: Vector2 = Vector2(3.0, 3.0)
## The key's first glyph at (2,2), left of the icon's column 5; with large letters it stands on the picture's corner.
const KEY_AT: Vector2 = Vector2(2.0, 2.0)
## The text holders the tests and the strip read; hidden, the digits draw instead.
const KEY_RECT: Rect2 = Rect2(2.0, 1.0, 8.0, 8.0)
const COUNT_RECT: Rect2 = Rect2(1.0, 17.0, 23.0, 8.0)
const FRAME_STYLE: StringName = &"HudSlot"
const SELECTED_STYLE: StringName = &"HudSlotSelected"
## el-tablero: a slot with nothing in it is a dark hole, so the filled ones stand out.
const EMPTY_STYLE: StringName = &"HudSlotEmpty"
const SELECTED_EMPTY_STYLE: StringName = &"HudSlotSelectedEmpty"
const COUNT_STYLE: StringName = &"HudCount"
## A dimmed slot's icon, letters and digits, as the craft list dims a row.
const DIM: Color = Color(1.0, 1.0, 1.0, 0.4)
## The use ring: centred in the interior, 2 px wide, in the selection's sun yellow, filling
## clockwise from the top.
const RING_CENTER: Vector2 = Vector2(13.0, 13.0)
const RING_RADIUS: float = 10.0
const RING_WIDTH: float = 2.0
const RING_POINTS: int = 32
const RING_COLOR: Color = HudStyle.SUN
## el-pop: the gain hop's height and length.
const HOP_PX: float = 3.0
const HOP_S: float = 0.2
## equipment: a worn item's mark, a green square with its outline in the slot's bottom-left corner.
const WORN_RECT: Rect2 = Rect2(2.0, 19.0, 5.0, 5.0)
const WORN_COLOR: Color = HudStyle.GREEN
## la-cura: a slot whose item cures a status the player has now wears a green frame that breathes
## once every CURE_PERIOD_S, between CURE_ALPHA_LOW and CURE_ALPHA_HIGH ("Reducir destellos" holds
## it at CURE_ALPHA_STEADY).
const CURE_COLOR: Color = HudStyle.GREEN
const CURE_PERIOD_S: float = 1.0
const CURE_ALPHA_LOW: float = 0.25
const CURE_ALPHA_HIGH: float = 1.0
const CURE_ALPHA_STEADY: float = 0.8
const CURE_WIDTH: float = 1.0
## lo-pasao-se-ve: marks told by their shape, over the icon, for whoever cannot tell the colours apart. A
## smell rises from food that has turned, one wisp from pasado and two from podrido, its right end at
## SMELL_AT; a cure carries a small cross in the corner a worn item's mark has (nothing worn cures).
const SMELL_AT: Vector2 = Vector2(24.0, 2.0)
const SMELL: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 2.0), Vector2(0.0, 3.0), Vector2(1.0, 4.0), Vector2(0.0, 5.0)]
const SMELL_STEP_PX: float = 4.0

var selected: bool = false
## The use button would refuse this slot's use now.
var dimmed: bool = false
## How much of the use hold has passed, 0 (no ring) to 1.
var ring: float = 0.0
## equipment: the item shown is worn (its mark is drawn).
var worn: bool = false
## la-cura: whether the item cures a status the player has now (the strip sets it).
var cure: bool = false
## salpreso: how the food shown is (FRESH for anything that never spoils).
var food: Spoilage.State = Spoilage.State.FRESH
## The key's text shows here only while the slot is selected; the count's always.
var key_label: Label = _label(KEY_RECT, HORIZONTAL_ALIGNMENT_LEFT)
var name_label: Label = _label(NAME_RECT, HORIZONTAL_ALIGNMENT_CENTER)
var count_label: Label = _label(COUNT_RECT, HORIZONTAL_ALIGNMENT_RIGHT)
var icon: TextureRect = TextureRect.new()
var count_digits: HudDigits = HudDigits.new()
var key_digits: HudDigits = HudDigits.new()
var _marks: Control = Control.new()
# The slot's key, shown only while selected.
var _key: String = ""
var _last_use: bool = false
## el-pop: what the slot showed last (to tell a gain), whether it showed anything yet, and the
## hop's time left.
var _shown_id: StringName = &""
var _shown_count: int = 0
var _has_shown: bool = false
var _shown_uses: int = 0
var _hop_left_s: float = 0.0
var _cure_s: float = 0.0


## What the slot shows for `count` of an item with `durability` and `uses_left`: the stack's
## count above 1, else the uses left of an item with more than 1 use, else nothing.
static func count_text(count: int, durability: int, uses_left: int) -> String:
	if count > 1:
		return str(count)
	if durability > 1:
		return str(uses_left)
	return ""


func _init() -> void:
	size = SIZE
	custom_minimum_size = SIZE
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme_type_variation = EMPTY_STYLE
	icon.position = ICON_RECT.position
	icon.size = ICON_RECT.size
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.visible = false
	count_label.theme_type_variation = COUNT_STYLE
	for holder: Label in [count_label, key_label]:
		holder.visible = false
	for digits: HudDigits in [count_digits, key_digits]:
		digits.size = SIZE
	count_digits.right_aligned = true
	count_digits.grows = true
	count_digits.anchor = COUNT_END
	key_digits.anchor = KEY_AT
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	for child: Control in [icon, name_label, _marks, count_label, key_label, count_digits, key_digits]:
		add_child(child)
	set_process(false)


func _ready() -> void:
	# Godot turns processing on at ready for a node with _process; it runs only while a hop does.
	set_process(_needs_process())


## salpreso: the icon's tint by Spoilage.State (fresh, pasado, podrido).
const SPOIL_TINTS: Array[Color] = [Color(1, 1, 1), Color(0.8, 0.86, 0.55), Color(0.55, 0.5, 0.35)]

## Shows `held` (an empty slot when `item` is null) with `key` top-left while selected ("" for none).
## fruta-roja: `look`, when given, is the run's look an unknown plant shows instead of itself.
func show_item(item: ItemData, held: InventorySlot, key: String, locale: String = Habla.locale, look: PlantLook = null) -> void:
	_key = key
	_see_spent(item, held)
	if item == null or held.is_empty():
		icon.texture = null
		icon.visible = false
		name_label.text = ""
		count_label.text = ""
		_last_use = false
		_set_food(Spoilage.State.FRESH)
	else:
		var sprite: Texture2D = look.sprite if look != null else item.sprite
		icon.texture = sprite
		icon.visible = sprite != null
		_set_food(Spoilage.state(item, held))
		var shown: String = look.get_display_name(locale) if look != null else item.get_display_name(locale)
		name_label.text = "" if sprite != null else shown.left(LETTERS)
		count_label.text = count_text(held.count, item.durability, held.uses_left)
		_last_use = held.count <= 1 and item.durability > 1 and held.uses_left == 1
	var worn_now: bool = item != null and not held.is_empty() and held.worn
	if worn_now != worn:
		worn = worn_now
		queue_redraw()
	count_digits.anchor = LARGE_COUNT_END if Letra.is_large() else COUNT_END
	_place_icon()
	count_digits.show_text(count_label.text, HudDigits.Tone.ORANGE if _last_use else HudDigits.Tone.CREAM)
	_show_key()
	# el-pop: a slot that gains (a new item, or more of the one it holds) hops its icon; the first
	# showing after a bind is not a gain.
	var id_now: StringName = &"" if item == null or held.is_empty() else held.item_id
	var count_now: int = 0 if id_now == &"" else held.count
	if _has_shown and id_now != &"" and (id_now != _shown_id or count_now > _shown_count):
		hop()
	_has_shown = true
	_shown_id = id_now
	_shown_count = count_now
	_shown_uses = 0 if id_now == &"" else held.uses_left
	_dress()


# la-pantalla-responde: less of the same item than the slot showed: its icon dips. None left: what was on
# show dips out as a copy. A slot that shows another item now has only been filled.
func _see_spent(item: ItemData, held: InventorySlot) -> void:
	if not _has_shown or _shown_id == &"":
		return
	if item == null or held.is_empty():
		HudGhost.leave(icon, Vector2.DOWN)
		HudGhost.leave(name_label, Vector2.DOWN)
		spent.emit()
	elif held.item_id == _shown_id and (held.count < _shown_count or held.count == _shown_count and held.uses_left < _shown_uses):
		HudPop.play(icon, HudPop.DIP, Vector2.DOWN)
		HudPop.play(name_label, HudPop.DIP, Vector2.DOWN)
		spent.emit()


## la-pantalla-responde: the item was refused: its icon says no, as the crafting list's row does.
func refuse() -> void:
	HudPop.play(icon, HudPop.REFUSE, Vector2.RIGHT)
	HudPop.play(name_label, HudPop.REFUSE, Vector2.RIGHT)
	refused.emit()


## el-pop: the icon hops HOP_PX up and lands, over HOP_S (DST's inventory pop as a thing goes in).
func hop() -> void:
	_hop_left_s = HOP_S
	set_process(true)
	_place_icon()


## How far the icon is lifted now, in whole pixels.
func hop_px() -> int:
	if _hop_left_s <= 0.0:
		return 0
	var t: float = 1.0 - _hop_left_s / HOP_S
	return roundi(sin(PI * t) * HOP_PX)


## Forgets what was shown, so the next showing is not a gain (a new body bound).
func forget_shown() -> void:
	_has_shown = false


func _process(delta: float) -> void:
	_hop_left_s = maxf(_hop_left_s - delta, 0.0)
	_place_icon()
	if cure:
		_cure_s = fmod(_cure_s + delta, CURE_PERIOD_S)
		queue_redraw()
	if not _needs_process():
		set_process(false)


# Processing runs only while a hop or a cure pulse does.
func _needs_process() -> bool:
	return _hop_left_s > 0.0 or cure


## la-cura: marks the slot as holding a cure the player needs now, or clears the mark.
func set_cure(value: bool) -> void:
	if value == cure:
		return
	cure = value
	_cure_s = 0.0
	set_process(_needs_process())
	queue_redraw()
	_marks.queue_redraw()


## la-cura: the frame's alpha `t` seconds into a pulse: dimmest at 0, brightest half a period in.
func cure_alpha_at(t: float) -> float:
	if HurtCues.reduce_flashes:
		return CURE_ALPHA_STEADY
	var wave: float = 0.5 - 0.5 * cos(TAU * t / CURE_PERIOD_S)
	return lerpf(CURE_ALPHA_LOW, CURE_ALPHA_HIGH, wave)


## Where the picture stands with the letters of now.
static func icon_at() -> Vector2:
	return ICON_RECT.position - (LARGE_LIFT if Letra.is_large() else Vector2.ZERO)


func _place_icon() -> void:
	var lift := Vector2(0.0, float(hop_px()))
	icon.position = icon_at() - lift
	name_label.position = NAME_RECT.position - lift


func set_selected(value: bool) -> void:
	# la-mano (Don't Starve Together's inventory, whose chosen slot pops): a slot that becomes the
	# selected one hops its icon once, the same hop as a gain.
	if value and not selected and _has_shown and _shown_id != &"":
		hop()
	# el-ambiente: a tick as a slot becomes the chosen one (not the first showing after a bind).
	if value and not selected and _has_shown:
		AudioManager.play_sfx(&"ui_tick")
	selected = value
	_dress()
	_show_key()


## con-su-dibujo: the same slot in a window: the ring goes round it with no hop and no tick.
func mark(value: bool) -> void:
	selected = value
	_dress()


## con-su-dibujo: a picture that is no item's, with `units` of it.
func show_picture(picture: Texture2D, units: int = 1) -> void:
	icon.texture = picture
	icon.visible = picture != null
	_shown_id = &"" if picture == null else &"picture"
	_shown_count = units
	count_digits.show_text(str(units) if units > 1 else "")
	_dress()


# The well: lit under an item, dark with none, in the selection's ring while selected.
func _dress() -> void:
	if _shown_id == &"":
		theme_type_variation = SELECTED_EMPTY_STYLE if selected else EMPTY_STYLE
	else:
		theme_type_variation = SELECTED_STYLE if selected else FRAME_STYLE


## Dims (true) or lights the slot's contents; the well and its marks stay as they are.
func set_dimmed(value: bool) -> void:
	dimmed = value
	for part: CanvasItem in [name_label, count_digits, key_digits]:
		part.modulate = DIM if value else Color.WHITE
	_tint_icon()


# salpreso: food that has turned shows it on its icon and by its smell (drawing only).
func _set_food(state: Spoilage.State) -> void:
	if state != food:
		food = state
		_marks.queue_redraw()
	_tint_icon()


# The icon wears both: the food's tint, and the dimming of a use that would be refused.
func _tint_icon() -> void:
	icon.modulate = SPOIL_TINTS[food] * (DIM if dimmed else Color.WHITE)


## Whether the count shows in the orange of a tool's last use.
func last_use() -> bool:
	return _last_use


func set_ring(value: float) -> void:
	var clamped: float = clampf(value, 0.0, 1.0)
	if clamped == ring:
		return
	ring = clamped
	queue_redraw()


func _draw() -> void:
	if cure:
		var tint := CURE_COLOR
		tint.a = cure_alpha_at(_cure_s)
		draw_rect(Rect2(Vector2.ZERO, SIZE).grow(-CURE_WIDTH / 2.0), tint, false, CURE_WIDTH)
	if worn:
		draw_rect(WORN_RECT.grow(1.0), HudStyle.OUTLINE)
		draw_rect(WORN_RECT, WORN_COLOR)
	if ring <= 0.0:
		return
	var start: float = -PI / 2.0
	draw_arc(RING_CENTER, RING_RADIUS, start, start + TAU * ring, RING_POINTS, RING_COLOR, RING_WIDTH)


## How many wisps rise from the food shown: none, 1 (pasado) or 2 (podrido).
func smells() -> int:
	return int(food)


func _draw_marks() -> void:
	_draw_smell_and_cross(_marks, SMELL_AT, WORN_RECT)


# The wisps from `smell_at` to the left, and a cure's cross in the middle of `corner`.
func _draw_smell_and_cross(on: CanvasItem, smell_at: Vector2, corner: Rect2) -> void:
	for wisp: int in smells():
		var at := smell_at - Vector2(2.0 + wisp * SMELL_STEP_PX, 0.0)
		for dot: Vector2 in SMELL:
			on.draw_rect(Rect2(at + dot, Vector2.ONE).grow(1.0), HudStyle.OUTLINE)
		for dot: Vector2 in SMELL:
			on.draw_rect(Rect2(at + dot, Vector2.ONE), HudStyle.CREAM)
	if cure:
		var middle: Vector2 = corner.get_center().floor()
		for arm: Vector2 in [Vector2(5.0, 1.0), Vector2(1.0, 5.0)]:
			on.draw_rect(Rect2(middle - (arm / 2.0).floor(), arm).grow(1.0), HudStyle.OUTLINE)
		for arm: Vector2 in [Vector2(5.0, 1.0), Vector2(1.0, 5.0)]:
			on.draw_rect(Rect2(middle - (arm / 2.0).floor(), arm), CURE_COLOR)


## telefono-humilde: all that the slot shows, in one value that is another when any of it is.
func looks() -> int:
	return hash([theme_type_variation, icon.visible, icon.texture, icon.modulate, hop_px(), name_label.text, name_label.modulate,
			count_digits.text, count_digits.tone, count_digits.modulate, ring, worn, food, cure, cure_alpha_at(_cure_s) if cure else 0.0])


## la-jaba-en-la-mano: the marks of a slot as large as `wide`, in the same corners, drawn by `on`: the frame
## and the cross of a cure, a worn item's square and the smell of food that has turned.
func draw_marks_on(on: CanvasItem, wide: Vector2) -> void:
	if cure:
		on.draw_rect(Rect2(Vector2.ZERO, wide).grow(-CURE_WIDTH / 2.0), Color(CURE_COLOR, cure_alpha_at(_cure_s)), false, CURE_WIDTH)
	var corner := Rect2(Vector2(WORN_RECT.position.x, floorf(wide.y) - (SIZE.y - WORN_RECT.position.y)), WORN_RECT.size)
	if worn:
		on.draw_rect(corner.grow(1.0), HudStyle.OUTLINE)
		on.draw_rect(corner, WORN_COLOR)
	_draw_smell_and_cross(on, Vector2(floorf(wide.x) - (SIZE.x - SMELL_AT.x), SMELL_AT.y), corner)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit()
		accept_event()


# The key only on the selected slot; a key the atlas cannot draw (a layout's other symbol) falls
# back to the 8 px font in the same corner.
func _show_key() -> void:
	var shown: String = _key if selected else ""
	key_label.text = shown
	key_digits.show_text(shown)
	key_label.visible = not shown.is_empty() and not HudDigits.can_show(shown)


static func _label(rect: Rect2, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = alignment
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
