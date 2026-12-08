class_name RaftReadout
extends RefCounted
## la-travesia, ui-shell "Raft chip": what the raft chip shows, as the peer that draws it holds it:
## the words ("Balsa 70/120"), the integrity and its maximum, and the fittings on it. A raft on the
## beach gives one (`RaftChip.of_raft`: the state the host sends every peer), and so does the vessel of the
## viewer's crossing (`of_vessel`: the integrity the crossing syncs). A raft reads cream, the warning
## orange under the crossing tuning's `launch_warn_below` (50) and the alert red under its
## `launch_refuse_below` (30), the two numbers the launch itself warns and refuses at (la-travesia
## "Las amarras"), so a retuned rule moves the chip with it; any other vessel keeps the crossing
## strip's steps, orange at half its maximum or less and red at a quarter or less. Reading only.

## Another vessel's steps, as shares of its maximum (CrossingHud's).
const WARN_SHARE: float = 0.5
const ALERT_SHARE: float = 0.25

## Raft chips join this group, so a crossing HUD can tell that one covers its vessel. Here, not on
## the chip, so the crossing's scripts never load the chip's (which name the beached Raft).
const CHIP_GROUP: StringName = &"raft_chip"

var label: String = ""
var value: float = 0.0
var maximum: float = 0.0
var fittings: Array[StringName] = []
## A raft steps at the launch rule's numbers; any other vessel at shares of its maximum.
var is_raft: bool = true


## The readout of a crossing's vessel: `words` are the strip's ("Balsa 70/120", "Tabla 30/40").
static func of_vessel(words: String, vessel_value: float, vessel_max: float, fitted: Array[StringName], raft: bool) -> RaftReadout:
	if vessel_max <= 0.0:
		return null
	var readout := RaftReadout.new()
	readout.label = words
	readout.value = vessel_value
	readout.maximum = vessel_max
	readout.fittings.assign(fitted)
	readout.is_raft = raft
	return readout


## Under this a raft's launch warns, and the chip reads orange.
static func warn_below() -> float:
	return CrossingTuning.standard().launch_warn_below


## Under this a raft's launch is refused, and the chip reads red.
static func refuse_below() -> float:
	return CrossingTuning.standard().launch_refuse_below


## How full the vessel is, 0 to 1.
func ratio() -> float:
	return clampf(value / maximum, 0.0, 1.0) if maximum > 0.0 else 0.0


func step() -> MeterBar.Step:
	if is_raft:
		if value < refuse_below():
			return MeterBar.Step.CRITICAL
		return MeterBar.Step.WARNING if value < warn_below() else MeterBar.Step.CALM
	var share: float = value / maximum if maximum > 0.0 else 0.0
	if share <= ALERT_SHARE:
		return MeterBar.Step.CRITICAL
	return MeterBar.Step.WARNING if share <= WARN_SHARE else MeterBar.Step.CALM


## Cream, the warning orange or the alert red.
func color() -> Color:
	return MeterBar.step_color(step())


## Every fitting a raft can take, in the catalog's order (by id), so a new fitting's data file adds
## its pip to the chip with no script change.
static func known_fittings() -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if recipe != null and recipe.output_kind == RecipeData.OutputKind.VESSEL_UPGRADE:
			found.append(id)
	return found
