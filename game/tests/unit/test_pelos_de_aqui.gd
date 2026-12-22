extends GutTest
## pelos-de-aqui (art-pass "Eight heads that are told apart"): the eight heads a player is offered before
## winning any are eight tones, none of them the orange of a flare.

const PARTS: String = "res://assets/art/characters/parts/%s.png"
const FLARE_ORANGE: String = "df7126"
const OUTLINE: String = "000000"


# The two colours a head's front cell uses most, the outline apart.
func _tones(hair: StringName) -> PackedStringArray:
	var cell: Image = (load(PARTS % hair) as Texture2D).get_image().get_region(Rect2i(0, 0, 32, 32))
	var count: Dictionary[String, int] = {}
	for y: int in 32:
		for x: int in 32:
			var pixel: Color = cell.get_pixel(x, y)
			if pixel.a > 0.5 and pixel.to_html(false) != OUTLINE:
				count[pixel.to_html(false)] = count.get(pixel.to_html(false), 0) + 1
	var tones: Array[String] = count.keys()
	tones.sort_custom(func(a: String, b: String) -> bool: return count[a] > count[b])
	return PackedStringArray(tones)


func test_a_solo_player_is_offered_eight_heads_of_eight_tones() -> void:
	var seen: Array[String] = []
	for hair: StringName in Pinta.HAIRS:
		var tones: PackedStringArray = _tones(hair)
		assert_false(tones.has(FLARE_ORANGE), "%s: no carrot" % hair)
		var tone: String = "%s %s" % [tones[0], tones[1]]
		assert_false(seen.has(tone), "%s: a tone of its own (%s)" % [hair, tone])
		seen.append(tone)
	assert_eq(seen.size(), 8)
