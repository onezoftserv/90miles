class_name RecipeData
extends ContentData
## One craftable thing, one .tres per id in game/resources/recipes/: inputs, tools, station,
## shared build site, time, skill and output. Non-item outputs (structure, vessel, upgrade) are
## named by the recipe id (scene game/scenes/structures/<id>.tscn). NPC-only crafts live here.
## Sources: crafting-inventory spec, GAME_DESIGN.md section 6, ITEMS.md.

## Where the craft happens.
enum Station {
	NONE,
	WORKBENCH,
	FIRE,
}

## What the recipe produces.
enum OutputKind {
	ITEM,
	STRUCTURE,
	VESSEL,
	VESSEL_UPGRADE,
	VESSEL_REPAIR,
	## el-ciclon: a raft job that ties the raft down against the storm key's hurricane (appended, so
	## every saved kind keeps its number).
	VESSEL_TIE,
}

## Who can craft it.
enum Availability {
	KNOWN,
	TAUGHT_BY_NPC,
	NPC_CRAFTS,
}

## Spanish description.
@export_multiline var description_es: String = ""
## English description.
@export_multiline var description_en: String = ""
## Craft-list icon; may be null for ITEM outputs (the UI uses the output's sprite).
@export var icon: Texture2D = null

@export_group("Inputs and Tools")
## Item id -> count consumed. For items with durability > 1 the count spends uses.
@export var inputs: Dictionary[StringName, int] = {}
## Item tag -> count of any items with that tag, consumed the same way (fire: TINDER 1).
@export var input_tags: Dictionary[DataEnums.ItemTag, int] = {}
## Capabilities the crafter must carry; never consumed.
@export var tools: Array[DataEnums.Capability] = []
## Durability each required tool loses per craft.
@export var tool_wear: int = 1
## Optional speed-up: time becomes that item's tool_action_time_s and it spends 1 use.
@export var fast_tool: DataEnums.Capability = DataEnums.Capability.NONE
## VESSEL_UPGRADE recipe ids the target vessel must already have (sail needs mast).
@export var requires_upgrade_ids: Array[StringName] = []

@export_group("Crafting")
## NONE (placed in the world), WORKBENCH or FIRE.
@export var station: Station = Station.WORKBENCH
## Places a shared build site: anyone deposits, progress is shared, advances only while someone works.
@export var build_site: bool = false
## Work seconds at base speed.
@export var time_s: float = 0.0
## Skill that speeds the craft and earns XP.
@export var skill: DataEnums.Skill = DataEnums.Skill.NONE
## Speed multiplier when the crafter's background skill matches skill.
@export var skill_speed_multiplier: float = 1.0
## Skill XP on completion.
@export var skill_xp: int = 0
## Terrains where a STRUCTURE or VESSEL may be placed; empty means any land.
@export var placement_terrain: Array[DataEnums.Terrain] = []
## A build site's stages, in order (crafting-inventory "Build stages"): empty means not staged. A
## staged site is worked by holding interact, and its work stops at a stage whose inputs are missing.
@export var stages: Array[BuildStageData] = []
## Energy each worker pays per second of work on the build site (crafting-inventory "Work costs").
@export var work_energy_per_s: float = 0.0
## Thirst each worker pays per second of work on the build site, on top of the normal drain.
@export var work_thirst_per_s: float = 0.0
## With a work cost in energy: how fast a worker with no energy still works (owner Q4 (a): the raft's
## 0.25, a quarter speed), paying `work_thirst_per_s` per second held and no energy. 0 stops the work.
@export var exhausted_work_factor: float = 0.0

## el-ciclon: the weathers (ids) during which the recipe is offered at all, while one of them is
## warned or falling (`offered_in`); empty: in any weather. The hand-dug pit lists the hurricane.
@export var only_in_weather: Array[StringName] = []

@export_group("Ground craft")
## Made without a workbench (crafting-inventory "Ground craft", fire-anywhere): a STRUCTURE the
## player makes on the cell they stand on by holding interact for `time_s` (or the carried fast
## tool's time) with every input carried. Never a build site and never on the bench's list.
@export var ground_craft: bool = false
## Energy the hold costs when no fast tool is carried (lighting by friction).
@export var ground_energy: float = 0.0
## la-nasa, salpreso (crafting-inventory "Ground craft in hand"): with ids here, the ground recipe is
## offered only while one of these items is the one in the player's hand (the selected slot), and it
## is tried before the ground recipes that list none. Empty: offered whatever is in hand.
@export var ground_in_hand_ids: Array[StringName] = []
## la-pala: the verb the ground craft prompt says for this recipe (a HUD prompt verb id, "dig_pit":
## "Cavar"); empty says the ground craft's own ("Armar").
@export var ground_prompt_id: StringName = &""
## el-ciclon (crafting-inventory "Digging in by hand"): the ground recipe is offered only while the
## player has nothing in hand, and it is tried with the recipes that ask for an item in hand, before
## the rest (the hand-dug pit).
@export var ground_bare_hands: bool = false
## A fire's burn time in seconds when it is built from this recipe; 0 uses CraftingTuning.fire_burn_s.
@export var burn_s: float = 0.0

@export_group("Dismantle")
## desbaratar (crafting-inventory "Taking a structure down"): seconds a player holds interact on the
## finished STRUCTURE to take it down; 0 means it cannot be taken down.
@export var dismantle_s: float = 0.0
## Item id -> count the player who takes it down gets back (what does not fit lies on its cell).
## A carried kit is an item here like any other (the rain catcher's `rain_catcher_kit`).
@export var dismantle_returns: Dictionary[StringName, int] = {}
## la-nevera (crafting-inventory "A structure names its take-down verb"): the HudText prompt id of
## taking it down (`pick_up`: the open cooler is picked up, not taken apart); empty: "Desarmar".
@export var dismantle_prompt_id: StringName = &""

@export_group("Output")
## ITEM, STRUCTURE, VESSEL, VESSEL_UPGRADE, VESSEL_REPAIR or VESSEL_TIE.
@export var output_kind: OutputKind = OutputKind.ITEM
## Item id produced; ITEM outputs only.
@export var output_item_id: StringName = &""
## Units produced for ITEM outputs.
@export var output_count: int = 1
## VESSEL: max and starting integrity (raft 100); overrides RouteData.vessel_integrity.
@export var vessel_integrity: float = 0.0
## VESSEL_UPGRADE: bonus to max integrity, also added to the vessel's integrity when it is fitted
## (island-stop D3). VESSEL_REPAIR: integrity restored, never above the maximum.
@export var integrity_delta: float = 0.0
## VESSEL_UPGRADE: what the fitting does at sea beyond the maximum (scope VESSEL), such as the
## defensas' VESSEL_HAZARD_DAMAGE or the toldo's VESSEL_DECK_SHADE (island-stop D3).
@export var vessel_modifiers: Array[ModifierData] = []

@export_group("Structure Yield")
## Item id a STRUCTURE yields (solar still: still_cup).
@export var produces_item_id: StringName = &""
## Units per yield.
@export var produce_count: int = 0
## In-game hours between yields (1 h = 30 s real time); 0 means no timed yield.
@export var produce_every_game_hours: float = 0.0
## WeatherData id that triggers one yield (rain catcher: squall; it takes any other rain as well).
@export var produce_on_weather_id: StringName = &""

@export_group("Animo")
## animo-auras: the Ánimo aura the finished structure carries (a row of
## res://resources/animo_auras.tres); empty carries none. A structure that can be lit carries it
## only while lit.
@export var animo_aura_id: StringName = &""

@export_group("Crafting list")
## Where the recipe sits on the bench's list (inventory-hud "Crafting list contents"): lower first,
## recipes of one order by Spanish name. The structures a new player needs first carry a low order
## (the fire 10, the rain catcher 20); a recipe that sets none sorts after them.
@export var list_order: int = 100

@export_group("Availability")
## KNOWN, TAUGHT_BY_NPC (kept by carry-over) or NPC_CRAFTS (only that companion crafts it).
@export var availability: Availability = Availability.KNOWN
## NPC id who teaches or crafts it.
@export var npc_id: StringName = &""
## Recetas de oficio: the backgrounds that know this recipe from the start. Empty: every player
## knows it. A player of another background makes it only once the run taught it to them (an NPC's
## favour, a found text: EffectData TEACH_RECIPE). Never set on a recipe a run needs to be won.
@export var backgrounds: Array[StringName] = []
## el-manual: no background knows it from the start. Only the run gives it: a solved puzzle teaches
## it, or somebody lends it for a few uses (EffectData TEACH_RECIPE). Never set on a recipe a run
## needs to be won.
@export var taught_only: bool = false


## True when only some backgrounds know it from the start (recetas-de-oficio).
func is_oficio() -> bool:
	return not backgrounds.is_empty()


## Whether a player of `background_id` knows it with nothing learned: an open recipe, or one of
## that background's own.
func open_to(background_id: StringName) -> bool:
	if taught_only:
		return false
	return backgrounds.is_empty() or (not background_id.is_empty() and backgrounds.has(background_id))


## True for a build-site recipe that lists stages.
func is_staged() -> bool:
	return not stages.is_empty()


## True when working its build site costs energy or thirst.
func has_work_cost() -> bool:
	return work_energy_per_s > 0.0 or work_thirst_per_s > 0.0


## el-ciclon: whether the recipe is offered under `climate`: always when it names no weather, else
## only while one of its weathers falls or is warned (null climate: not offered).
func offered_in(climate: ClimateState) -> bool:
	if only_in_weather.is_empty():
		return true
	if climate == null:
		return false
	return only_in_weather.has(climate.weather_id) or (not climate.pending_weather_id.is_empty() and only_in_weather.has(climate.pending_weather_id))


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"inputs": &"items",
		&"ground_in_hand_ids": &"items",
		&"dismantle_returns": &"items",
		&"requires_upgrade_ids": &"recipes",
		&"output_item_id": &"items",
		&"produces_item_id": &"items",
		&"produce_on_weather_id": &"weather",
		&"only_in_weather": &"weather",
		&"npc_id": &"npcs",
		&"backgrounds": &"backgrounds",
	}


## What this recipe makes and is for, in `locale`: Spanish where there is no English.
func get_description(locale: String = Habla.locale) -> String:
	return description_en if locale.begins_with("en") and not description_en.is_empty() else description_es
