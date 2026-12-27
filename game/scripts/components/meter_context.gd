class_name MeterContext
extends RefCounted
## What the world says about one player for one SurvivalMeters.tick. Tests set it directly;
## PlayerBody builds it each physics frame from the terrain, the movement state, nearby
## teammates and the ClimateState. The defaults describe a player at rest out of the sun.

## Day phase from the clock (weather-daynight).
var phase: DataEnums.DayPhase = DataEnums.DayPhase.DAWN
## In-game 10:00-16:00, the only time direct sun raises heat.
var midday: bool = false
## bajo-el-agua-no-hay-sol: the sun gets through the weather (ClimateState.direct_sun): not in a squall,
## the fog or the hurricane.
var sun_out: bool = true
## Under a roof, a tarp or a palm canopy, or down in a dug pit.
var shaded: bool = false
## la-pala: the shade here keeps no rain off (a pit, open to the sky).
var open_to_rain: bool = false
var in_water: bool = false
## Moving through water under the player's own power (not floating).
var swimming: bool = false
## Crafting or building (crafting-inventory sets it).
var crafting: bool = false
## A living teammate within company_radius_tiles.
var teammate_nearby: bool = false
## a-solas: nobody else is in this run, alive or dead, nor was: the last one left of a party is not `lone`.
var lone: bool = false
## A lit fire within company_radius_tiles: keeps a lone player company at night.
var near_fire: bool = false
## Weather multiplier on heat gain: 2 in scorching calm. equipment: times what the player wears
## (the yarey hat's 0.7).
var heat_factor: float = 1.0
## el-caloron: the weather's thirst factor out of the water by day (1 in most weathers).
var thirst_factor: float = 1.0
## equipment: what swimming multiplies thirst by when something worn sets it (the wetsuit's 2), or
## below 0 for the tuning's `thirst_swim_factor`.
var swim_thirst_factor: float = -1.0
## A rider of a crossing (left the island by a route, the rule that also refuses item use at sea):
## a last stand has no base (island-pressure D7), and heat stops at the sea cap when its switch is on
## (D6; off in the shipped tuning since the island-stop toldo replaced it).
var at_sea: bool = false

## coop-hands "The downed cost": morale lost per second because teammates lie downed (their count
## times the party tuning's rate; PlayerBody works it out). 0 solo, and for a player who is down.
var downed_morale_drain_per_s: float = 0.0

## animo-auras: Ánimo per second from everything in range that carries an aura (a teammate, a set
## piece, a cross, a creature), and whether one of them keeps the player company at night (a
## teammate, a lit fire). PlayerBody fills both from AnimoAuras; `teammate_nearby` and `near_fire`
## above still say the same two things for a context built by hand.
var aura_morale_per_s: float = 0.0
var aura_keeps_company: bool = false

## empapao: rain is falling (the weather's `rain`; a roof, tarp or canopy over the player is
## `shaded` and not `open_to_rain`), and a lit fire is near enough to dry by
## (SoakTuning.fire_dry_tiles).
var raining: bool = false
var drying_fire: bool = false

## el-respiro: hands off the controls: no move direction, no interact held, not down, not captive.
var still: bool = false
## la-orilla: the body ran out of energy in the water and floats until it has its breath back.
var winded: bool = false
## el-ciclon D7: health a second the weather takes from this body out in it (the hurricane's 0.5);
## 0 under a roof, in a dry pit, down, a captive, at sea, and in every other weather.
var storm_harm_per_s: float = 0.0
## la-cama D3: asleep in a bed: the house looks after them, so thirst and hunger do not fall and an
## empty one does no harm.
var cared_for: bool = false


## Day phase, on land, not in shade, under a sky that lets the sun through.
func in_direct_sun() -> bool:
	return phase == DataEnums.DayPhase.DAY and sun_out and not shaded and not in_water


## Night, and nothing here keeps the player company: the hours that take Ánimo by themselves.
func alone_in_the_dark() -> bool:
	return phase == DataEnums.DayPhase.NIGHT and not teammate_nearby and not near_fire and not aura_keeps_company
