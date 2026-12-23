class_name AnimoTier
extends Resource
## animo-tiers, survival-meters "Ánimo tiers": one step of Ánimo (morale). A player enters the tier
## when morale falls below `enter_below` and leaves it, upward, only once morale is back at `leave_at`
## or more; the gap between the two is what keeps the tier from flickering. The numbers live in
## res://resources/animo_tuning.tres, never here.

@export var id: StringName = &""
## The word on the HUD's Ánimo mark, Spanish first; the resting tier shows none.
@export var name_es: String = ""
@export var name_en: String = ""
## Morale below this enters the tier (coming from a higher one).
@export var enter_below: float
## Morale at this or more leaves the tier for the one above.
@export var leave_at: float
## Client drawing: how much colour the screen loses (0 to 1) and how deep the dark edge is (0 to 1).
@export var desaturation: float
@export var vignette: float
## Host: energy lost per second in this tier, never taking energy below `energy_floor`.
@export var energy_per_s: float
@export var energy_floor: float
## The player sees los aparecidos in this tier (the synced `hallucinating` flag is on).
@export var phantoms: bool
## al-despertar: what the notice says after the word when a player falls into the tier: what it does to them, and
## what lifts it. "" says nothing more.
@export var means_es: String = ""
@export var means_en: String = ""


func display_name(locale: String = Habla.locale) -> String:
	return name_en if locale == "en" and not name_en.is_empty() else name_es


func means(locale: String = Habla.locale) -> String:
	return means_en if locale == "en" and not means_en.is_empty() else means_es
