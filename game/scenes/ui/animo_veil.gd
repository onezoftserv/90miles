class_name AnimoVeil
extends Control
## animo-tiers, ui-shell "Ánimo veil": the screen loses colour and its edges darken by the bound
## player's Ánimo tier (AnimoTier.desaturation and vignette), moving to a tier's levels at
## `veil_rate` per second so a tier change is a slow step and never a flash. It also owns the Ánimo
## mark (ui-shell "Ánimo mark"): the tier's name below the resting tier, or the visions word while
## visions are forced at a tier without them, or the mourning word. en-la-mala (harsh review
## 2026-12-12: a row reading "Visione 80" did not say it was the player's morale): the row's label
## always reads "Ánimo"; a new mark is said once on the notice row (`mark_changed`, RunHud). It reads
## one SurvivalMeters node and writes nothing, so it is the same on the host and on a client.
## Drawing only.

## en-la-mala: the mark changed to `word` ("" once it lifts).
signal mark_changed(word: String)

const SHADER: Shader = preload("res://scenes/ui/animo_veil.gdshader")
const LEVEL_EPSILON: float = 0.001

## ultima-vuelta: the language of its words, asked each time (unless one was set by hand): the pause menu may change it
## in the middle of a run.
var locale: String = "":
	get:
		return Habla.locale if locale.is_empty() else locale
## The Ánimo row (MetersHud sets it), or null: its label keeps reading "Ánimo".
var row: MeterBar = null

var _meters: SurvivalMeters = null
var _material: ShaderMaterial = ShaderMaterial.new()
var _copy: BackBufferCopy = BackBufferCopy.new()
var _rect: ColorRect = ColorRect.new()
var _desaturation: float = 0.0
var _vignette: float = 0.0
var _mark: String = ""
# lo-dicho-dicho: what the mark is, whatever its word: another language is no news.
var _mark_id: StringName = &""


func _init() -> void:
	name = &"AnimoVeil"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_copy)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_material.shader = SHADER
	_rect.material = _material
	add_child(_rect)
	visible = false
	resized.connect(_fit)


func _ready() -> void:
	_fit()


## Follows `meters` from now on; null clears the veil and the mark at once.
func bind(meters: SurvivalMeters) -> void:
	_meters = meters
	if meters == null:
		_show(0.0, 0.0)
		_set_mark("")
		return
	# A body bound in a low tier (a watched teammate, a rejoin) shows its veil at once.
	var tier: AnimoTier = _tier()
	_show(tier.desaturation if tier != null else 0.0, tier.vignette if tier != null else 0.0)
	_refresh_mark()


## One frame: the levels move toward the tier's, and the mark follows.
func step(delta: float) -> void:
	if _meters == null or not is_instance_valid(_meters):
		return
	var tier: AnimoTier = _tier()
	var dead: bool = _meters.dead
	var want_grey: float = tier.desaturation if tier != null and not dead else 0.0
	var want_edge: float = tier.vignette if tier != null and not dead else 0.0
	var by: float = _meters.animo.veil_rate * delta
	_show(move_toward(_desaturation, want_grey, by), move_toward(_vignette, want_edge, by))
	_refresh_mark()


## How much colour the screen has lost now, 0 to 1.
func desaturation() -> float:
	return _desaturation


## How deep the dark edge is now, 0 to 1.
func vignette() -> float:
	return _vignette


## The Ánimo mark now: the tier's, the visions' or the mourning word, "" at rest.
func mark_text() -> String:
	return _mark


func _tier() -> AnimoTier:
	return _meters.animo_tier_data() if _meters != null and is_instance_valid(_meters) else null


func _refresh_mark() -> void:
	var text: String = ""
	var id: StringName = &""
	var tier: AnimoTier = _tier()
	if tier != null and not _meters.dead:
		# Forced visions at a tier that has none of its own name themselves; else the tier does.
		if _meters.hallucinating and not tier.phantoms:
			text = _meters.animo.vision_word(locale)
			id = &"visions"
		elif _meters.animo_tier > 0:
			text = tier.display_name(locale)
			id = StringName("tier_%d" % _meters.animo_tier)
		elif Luto.carries(_meters):
			# luto: at a resting tier the row names the weight that holds Ánimo under its ceiling.
			text = DueloTuning.standard().luto_word(locale)
			id = &"luto"
	_set_mark(text, id)


func _set_mark(text: String, id: StringName = &"") -> void:
	var changed: bool = id != _mark_id
	_mark = text
	_mark_id = id
	if row != null and row.label != null and row.label.text != row.label_text:
		row.label.text = row.label_text
	if changed:
		mark_changed.emit(text)


func _show(grey: float, edge: float) -> void:
	_desaturation = grey
	_vignette = edge
	visible = grey > LEVEL_EPSILON or edge > LEVEL_EPSILON
	_material.set_shader_parameter(&"desaturation", grey)
	_material.set_shader_parameter(&"vignette", edge)


func _fit() -> void:
	_material.set_shader_parameter(&"size_px", size)
	var tuning: AnimoTuning = AnimoTuning.load_default()
	_material.set_shader_parameter(&"edge_px", tuning.veil_edge_px)
	_material.set_shader_parameter(&"edge_color", tuning.veil_color)
