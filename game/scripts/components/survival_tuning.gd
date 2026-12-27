class_name SurvivalTuning
extends Resource
## Every survival-meters rate and threshold, in real seconds (one in-game hour is 30 s). The
## numbers live only in res://resources/survival_tuning.tres; the script has no defaults so a
## value can never come from two places. All are provisional until the Milestone A playtest
## (openspec change survival-meters, proposal.md).

@export_group("Thirst")
## Drain at rest, per real second.
@export var thirst_per_s: float
## In direct sun: the day phase, on land, not in shade.
@export var thirst_sun_factor: float
## While swimming; replaces the sun factor.
@export var thirst_swim_factor: float
## At night; multiplies whatever else applies.
@export var thirst_night_factor: float
## a-solas: with nobody else in the run, at any hour (MeterContext.lone).
@export var thirst_lone_factor: float
## a-solas: what the night multiplies by for that player, in place of `thirst_night_factor`.
@export var thirst_lone_night_factor: float
## Health lost per second while thirst is empty.
@export var dry_health_per_s: float

@export_group("Hunger")
@export var hunger_per_s: float
## While crafting or swimming.
@export var hunger_work_factor: float
## Highest energy while hunger is empty.
@export var starving_energy_cap: float
## Health lost per second while hunger is empty (la-travesia "Hunger costs").
@export var starving_health_per_s: float

@export_group("Heat")
## Rise per second in direct sun between 10:00 and 16:00, before the weather's heat factor.
@export var heat_rise_per_s: float
## Fall per second anywhere else; heat is 0 at night.
@export var heat_fall_per_s: float
@export var sunstroke_at: float
## Sunstroke lasts until heat drops below this.
@export var sunstroke_ends_below: float
## Speed multiplier during sunstroke.
@export var sunstroke_speed_factor: float
## With the cap on, a rider at sea never gains heat past this, and above it falls at the shade rate
## down to it (island-pressure D6: 59, below sunstroke_ends_below). Negative turns the cap off, and it
## is off in the shipped tuning: the owner chose the cap "until the toldo ships", and the island-stop
## toldo, which makes a raft's deck shade, replaced it everywhere at sea (island-stop design.md D7).
## SurvivalRules.sea_heat_capped is its one switch.
@export var sea_heat_cap: float

@export_group("Energy")
## Energy from a meal: anything that restores hunger.
@export var meal_energy: float
## el-respiro: standing still on dry land this long starts a breather (0 or less: there is none).
@export var breather_delay_s: float = 0.0
## Energy per second a breather gives back.
@export var breather_energy_per_s: float = 0.0
## A breather never lifts energy past this (and never past the starving cap).
@export var breather_energy_cap: float = 0.0
## la-orilla: energy per second a winded body floating in the water gets back (0: the breather's
## rate). It floats, its strokes ignored, until it is back at the breather's cap.
@export var winded_energy_per_s: float = 0.0

@export_group("Morale")
@export var morale_alone_night_per_s: float
@export var morale_company_per_s: float
## A teammate this close (tiles) counts as company.
@export var company_radius_tiles: float
@export var morale_ally_died: float
@export var morale_squall: float
@export var morale_fire_lit: float
@export var morale_song: float
@export var morale_text_read: float
## Hallucinating while morale is below this.
@export var hallucinate_below: float

@export_group("Health")
## Seconds a downed co-op player waits for a revive before dying, before downed-timer bonuses.
@export var downed_s: float
@export var revive_health: float
## la-promesa (survival-meters "Maximum Salud"): the most Salud a player starts the run with. 0 in a
## tuning built by hand means the full bar.
@export var max_health: float
## bien-comio-y-dormio "Well fed, a body mends": ashore and out of the water, with hunger and thirst at
## or above these marks and nothing on the body still taking health, this much health comes back a second.
@export var mend_health_per_s: float = 0.0
@export var mend_hunger_at: float = 0.0
@export var mend_thirst_at: float = 0.0
## Hunger each point of health costs that a body mends by itself, on its feet or resting.
@export var heal_hunger_per_point: float = 0.0
## Seconds a solo player's last stand lasts on land before downed-timer bonuses (0: death at once).
## At sea there is no base: a rider gets the bonuses alone (island-pressure D7).
@export var solo_last_stand_s: float

@export_group("Statuses")
## Health lost per second while bleeding (bleeding-and-sabila).
@export var bleeding_health_per_s: float
## Seconds bleeding lasts after the latest wound; a new wound starts the count again.
@export var bleeding_s: float
## Bleeding never takes health below this, so it never downs or kills by itself.
@export var bleeding_floor: float
## la-aguaviva: seconds the STUNG status lasts after the latest sting.
@export var stung_s: float = 30.0
## la-aguaviva: thirst drains this many times as fast while stung.
@export var stung_thirst_factor: float = 1.5
## quemao: seconds the sun's burn (SUNBURN) lasts once Calor reaches the sunstroke mark in direct
## sun; held at full while the player stays there. One day of the clock.
@export var sunburn_s: float = 720.0
## quemao: while burnt, a rise in Calor is this many times what it would have been; a fall is
## unchanged (heat never costs health).
@export var sunburn_heat_rise_factor: float = 1.5
## la-piedra (player-movement "Falling off a cliff"): health a step off a cliff into the sea takes,
## once a fall (the rocks under the surface).
@export var cliff_fall_health: float = 10.0
