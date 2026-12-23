class_name PrizeRow
extends HBoxContainer
## el-premio-en-la-mano: one prize on the run summary: its picture in a lit well, its name in the ink of a
## title and what it is good for under it. A prize with no picture of its own shows its kind's mark, or a
## star. Built in code, like SummaryRow; drawing only.

const WELL_PX: float = 20.0
const ICON_PX: float = 16.0
## The names' ink: the palette's blue, 8:1 on the paper.
const TITLE_INK: Color = HudStyle.TRACK
## en-que-paro: the marks (SummaryArt) of the prizes that are no thing: an ending, islands, people.
const ART: SummaryArt = preload(SummaryArt.STANDARD_PATH)
## la-vitrina: a new cay, a new way off and a new ending show the picture they have on the Recuerdos page.
const KEPT: VitrinaArt = preload(VitrinaArt.STANDARD_PATH)
const KEPT_PX: Vector2 = Vector2(18.0, 16.0)
const KIND_MARKS: Dictionary[RunPrize.Kind, StringName] = {
	RunPrize.Kind.ENDING: &"ending",
	RunPrize.Kind.SIGHTS: &"islands",
	RunPrize.Kind.PEOPLE: &"company",
}

var prize: RunPrize = null
var title: Label = Label.new()
var use: Label = Label.new()
var well: Panel = Panel.new()
var icon: TextureRect = TextureRect.new()


func _init(shown: RunPrize) -> void:
	prize = shown
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 6)
	well.name = "Well"
	well.theme_type_variation = &"HudSlotSelected"
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.custom_minimum_size = Vector2(WELL_PX, WELL_PX)
	well.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(well)
	icon.name = "Icon"
	icon.texture = shown.icon
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2.ONE * (WELL_PX - ICON_PX) * 0.5
	icon.size = Vector2.ONE * ICON_PX
	var kept: Texture2D = _kept_picture(shown)
	if kept != null:
		icon.texture = kept
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.clip_contents = true
		icon.position = (Vector2.ONE * WELL_PX - KEPT_PX) * 0.5
		icon.size = KEPT_PX
	elif shown.icon == null and KIND_MARKS.has(shown.kind):
		icon.texture = ART.marks[KIND_MARKS[shown.kind]]
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	elif shown.icon == null:
		icon.draw.connect(_draw_star)
	well.add_child(icon)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override(&"separation", 2)
	add_child(words)
	for label: Label in [title, use]:
		label.theme_type_variation = &"PanelLabel"
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		HudStyle.keep_rows(label)
		words.add_child(label)
	title.name = "Title"
	title.text = shown.title()
	title.add_theme_color_override(&"font_color", TITLE_INK)
	use.name = "Use"
	use.text = shown.use
	use.visible = not shown.use.is_empty()


# la-vitrina: what the Recuerdos page will show for `shown`, or null for the prizes it has no picture of.
static func _kept_picture(shown: RunPrize) -> Texture2D:
	if shown.first_sight != null:
		return KEPT.of_sight(shown.first_sight, true)
	return KEPT.of_ending(shown.id, true) if shown.kind == RunPrize.Kind.ENDING and KEPT.ending_ids.has(shown.id) else null


## A little four-pointed star, for a prize that is no thing.
func _draw_star() -> void:
	var mid: Vector2 = Vector2.ONE * ICON_PX * 0.5
	for arm: Rect2 in [Rect2(-1.0, -6.0, 2.0, 12.0), Rect2(-6.0, -1.0, 12.0, 2.0), Rect2(-3.0, -3.0, 6.0, 6.0)]:
		icon.draw_rect(Rect2(mid + arm.position, arm.size), HudStyle.SUN)
