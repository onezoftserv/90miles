class_name SunkenVaultLook
extends Node2D
## los-yates (art-pass "The six yachts"): one sunken vault as this peer draws it: the hull shut with what
## it holds showing on deck, the same hull with its hatch forced, or what the sand left out. Sorted with
## the bodies by its waterline. Drawing only: it reads its keeper and changes nothing.

const FRAME: Vector2 = Vector2(48.0, 32.0)
## The frame's top-left from the cell's centre: the waterline (row 27) lies 4 px south of the centre.
const OFFSET: Vector2 = Vector2(-24.0, -23.0)

var keeper: SunkenVaults = null
var index: int = -1
## The frame drawn now (-1 before the first).
var frame: int = -1


## Draws vault `of_index` of `of_keeper`.
func bind(of_keeper: SunkenVaults, of_index: int) -> void:
	keeper = of_keeper
	index = of_index
	refresh()


func _process(_delta: float) -> void:
	refresh()


## Redraws when the vault's state asks for another frame.
func refresh() -> void:
	var now: int = frame_for(keeper.pois[index].sunken_vault, keeper.states[index]) if keeper != null else -1
	if now != frame:
		frame = now
		queue_redraw()


## The frame of `vault` in `state`.
static func frame_for(vault: SunkenVaultData, state: int) -> int:
	match state:
		SunkenVaults.State.OPENED:
			return vault.opened_frame
		SunkenVaults.State.BURIED:
			return vault.buried_frame
	return vault.shut_frame


func _draw() -> void:
	if keeper == null or frame < 0:
		return
	var sheet: Texture2D = keeper.pois[index].sunken_vault.sheet
	if sheet != null:
		draw_texture_rect_region(sheet, Rect2(OFFSET, FRAME), Rect2(Vector2(FRAME.x * frame, 0.0), FRAME))
