class_name SetPieceData
extends ContentData
## A scripted mini-situation (a Brogue-style 'machine'): at most one per island, or rolled
## during a crossing. Holds location filters, triggers, placement, spawns, contents and
## choices. Files live in game/resources/set_pieces/. Sources: ISLANDS set-piece table.

@export_group("Text")
## Situation text.
@export_multiline var description_es: String = ""
## English situation text.
@export_multiline var description_en: String = ""
## letra-fresca: what else a place to look at says to whoever reads it again, in this run or another, as
## IslandSignData.more_texts.
@export var more_descriptions: PackedStringArray = PackedStringArray()

@export_group("Where")
## ISLAND or CROSSING.
@export var context: DataEnums.SceneContext = DataEnums.SceneContext.ISLAND
## Chain family filter, OR with chain_ids.
@export var chain_families: Array[DataEnums.ChainFamily] = []
## Chain variant ids filter, OR with chain_families.
@export var chain_ids: Array[StringName] = []
## Distance bands allowed; empty means any band.
@export var distance_bands: Array[DataEnums.DistanceBand] = []
## POI ids: at least one must be present; the first present anchors the set piece.
@export var required_poi_ids: Array[StringName] = []

@export_group("When")
## Run-state gates (after a companion dies, 2+ players).
@export var trigger_conditions: Array[ConditionData] = []
## Earliest island number it can appear on.
@export var min_island: int = 1
## Pick weight (TBD).
@export var weight: float = 1.0
## Extra roll (0..1) once picked.
@export var chance: float = 1.0
## At most once per run (false for the_funeral).
@export var once_per_run: bool = true

@export_group("Placement")
## Where it goes; ignored when anchored by a POI or in a CROSSING.
@export var placement: DataEnums.Placement = DataEnums.Placement.BEACH
## Distance from shore in tiles, for OFFSHORE placement.
@export var offshore_distance_tiles: int = 0
## How long it lasts, in seconds; 0 means until resolved.
@export var duration_s: float = 0.0
## Prefab (asset).
@export var scene: PackedScene = null
## animo-auras: the Ánimo aura it carries (a row of res://resources/animo_auras.tres), which lifts
## or sinks the morale of players near it; empty carries none. A set piece with one stands on an
## island as a place to look at (AnimoPlaces), at most one per island.
@export var animo_aura_id: StringName = &""
## luto: a place of someone lost (a wrecked raft). The rite can be held beside it, once, and from
## then on it carries the rite's aura instead of its own.
@export var memorial: bool = false
## cada-uno-en-su-lao: on an island where this POI stands (under its own look, PoiLooks.other), the piece
## is that place, never a second one like it: its aura and its rite are beside the POI, which is drawn
## already, and its line is the POI's own description. Empty: the piece always stands on its own.
@export var stands_at_poi_id: StringName = &""
## cada-cayo-suena: what it sounds like while it is open (the queue's murmur, the wedding's music), or
## null.
@export var voice: PlaceVoice = null

@export_group("Contents")
## Creatures and NPCs it brings (the only place SpawnEntryData CREATURE/NPC is allowed).
@export var spawns: Array[SpawnEntryData] = []
## Items it holds.
@export var contents: Array[SpawnEntryData] = []
## Effects applied immediately when it starts.
@export var on_start_effects: Array[EffectData] = []
## Player options and their outcomes.
@export var choices: Array[ChoiceData] = []
## la-balsa-en-la-sala: the living players within this many tiles of the one choosing are the party
## its choices' `needs` read (a Mecánico among them, two of them).
@export var party_radius_tiles: float = 5.0
## la-cola: while the piece is open nobody drinks at the drinking spots within this many tiles of its
## site (the well the queue is for); 0 closes none.
@export var holds_water_tiles: float = 0.0


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"chain_ids": &"chains",
		&"required_poi_ids": &"pois",
		&"stands_at_poi_id": &"pois",
	}
