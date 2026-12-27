class_name TeammateBlock
extends VBoxContainer
## One teammate in the HUD's top-right list (ui-shell "HUD layout", "Teammate state word";
## hud-window-kit design D7, owner answer B1; el-tablero): a 104x20 block of two 10 px lines. The first
## line is a 6x6 chip in the teammate's clothing base colour and the teammate's name, whole (16 letters
## fit); the second a 34x6 health bar on the Salud ramp and the state word ("Cayó" and "Murió" in the alert
## red, "Sin conexión" and "Sin señal" in grey). Brogue's sidebar gives every ally the player's health row and a state
## line (`printMonsterInfo`); SPD's `HealthBar.level` rounds a sliver of health up to a whole pixel.
## la-travesia (ui-shell "Teammates show thirst"): the bar cell stacks two bars, health over a
## thinner thirst bar on the Sed ramp (34x6 over 34x4, sharing a 1 px line), from the thirst every
## peer already receives; a dead teammate shows none.
## It only shows what RunHud hands it; it never reads the session.

## The clothing ramps: row 0 the key ramp, row n + 1 look slot n; column 1 the base shade.
const PLAYER_RAMPS: Texture2D = preload("res://assets/art/palette/player_ramps.png")
const BASE_SHADE: int = 1
## How far that colour goes towards white where it writes a name, so it reads over the sea and the grass.
const NAME_LIGHTEN: float = 0.6
## "Sin conexión" in the kit's grey (#9badb7, 6.84:1 on the dark window).
const DROPPED_COLOR: Color = Color(0.60784314, 0.67843137, 0.71764706)
const DROPPED_WORD: String = "Sin conexión"
## me-estan-llamando: a teammate whose phone took them out of the game, in the same grey.
const AWAY_WORD: String = "Al teléfono"
## amigo-sin-senal: a teammate whose client has gone quiet, in the same grey.
const SILENT_WORD: String = "Sin señal"
## te-esperan: a teammate lying down to rest, whom the rest of the party can join.
const RESTING_WORD: String = "Descansa"
## uno-se-apura: a teammate who has done nothing at all for a good while, in the same grey.
const IDLE_WORD: String = "En la luna"
## quien-fue: a teammate on a crossing this player is not on, and one who is across while this player is still on the
## island, in the same grey.
const AT_SEA_WORD: String = "En la mar"
const ACROSS_WORD: String = "Ya cruzó"
## donde-se-metio: the coast guard has them, or rowed them away; in the alert red, with the seconds until they
## are set ashore again when that is known ("Preso 54 s").
const TAKEN_WORD: String = "{Preso|Presa}"
## que-se-vea-de-lejos: the block by the size of the letters: its two rows (large ones stand closer than a list's, so
## three friends end where the crew's list always could), the bars' width and how tall each bar is.
const ROW_PX: Array[Vector2] = [Vector2(10.0, 10.0), Vector2(15.0, 14.0)]
const BARS_PX: Array[Vector3] = [Vector3(34.0, 4.0, 2.0), Vector3(26.0, 5.0, 4.0)]
const WIDE_PX: Array[float] = [104.0, 108.0]
const GAP_PX: float = 3.0
const CHIP_PX: float = 6.0

static var _ramps: Image = null

## The teammate's name, health and state word as shown, for tests and for `RunHud.teammate_rows`.
var teammate_name: String = ""
var health: float = 0.0
var state: String = ""
## What they are sent for, as shown.
var errand: String = ""
## The teammate's thirst as shown (0-100), and whether its bar shows.
var thirst: float = 0.0
var thirst_shown: bool = false

@onready var name_label: Label = $Head/Name
@onready var chip: ColorRect = $Head/ChipCell/Ring/Chip
@onready var bar: ProgressBar = $Row/BarCell/Bar
@onready var state_label: Label = $Row/State
@onready var thirst_box: Control = $Row/BarCell/Thirst
@onready var thirst_bar: ProgressBar = $Row/BarCell/Thirst/Bar

var _letters: int = -1


func _ready() -> void:
	dress()


## Lays the block out for the letters asked for now.
func dress() -> void:
	if _letters == Letra.size:
		return
	_letters = Letra.size
	var rows: Vector2 = ROW_PX[_letters]
	var bars: Vector3 = BARS_PX[_letters]
	var letter: float = Letra.row_px()
	Letra.dress(name_label, true)
	Letra.dress(state_label, true)
	add_theme_constant_override(&"separation", int(rows.x - letter))
	custom_minimum_size.y = rows.x + rows.y
	var ring := chip.get_parent() as Control
	ring.position.y = floorf((letter - ring.size.y) / 2.0)
	var wide: float = WIDE_PX[_letters]
	custom_minimum_size.x = wide
	(name_label.get_parent() as Control).custom_minimum_size = Vector2(wide, letter)
	(state_label.get_parent() as Control).custom_minimum_size = Vector2(wide, letter)
	name_label.custom_minimum_size = Vector2(wide - GAP_PX - CHIP_PX, letter)
	state_label.custom_minimum_size = Vector2(wide - GAP_PX - bars.x, letter)
	var cell := thirst_box.get_parent() as Control
	cell.custom_minimum_size = Vector2(bars.x, letter)
	# The two bars share the line between them.
	var top: float = floorf((letter - bars.y - bars.z - 3.0) / 2.0)
	_lay(bar, cell.get_node(^"Outline") as Control, Vector2(0.0, top), Vector2(bars.x, bars.y + 2.0))
	thirst_box.position = Vector2(0.0, top + bars.y + 1.0)
	thirst_box.size = Vector2(bars.x, bars.z + 2.0)
	_lay(thirst_bar, thirst_box.get_node(^"Outline") as Control, Vector2.ZERO, thirst_box.size)


static func _lay(filled: Control, frame: Control, at: Vector2, extent: Vector2) -> void:
	frame.position = at
	frame.size = extent
	filled.position = at + Vector2.ONE
	filled.size = extent - Vector2(2.0, 2.0)


## The base shade of look slot `slot`'s clothing ramp.
static func chip_color(slot: int) -> Color:
	if _ramps == null:
		_ramps = PLAYER_RAMPS.get_image()
	if _ramps == null:
		return HudStyle.CREAM
	var row: int = clampi(slot + 1, 1, _ramps.get_height() - 1)
	var color: Color = _ramps.get_pixel(BASE_SHADE, row)
	color.a = 1.0
	return color


## cual-es-cual: the ink of the name of whoever has look slot `slot`, wherever it is written in the world: their arrow,
## over their head, over their crab.
static func ink_of(slot: int) -> Color:
	return chip_color(slot).lerp(Color.WHITE, NAME_LIGHTEN)


## Shows one teammate: their name, health (0-100), state word ("" for none) and look slot.
## cada-cual-lo-suyo: with no state to say, what they are looking for ("sogas") in its place.
func show_teammate(shown_name: String, shown_health: float, shown_state: String, look_slot: int, shown_errand: String = "") -> void:
	dress()
	teammate_name = shown_name
	health = shown_health
	state = shown_state
	name_label.text = shown_name
	chip.color = chip_color(look_slot)
	# A sliver of health never reads as empty: at least one whole pixel of fill (SPD HealthBar.level).
	var shown: float = shown_health
	if shown_health > 0.0:
		shown = maxf(shown_health, 100.0 / bar.size.x if bar.size.x > 0.0 else 5.0)
	bar.value = shown
	errand = shown_errand if shown_state.is_empty() else ""
	state_label.text = shown_state if errand.is_empty() else errand
	_fit(name_label)
	_fit(state_label)
	if shown_state.is_empty():
		state_label.theme_type_variation = &""
		state_label.add_theme_color_override(&"font_color", DROPPED_COLOR)
	elif shown_state in [DROPPED_WORD, AWAY_WORD, SILENT_WORD, RESTING_WORD, IDLE_WORD, AT_SEA_WORD, ACROSS_WORD]:
		state_label.theme_type_variation = &""
		state_label.add_theme_color_override(&"font_color", DROPPED_COLOR)
	else:
		state_label.remove_theme_color_override(&"font_color")
		state_label.theme_type_variation = &"AlertLabel"


# segunda-lectura: whole in its place: what has no room there in large letters, as a name of 16, is read in the small ones.
static func _fit(label: Label) -> void:
	Letra.dress(label, true, Letra.Size.NORMAL if Letra.width_px(label.atr(label.text)) > label.custom_minimum_size.x else Letra.size)


## Shows the teammate's thirst (0-100) under the health bar, or hides it (`shown` false: dead).
func show_thirst(shown_thirst: float, shown: bool) -> void:
	thirst = shown_thirst
	thirst_shown = shown
	thirst_box.visible = shown
	var value: float = shown_thirst
	if shown_thirst > 0.0:
		value = maxf(shown_thirst, 100.0 / thirst_bar.size.x if thirst_bar.size.x > 0.0 else 5.0)
	thirst_bar.value = value


## "<name> <health> <state>", the row text the tests read.
func summary() -> String:
	return ("%s %d %s" % [teammate_name, roundi(health), state]).strip_edges()
