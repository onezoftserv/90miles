class_name CreatureData
extends ContentData
## A threat from BESTIARY.md (sea, land, human, bodied boss or boss proxy), one file per id in
## game/resources/creatures/. Read by the generic creature scene and game/scripts/ai/. Its spawn
## rules are the only source of where it appears; its counters hold every player counter.
## Sources: BESTIARY, creatures-ai spec, guardacostas-stealth spec, CONTENT_MANIFEST creatures.

## Codex section. Enum values are saved as ints: append only.
enum Category {
	SEA,
	LAND,
	HUMAN,
	ENVIRONMENT,
}

## Where a creature can move: picks the land or water AStarGrid2D; AIR ignores terrain.
enum Domain {
	LAND,
	SHALLOW,
	DEEP,
	AIR,
	VESSEL,
}

## Primary reusable state machine, game/scripts/ai/<snake_case>.gd.
enum Behavior {
	NONE,
	PATROL_CIRCLE_STRIKE,
	HIDDEN_AMBUSH,
	PACK_SWARM,
	DRIFT_TRAP,
	NIGHT_THIEF,
	SWOOP_STEAL,
	GAS_CLOUD,
	STATIC_HAZARD,
	PASSIVE_FLEE,
	PATROL_ROUTE,
	SEARCH_CAPTURE,
	AMBIENT,
	TRADE_OR_ROB,
	PERCH_RIDE,
	NIGHT_RAID,
	NEST,
	## perro-flaco: a stray that follows whoever feeds it (game/scripts/ai/stray_follow.gd).
	STRAY_FOLLOW,
	## el-tigre: the reef chain's boss, a shark that is driven off by a hit in its tell and rams a
	## launching raft (game/scripts/ai/tiger_hunt.gd).
	TIGER_HUNT,
	## el-viejo: the mangrove chain's boss, an old crocodile that guards its nest on the skiff, hunts
	## at dusk, is driven off by six hits and sleeps a night on five cooked crabs
	## (game/scripts/ai/nest_guard.gd).
	NEST_GUARD,
	## la-jauria: the resort's feral dogs, a pack that guards its den by day, hunts by night and darts
	## in one dog at a time (game/scripts/ai/pack_hunt.gd).
	PACK_HUNT,
	## ladrones-de-pesca: the pelican and the frigatebird, which hover over a player waiting at a line
	## and take the fish that bites (game/scripts/ai/catch_thief.gd).
	CATCH_THIEF,
	## la-fauna-del-cruce: the remora, which clings to the vessel's side and eats a rider's fish until
	## knocked off (game/scripts/ai/cling_thief.gd).
	CLING_THIEF,
	## la-fauna-del-cruce: the jellyfish bloom, a field that drifts down a lane of the crossing and
	## stings whoever it covers (game/scripts/ai/drift_field.gd).
	DRIFT_FIELD,
	## la-fauna-del-cruce: the needlefish, which leaps at the raft's lit fire at night
	## (game/scripts/ai/light_leap.gd).
	LIGHT_LEAP,
	## la-fauna-del-cruce: the hammerhead, which escorts the vessel and strikes only a rider in the
	## water (game/scripts/ai/escort_strike.gd).
	ESCORT_STRIKE,
	## la-fauna-del-cruce: the sperm whale, which surfaces, breathes and dives, its wake rocking the
	## vessel (game/scripts/ai/surface_dive.gd).
	SURFACE_DIVE,
}

## How it treats players.
enum Disposition {
	HOSTILE,
	DEFENSIVE,
	PASSIVE,
	NEUTRAL,
}

## What starts an attack or effect.
enum AttackTrigger {
	PURSUE,
	STEP_ON,
	ADJACENT,
	CONTACT,
	INTERACT,
	AREA,
	LIGHT_SOURCE,
}

## Whether players can see it before it acts.
enum Visibility {
	VISIBLE,
	HIDDEN,
	DISGUISED,
}

## A property of a target that makes it a valid strike target.
enum TargetCondition {
	BLEEDING,
	LOW_ENERGY,
	ALONE,
	CARRYING_TAG,
	IN_WATER,
	IN_DEEP_WATER,
	PARALYZED,
	CORNERED,
	NEAR_TERRITORY,
}

## Where a thief takes items from.
enum StealSource {
	STASH_UNSEALED,
	GROUND,
	HELD,
	FISHING_CATCH,
	VESSEL_STORES,
	INVENTORY,
}

## Boss role. WEATHER and CROSSING are proxies whose mechanics live in WeatherData or ChainData.
enum BossKind {
	NONE,
	CREATURE,
	WEATHER,
	CROSSING,
}

@export_group("Codex")
## Spanish codex lore (the docs are English only, so it is translated during data entry).
@export_multiline var description_es: String = ""
## English codex lore.
@export_multiline var description_en: String = ""
## Codex counter text in Spanish (same name as WeatherData.hint_es).
@export_multiline var hint_es: String = ""
## Codex counter text in English.
@export_multiline var hint_en: String = ""
## la-gaviota-de-verdad: how to keep the next one, added to the notice of the first theft of this kind in
## a run, in Spanish; empty adds nothing.
@export_multiline var theft_tip_es: String = ""
## la-gaviota-de-verdad: the English tip.
@export_multiline var theft_tip_en: String = ""
## disco-rayao: the tip's other ways, pairs, Spanish then English, flattened (add at the end: each player's
## game remembers by their place which it has shown).
@export var theft_tip_more: PackedStringArray = []
## el-album: what a balsero says the first time they ever see one (Don't Starve Together's examine
## line), in Spanish; empty says nothing.
@export_multiline var sight_line_es: String = ""
## el-album: the English sight line.
@export_multiline var sight_line_en: String = ""
## la-lancha-con-foco: what they say instead when that first time is at night, for a kind whose rules
## change with the dark; empty says the line above at any hour.
@export_multiline var night_sight_line_es: String = ""
@export_multiline var night_sight_line_en: String = ""
## un-tiburon-y-sangrando: what they say instead when they are bleeding that first time, for a kind that
## goes for blood; it comes before the night's. Empty says the line of the hour.
@export_multiline var bleeding_sight_line_es: String = ""
@export_multiline var bleeding_sight_line_en: String = ""
## en-primera-persona: what they say instead when they are worn out that first time (`low_energy_threshold`), for a
## kind that goes for whoever is (LOW_ENERGY); after the bleeding's and before the night's.
@export_multiline var worn_sight_line_es: String = ""
@export_multiline var worn_sight_line_en: String = ""
## a-su-hora: what they say instead when it rains that first time, for a kind that a fire keeps away: no fire stands
## the rain. After the worn one's and before the night's.
@export_multiline var rain_sight_line_es: String = ""
@export_multiline var rain_sight_line_en: String = ""
## la-lancha-con-foco: a big kind that keeps its distance is seen as soon as it is well inside the
## view (AlbumKeeper.VIEW_TILES), not at a creature's few tiles.
@export var seen_from_afar: bool = false
## Codex section.
@export var category: Category = Category.SEA
## Codex sort order; expansion entries use the bestiary # (16-35).
@export var codex_order: int = 0
## SHARK or PATROL; read by dolphin repel, Yunior's panic, the shark unlock and patrol rules.
@export var creature_tags: Array[DataEnums.CreatureTag] = []
## Animation frames (art is a direct asset reference, not an id). Null for boss proxies.
@export var sprite_frames: SpriteFrames = null

@export_group("Combat")
## Hit points; 0 means it cannot be killed (bosses, patrols, clouds, trees), hits still fire counters.
@export var health: int = 0
## Base speed in tiles/s; 0 means stationary. The player walks 4 and swims 3.
@export var speed_tiles_s: float = 0.0
## Health removed per attack or contact. Statuses go in contact_effects.
@export var damage: float = 0.0
## Minimum seconds between attacks by one individual.
@export var attack_cooldown_s: float = 1.0
## Reach of the attack or lunge, in tiles.
@export var attack_range_tiles: float = 1.0
## Integrity removed from a raft or boat per hit or wake.
@export var vessel_damage: float = 0.0

@export_group("Behavior")
## Where it can move; VESSEL means attached to the party's vessel.
@export var domains: Array[Domain] = []
## Primary state machine. grab_drag is entered through grab, not set here.
@export var behavior: Behavior = Behavior.NONE
## HOSTILE hunts, DEFENSIVE attacks only when provoked, PASSIVE never attacks, NEUTRAL is an encounter.
@export var disposition: Disposition = Disposition.HOSTILE
## Water cells closer than this many tiles to land are out of reach (the reef shark: 2).
@export var keep_off_shore_tiles: int = 0
## What starts an attack or effect; more than one is allowed.
@export var triggers: Array[AttackTrigger] = []
## HIDDEN until triggered or revealed; DISGUISED looks harmless until a REVEAL counter fires.
@export var visibility: Visibility = Visibility.VISIBLE

@export_group("Activity")
## Aggressive during these phases (OR with active_weather_ids); both empty means always active.
@export var active_phases: Array[DataEnums.DayPhase] = []
## WeatherData ids that make it active (OR with active_phases).
@export var active_weather_ids: Array[StringName] = []
## Live instances leave when one of these phases starts.
@export var despawn_phases: Array[DataEnums.DayPhase] = []
## Moves with WeatherManager wind instead of pathing.
@export var drifts_with_wind: bool = false
## Escorts or attaches to the vessel for the whole crossing.
@export var follows_vessel: bool = false
## lo-que-quedaba: how far off the deck's side a water creature keeps its station on a crossing, in tiles.
@export var station_off_tiles: float = 2.0
## Radius in tiles of an AREA trigger or aura (cloud, canopy). TBD: the docs give no sizes.
@export var area_radius_tiles: float = 0.0
## Min (x) and max (y) circling time in seconds before it strikes or leaves.
@export var circle_time_s: Vector2 = Vector2.ZERO
## Seconds it disengages or hides after a hit.
@export var retreat_time_s: float = 0.0
## The group flees once this many members have died; 0 means never.
@export var flee_after_group_deaths: int = 0

@export_group("Territory")
## PoiData id it lives at or guards; empty means the POI it spawned at.
@export var territory_poi_id: StringName = &""
## Phases when it leaves territory_poi_id to hunt.
@export var lair_leave_phases: Array[DataEnums.DayPhase] = []
## Seconds it stays away from the lair.
@export var lair_absence_s: float = 0.0

@export_group("Targeting")
## A target qualifies if ANY condition holds; empty means any target in reach.
@export var strike_conditions: Array[TargetCondition] = []
## LOW_ENERGY holds when the target's energy is below this.
@export var low_energy_threshold: float = 20.0
## ALONE holds when no teammate is within this radius in tiles (borrowed from the morale rule).
@export var alone_radius_tiles: float = 5.0
## Item tags that make CARRYING_TAG true (barracuda: SHINY).
@export var target_item_tags: Array[DataEnums.ItemTag] = []
## Chance per minute that an attack happens while the trigger holds; 0 means deterministic.
@export var attack_chance_per_min: float = 0.0

@export_group("Senses")
## World-bus events it reacts to; WeatherData.disabled_senses can switch some off.
@export var senses: Array[DataEnums.Sense] = []
## Range in tiles for SIGHT checks. TBD.
@export var sight_radius_tiles: float = 0.0
## Maximum distance in tiles at which noise or splashes are investigated.
@export var hearing_radius_tiles: float = 0.0
## Maximum distance in tiles at which blood(pos) events are investigated. TBD.
@export var smell_radius_tiles: float = 0.0
## Radius in tiles of the constant noise it gives off (jet ski: 20).
@export var emitted_noise_radius_tiles: float = 0.0

@export_group("Theft")
## Where it takes items from.
@export var steal_from: Array[StealSource] = []
## Item tags it takes (FOOD, MEAT).
@export var steal_item_tags: Array[DataEnums.ItemTag] = []
## Specific ItemData ids it takes (remora: fish_raw).
@export var steal_item_ids: Array[StringName] = []
## Items taken per theft; -1 means everything.
@export var steal_count: int = 1
## Seconds between thefts by one individual; 0 means once per opportunity.
@export var steal_interval_s: float = 0.0
## Chance (0..1) that a theft attempt succeeds.
@export_range(0.0, 1.0) var steal_chance: float = 1.0
## Leaves after a successful theft.
@export var flees_after_steal: bool = false
## los-ratones (NIGHT_THIEF): food it never takes, whatever its tags (the rat: the sealed tins).
@export var spared_item_ids: Array[StringName] = []

@export_group("Effects")
## Applied to the victim (target ACTOR) on a hit, touch, step or area entry.
@export var contact_effects: Array[EffectData] = []
## Applied each second inside area_radius_tiles; METER_ADD amounts are per second.
@export var aura_effects: Array[EffectData] = []
## Applied once to each player who sees it.
@export var sighting_effects: Array[EffectData] = []

@export_group("Counters and encounter")
## If set, a successful hit hands off to the grab_drag sub-machine.
@export var grab: GrabData = null
## Trigger-to-response rules: decoys, drive-offs, immunity (sandals), reveals, Rodríguez's pass.
@export var counters: Array[CreatureCounterData] = []
## Seconds the interact button is held on it (its INTERACT counter); 0 means a press (a shoo).
@export var interact_hold_s: float = 0.0
## The HUD prompt verb of its interaction (hud_text.tres prompt_verbs); empty keeps the scene's (shoo).
@export var interact_prompt_id: StringName = &""
## Guardacostas parameters. Set only on PATROL-tagged creatures.
@export var patrol: PatrolData = null
## RouteData id the encounter can start (smugglers -> smugglers_boat).
@export var offers_route_id: StringName = &""

@export_group("Spawning and loot")
## OR-list of placement rules; empty means only spawned by a set piece, a patrol squad or a chain boss.
@export var spawn_rules: Array[CreatureSpawnRuleData] = []
## Count/rate multiplier for each player beyond the first.
@export var party_rate_mult_per_extra_player: float = 1.2
## +1 instance per this many players (patrols: 2); 0 means off.
@export var party_extra_count_every_n_players: int = 0
## Run-wide encounter cap; 0 means unlimited.
@export var max_per_run: int = 0
## CreatureData ids suppressed on an island where this one spawns.
@export var replaces_creature_ids: Array[StringName] = []
## ItemData id -> count dropped when killed, trapped or caught.
@export var loot: Dictionary[StringName, int] = {}
## lo-armado-cumple: what a trap that caught it overnight holds at dawn (TrapKeeper), when that is not
## its `loot`: the raid's crab, which leaves nothing where it is beaten down. Empty: its loot.
@export var trap_loot: Dictionary[StringName, int] = {}

@export_group("Tells")
## creature-tells: a chase ends once the creature is this many tiles from where the chase began; 0 means no leash.
@export var leash_tiles: float = 0.0
## Seconds it stands still showing that it gives up (the drawn tell) before it walks home; 0 means it turns home at once.
@export var give_up_s: float = 0.0
## Seconds it rests at home after giving up before it may chase again.
@export var give_up_rest_s: float = 0.0
## SoundBank id every peer plays as it gives up; empty plays nothing.
@export var give_up_sound_id: StringName = &""
## Level offset in dB of the give-up sound.
@export var give_up_sound_db: float = 0.0
## Same-kind creatures within this many tiles join a chase when this one is provoked; 0 means it calls nobody.
@export var pack_call_tiles: float = 0.0
## The most creatures one call brings.
@export var pack_call_max: int = 0
## Seconds of drawn tell before a hit lands; 0 means the whole attack cooldown is the windup.
@export var windup_s: float = 0.0
## Ambient wildlife within this many tiles scatters away from it (drawing only); 0 means it scares nothing.
@export var scare_radius_tiles: float = 0.0

@export_group("Stir, sleep and shape")
## noisy-nests: how noise and running near it stir it, in steps, until it swarms; null means nothing stirs it.
@export var stir: StirData = null
## sueno-acumulado: each sleep of one creature (its ITEM_FED -> SLEEP counter's `duration_s`) lasts this
## share of the one before; 1 means every sleep is as long as the first.
@export_range(0.0, 1.0) var sleep_repeat_factor: float = 1.0
## The shortest a repeated sleep gets, in seconds.
@export var sleep_min_s: float = 0.0
## A creature with no sprite frames is drawn from simple shapes of this name on every peer
## (CreatureMood: &"dog", &"tied_dog", &"hutia", &"gull_colony"); empty draws none.
@export var drawn_shape: StringName = &""
## tool-verbs: the kind of target its interaction is for the tool verb table (the hutía: &"catch"); empty takes no tool.
@export var interact_tool_kind: StringName = &""
## animo-auras: the Ánimo aura it carries (a row of res://resources/animo_auras.tres), which lifts
## or sinks the morale of players near it; empty carries none.
@export var animo_aura_id: StringName = &""

@export_group("Shy prey")
## la-iguana (PASSIVE_FLEE): while it rests it faces left or right and turns to the other side after
## a time drawn between x and y seconds; zero never turns (the hutía).
@export var look_round_s: Vector2 = Vector2.ZERO
## la-iguana (PASSIVE_FLEE): while it rests, a player behind it (on the far side of the way it
## faces) is noticed only within this share of its sight radius; 1 sees all round (the hutía).
@export_range(0.0, 1.0) var rear_sight_factor: float = 1.0
## la-iguana (PASSIVE_FLEE): from 10:00 to 16:00 its sight, its speed and how often it looks round
## are this share of the rest of the day's, and it rests basking; 1 means noon changes nothing.
@export_range(0.05, 1.0) var midday_factor: float = 1.0
## la-iguana (PASSIVE_FLEE): it notices a crouching, crawling or diving player as it does a walker;
## false never notices one (the hutía).
@export var notices_crouching: bool = false

@export_group("Pack hunt")
## la-jauria (PACK_HUNT): by day a player within this many tiles of its den (the cell it was posted
## on) is growled at; 0 means it never growls.
@export var den_warn_tiles: float = 0.0
## la-jauria (PACK_HUNT): a player within this many tiles of its den presses it: it and the pack it
## calls drive them off, until they are past `den_warn_tiles`; 0 means it never guards its den.
@export var den_guard_tiles: float = 0.0
## la-jauria (PACK_HUNT): while it hunts (its `lair_leave_phases`), it roams within this many tiles
## of its den. los-ratones (NIGHT_THIEF): it wanders and seeks food only within this many tiles of
## its nest (the cell it was posted on); 0 means anywhere (the land crab).
@export var prowl_tiles: float = 0.0
## cada-cual-en-su-cubierta (NIGHT_THIEF): with nothing next to it, it keeps this many tiles off every
## player while there is somewhere to go, food or no food; 0 means it minds nobody (the land crab).
@export var wary_tiles: float = 0.0
## cada-cual-en-su-cubierta (NIGHT_THIEF): ground it never steps on, whatever lies there (the land crab
## and a ship's plates): it goes for no food on it and gives up whoever stands on it.
@export var shunned_terrain: Array[DataEnums.Terrain] = []
## lo-armado-cumple (NIGHT_THIEF): a lit lamp, torch or flare holds it out of its own crab
## radius (LightKind), as a lit fire holds it out of its light. false: it minds only a fire (the ship's rat).
@export var fears_lamps: bool = false
## la-balsa-es-refugio (NIGHT_THIEF): it never climbs a beached raft (CreatureWorld.on_raft): no food on her is
## for it, and nobody aboard is pinched. false: it walks over her (the ship's rat). Raiders and dogs never do.
@export var keeps_off_rafts: bool = false
## cada-cual-en-su-cubierta (PATROL_CIRCLE_STRIKE): how many times faster than `speed_tiles_s` it swims
## to where it was called (`PatrolCircleStrike.call_to`), until it is there or has somebody to circle.
@export var called_speed_mult: float = 1.0
## la-jauria (PACK_HUNT): it circles the player it hunts this many tiles out between darts.
@export var circle_tiles: float = 0.0
## la-jauria (PACK_HUNT): bites one creature lands between one dawn and the next; after the last it
## keeps to its den until dawn. 0 means no cap.
@export var bite_cap: int = 0
## la-jauria (PACK_HUNT): WeatherData ids it waits out at its den, at any hour (the hurricane).
@export var den_weather_ids: Array[StringName] = []

@export_group("Perch ride")
## el-galleguito (PERCH_RIDE): what the player it lands on says, the first time in a crossing it lands
## on them (PerchWatch, each peer for its own player). Null says nothing.
@export var perch_rider_line: DialogueLineData = null
## el-galleguito: what each other rider who sees it land on someone else says, once a crossing.
@export var perch_seen_line: DialogueLineData = null
## el-galleguito: what the player it robbed says, at each theft.
@export var perch_theft_line: DialogueLineData = null
## el-galleguito: what its rider says once it has sat on their head `perch_dropping_after_s` seconds
## in all over the crossing, once (its clean variant with clean speech on).
@export var perch_dropping_line: DialogueLineData = null
@export var perch_dropping_after_s: float = 0.0

@export_group("Boss")
## CREATURE is a bodied boss; WEATHER and CROSSING are proxies. The chain's boss is ChainData.boss_id.
@export var boss_kind: BossKind = BossKind.NONE
## lo-que-hace-el-jefe: what its bar says it is doing (Spanish, English), by its brain's state in lower
## case, then &"asleep", &"windup" (about to hit), &"enraged" (under half its health) and &"default" for any other moment.
@export var bar_lines: Dictionary[StringName, PackedStringArray] = {}
## la-cara-del-jefe: its face in the bar's window, three cells in a row (BossPlate.CELL, tools/art/bosses.py):
## most of the time, about to hurt, out of the fight.
@export var bar_face: Texture2D = null
## WEATHER proxies only: the WeatherData id that runs the fight (hurricane).
@export var boss_weather_id: StringName = &""
## DialogueData id played at the encounter (beat_boss_<id>).
@export var story_beat_id: StringName = &""

@export_group("Sounds")
## la-bulla: SoundBank ids every peer plays, placed, from this creature's synced state (CreatureSounds).
## Empty plays nothing, except a hit, which falls back to CreatureSoundTuning.default_hurt_id.
## As its `hit_serial` grows (it was struck).
@export var hurt_sound_id: StringName = &""
## As its `windup` starts (the drawn tell before a hit).
@export var windup_sound_id: StringName = &""
## a-su-tiempo: as its jaws, claws or teeth are seen to shut (CreatureLook.snapped), on somebody or on the air. Empty
## for one whose state says it already (the crocodile, the moray).
@export var bite_sound_id: StringName = &""
## a-su-tiempo: as a run of its is seen to end in a skid. Only for what is big enough to be heard braking: a crab stops
## at every other step.
@export var skid_sound_id: StringName = &""
## Where it died (beside the death puff, which has a sound of its own).
@export var death_sound_id: StringName = &""
## Its brain's state name (CreatureBrain.names()) -> the sound played as it turns to that state. la-guardia-y-los-bichos:
## "FROM>TO" is heard only as it turns from the one to the other, and before a plain "TO" (the stray that takes to
## somebody, and not each time it stops barking).
@export var state_sound_ids: Dictionary[StringName, StringName] = {}
## la-guardia-y-los-bichos: its brain's state name -> the loop heard from it while it is in that state (the raid
## crabs marching, the jaws that hold). Of several creatures with one loop, the nearest is heard.
@export var state_loop_ids: Dictionary[StringName, StringName] = {}
## el-griterio: as its synced `voice_serial` grows (a bark, perro-flaco).
@export var voice_sound_id: StringName = &""
## con-el-oido-puesto: as it takes what this peer's player hands it (HandSounds), and how high. Empty for one whose
## state answers already (the stray dog).
@export var fed_sound_id: StringName = &""
@export_range(0.25, 2.0, 0.01) var fed_pitch: float = 1.0
## con-el-oido-puesto: every so often while it sleeps (Creature.asleep), and how high. Empty for a fish and for a nest.
@export var asleep_sound_id: StringName = &""
@export_range(0.25, 2.0, 0.01) var asleep_pitch: float = 1.0
## la-habladera: the instrument a creature that calls out in words talks with (a soldier, a patrol boat), and how
## high it plays it, as NpcData's.
@export var talk_sound_id: StringName = &""
@export_range(0.5, 2.0, 0.01) var talk_pitch: float = 1.0


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"active_weather_ids": &"weather",
		&"den_weather_ids": &"weather",
		&"territory_poi_id": &"pois",
		&"steal_item_ids": &"items",
		&"spared_item_ids": &"items",
		&"offers_route_id": &"routes",
		&"replaces_creature_ids": &"creatures",
		&"loot": &"items",
		&"trap_loot": &"items",
		&"boss_weather_id": &"weather",
		&"story_beat_id": &"dialogue",
	}


## The tip in `locale`, in its way number `way` (0 the plain one); "" with none.
func theft_tip(locale: String, way: int = 0) -> String:
	var at: int = posmod(way, theft_tip_ways()) if theft_tip_ways() > 0 else 0
	if at == 0:
		return Habla.both(theft_tip_es, theft_tip_en, locale)
	return Habla.of_pair(theft_tip_more.slice((at - 1) * 2, at * 2), locale)


## How many ways the tip has; 0 with none.
func theft_tip_ways() -> int:
	return 0 if theft_tip_es.is_empty() else 1 + floori(theft_tip_more.size() / 2.0)
