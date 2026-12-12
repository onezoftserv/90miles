class_name StatusIcons
extends RefCounted
## en-la-mala (harsh review 2026-12-12: the Picao row had no icon while every other status row had
## one): the 7×7 icons of the status rows that have no art file, built from pixels in the HUD's
## palette the way SoakLook draws Mojao's drop: Picao's man o' war, Envenenao's skull and Quemao's
## flame, each in its row's colour. Drawing only. Never instantiated.

const ICON_SIZE: int = 7
## The rows' colours, kept equal to meters_hud.tscn's fill colours (a test checks them).
const STING_COLOR: Color = Color(0.6745098, 0.4627451, 0.92156863)
const POISON_COLOR: Color = Color(0.41568628, 0.74509805, 0.1882353)
const BURN_COLOR: Color = Color(0.8509804, 0.627451, 0.4)
## Each icon's rows, top first: `#` outline, `o` the row's colour, `.` clear.
const STING_ROWS: PackedStringArray = [
	"..###..",
	".#ooo#.",
	"#ooooo#",
	".#####.",
	".o.o.o.",
	"o..o..o",
	".o..o..",
]
const POISON_ROWS: PackedStringArray = [
	".#####.",
	"#ooooo#",
	"#o#o#o#",
	"#ooooo#",
	".##o##.",
	"..#o#..",
	"..###..",
]
const BURN_ROWS: PackedStringArray = [
	"...#...",
	"..#o#..",
	"..#oo#.",
	".#ooo#.",
	"#oo#oo#",
	"#ooooo#",
	".#####.",
]

static var _made: Dictionary[StringName, ImageTexture] = {}


## Picao's icon: a man o' war's float and its trailing threads.
static func sting() -> Texture2D:
	return _icon(&"sting", STING_ROWS, STING_COLOR)


## Envenenao's icon: a skull.
static func poison() -> Texture2D:
	return _icon(&"poison", POISON_ROWS, POISON_COLOR)


## Quemao's icon: a flame.
static func burn() -> Texture2D:
	return _icon(&"burn", BURN_ROWS, BURN_COLOR)


## `rows` as an image: `#` in the HUD's outline, `o` in `color`, the rest clear.
static func image_of(rows: PackedStringArray, color: Color) -> Image:
	var image := Image.create(ICON_SIZE, ICON_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y: int in mini(rows.size(), ICON_SIZE):
		for x: int in mini(rows[y].length(), ICON_SIZE):
			var mark: String = rows[y][x]
			if mark == "#":
				image.set_pixel(x, y, HudStyle.OUTLINE)
			elif mark == "o":
				image.set_pixel(x, y, color)
	return image


static func _icon(key: StringName, rows: PackedStringArray, color: Color) -> Texture2D:
	if not _made.has(key):
		_made[key] = ImageTexture.create_from_image(image_of(rows, color))
	return _made[key]
