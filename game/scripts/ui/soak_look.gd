class_name SoakLook
extends RefCounted
## empapao: how "Mojao" is drawn, in one place: the status row's 7×7 drop (built from pixels in the
## HUD's palette, so no new art file) and where the drips beside a soaked figure sit at a given
## time. Drawing only. Never instantiated.

## The palette's light blue (#5fcde4): the drop's body, the row's word and its bar.
const BLUE: Color = Color(0.37254903, 0.8039216, 0.89411765)
const ICON_SIZE: int = 7
## The drop's rows, top first: `#` outline, `o` body, `.` clear.
const ICON_ROWS: PackedStringArray = [
	"...#...",
	"..#o#..",
	"..#o#..",
	".#ooo#.",
	".#ooo#.",
	".#ooo#.",
	"..###..",
]

static var _icon: ImageTexture = null


## The status row's icon, made once.
static func icon() -> Texture2D:
	if _icon == null:
		var image := Image.create(ICON_SIZE, ICON_SIZE, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.0, 0.0, 0.0, 0.0))
		for y: int in ICON_SIZE:
			for x: int in ICON_SIZE:
				var mark: String = ICON_ROWS[y][x]
				if mark == "#":
					image.set_pixel(x, y, HudStyle.OUTLINE)
				elif mark == "o":
					image.set_pixel(x, y, BLUE)
		_icon = ImageTexture.create_from_image(image)
	return _icon


## Where drip `index` of `tuning.drip_count` is at `time_s`, relative to the middle of the figure's
## shoulders, in whole px: the drips hang left and right of the body in turn and fall
## `tuning.drip_fall_px` in `tuning.drip_s`, each started a share of that time after the one before.
## With `still` (Reducir destellos) each hangs where it starts.
static func drip_offset(index: int, time_s: float, tuning: SoakTuning, still: bool = false) -> Vector2:
	var side: float = -1.0 if index % 2 == 0 else 1.0
	@warning_ignore("integer_division")
	var across: float = side * (5.0 + float(index / 2) * 2.0)
	if still or tuning.drip_s <= 0.0 or tuning.drip_count <= 0:
		return Vector2(across, 0.0)
	var phase: float = fposmod(time_s / tuning.drip_s + float(index) / float(tuning.drip_count), 1.0)
	return Vector2(across, floorf(phase * tuning.drip_fall_px))
