class_name RadioData
extends DataPart
## la-onda-corta (island-generation "El Loco's radio", "The radio cave's battery"; content-data "Radio
## data"): a radio a POI names (PoiData.radio): a fitting that catches broadcasts while a battery lies
## near it, and that a player tunes with a hold. The island lays its battery as a heavy find
## (HeavyLoads.poi_finds) on every peer. Every number, word and broadcast of it is here; the RadioSet
## fitting reads it. Its HUD words are text keys (`tune_radio`, `onda_corta_muerto`, `onda_corta_ruido`,
## `onda_corta_nada`, `onda_corta_viva`).

## The heavy find that powers it (a row of heavy_loads.tres: the truck battery).
@export var battery_id: StringName = &"wreck_battery"
## How far from the radio's cell the island lays one battery, in tiles (the larger of the two axes);
## 0 lays none.
@export var battery_tiles: int = 2
## A battery this near the radio's point, in tiles, powers it, carried there or set down.
@export var power_tiles: float = 1.5
## Seconds of holding interact to tune it.
@export var hold_s: float = 3.0
## Seconds it only hisses after a broadcast (30: an hour of clock).
@export var between_s: float = 30.0
## Players this near the radio, in tiles, on the island, hear a broadcast.
@export var hear_tiles: float = 8.0
## Ánimo a player gains the first time they hear it in a stay, as a found text's first reading gives.
@export var morale_first_hear: int = 10
## The one-shot every listener hears as a broadcast plays (a sound bank id).
@export var sound_id: StringName = &"radio_sintonia"
## What it catches, in order: each a found text's entry (its station in the headings, its words in the
## bodies, a soft version where they swear). The run seed picks where the order starts.
@export var broadcasts: Array[TextEntryData] = []


## The broadcast `id`, or null.
func broadcast(id: StringName) -> TextEntryData:
	for entry: TextEntryData in broadcasts:
		if entry != null and entry.id == id:
			return entry
	return null


## Where the order starts for the run `run_seed` (seed 0, and any seed with no broadcasts: 0).
func start_index(run_seed: int) -> int:
	return posmod(run_seed, broadcasts.size()) if not broadcasts.is_empty() else 0


## The ids it holds (a part inside a POI file, so ContentValidator checks them where it walks parts).
func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"battery_id": &"items"}
