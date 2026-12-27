class_name DrinkSpot
extends Interactable
## A shore of drinkable water (island-generation "Drinking from the lagoon"): holding interact for
## the layout's hold time applies the layout's drink effects to the drinker. The interaction runs
## on the host (or offline), so the effects are the host's; a delayed one waits in the drinker's
## meters. The water never runs dry.

## What one drink does (IslandLayoutData.drink_effects).
var effects: Array[EffectData] = []


## el-precio-dicho: what its prompt says ("[E] Beber agua salobre"); it was a bare key.
const PROMPT: StringName = &"drink_shore"


func _init() -> void:
	prompt_id = PROMPT


func _ready() -> void:
	interacted.connect(_on_interacted)


## lo-que-cuesta: what a drink does to `by`, as the use of an item says it ("Sed +10 · Sed -5 a los 30 s"): the
## salt takes half of it back.
func effect_text(by: PlayerBody, words: HudText, locale: String) -> String:
	var drink := ItemUseData.new()
	drink.effects = effects
	return EffectLine.text(drink, by, null, words, locale)


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or player.meters.dead:
		return
	for effect: EffectData in effects:
		EffectApplier.apply(effect, player, null)
