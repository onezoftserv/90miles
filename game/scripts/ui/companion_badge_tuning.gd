class_name CompanionBadgeTuning
extends Resource
## companion-badge: the badges' lines, size and words, saved as
## res://resources/companion_badge_tuning.tres. Drawing only. Each words entry is (Spanish, English).

const STANDARD_PATH: String = "res://resources/companion_badge_tuning.tres"
const WORDS: Array[StringName] = [&"gone", &"carry", &"cure", &"water", &"hurt", &"fire", &"flask", &"rest", &"fled", &"patrol_in", &"patrol_here", &"dose", &"stay", &"food"]

@export_group("Needs")
## Thirst (0 to 100) at or under which the badge says the companion is thirsty.
@export var thirst_need_at: float = 30.0
## Health (percent of its cap) at or under which it says the companion is hurt.
@export var health_need_at: float = 40.0
## la-jama: hunger (0 to 100) at or under which it says the companion is hungry; the companion calls
## out once as its hunger falls through it.
@export var hunger_need_at: float = 30.0

@export_group("Layout")
## The most badges shown; the party's companion budget is 1 to 3.
@export var max_badges: int = 3
## One badge's height, the gap between badges and the gap to the window above.
@export var badge_height_px: float = 21.0
@export var gap_px: float = 2.0
## The two bars: their width, the health bar's and the thirst bar's height.
@export var bar_width_px: float = 40.0
@export var health_bar_px: float = 4.0
@export var thirst_bar_px: float = 3.0
## The bars' fills (the Salud and Sed ramps' base colours) and their empty track.
@export var health_color: Color = Color(0.41568627, 0.74509804, 0.18823529)
@export var thirst_color: Color = Color(0.38823529, 0.60784314, 1.0)
## la-jama: the hunger bar's fill (the Hambre ramp's base colour), on the thirst bar's row.
@export var hunger_color: Color = Color(0.85098039, 0.62745098, 0.4)
@export var track_color: Color = Color(0.24705882, 0.24705882, 0.45490196)
## Seconds between readings of the companions.
@export var refresh_s: float = 0.25
## The need line's colour for a need, and the name's colour for a companion who is gone.
@export var need_color: Color = Color(0.8745098, 0.44313725, 0.14901961)
@export var gone_color: Color = Color(0.60784314, 0.67843137, 0.71764706)
@export var words: Dictionary[StringName, PackedStringArray] = {}


func word(key: StringName, locale: String = Habla.locale) -> String:
	return HudText.pick(words.get(key, PackedStringArray()), locale)


func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	for key: StringName in WORDS:
		var pair: PackedStringArray = words.get(key, PackedStringArray())
		if pair.size() != 2 or pair[0].is_empty() or pair[1].is_empty():
			found.append("words[%s] needs Spanish and English" % key)
	if max_badges < 1 or badge_height_px < 20.0:
		found.append("a badge needs room for its two lines")
	if thirst_need_at < 0.0 or thirst_need_at > 100.0 or health_need_at < 0.0 or health_need_at > 100.0 or hunger_need_at < 0.0 or hunger_need_at > 100.0:
		found.append("the need lines are percentages")
	return found
