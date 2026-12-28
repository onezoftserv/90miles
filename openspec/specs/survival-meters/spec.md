# survival-meters

## Purpose
The six meters that drive the survival loop: thirst, hunger, heat, energy, morale, health.

## Requirements

### Requirement: Meter component
Each player SHALL have a `SurvivalMeters` node holding six floats (0–100): thirst, hunger, energy, morale and health start full and drain; heat starts at 0 and rises toward sunstroke at 100. Values are host-authoritative and synced: only the host advances them and clients show what the host sent; offline solo play is its own host. Every rate and threshold lives in one tuning resource in real seconds; one in-game hour is 30 real seconds (`docs/GAME_DESIGN.md` §4, §5).

#### Scenario: Client shows host values
- GIVEN a client's player whose thirst is 40 on the host
- WHEN the client draws its meters
- THEN it shows thirst 40, the host's value

#### Scenario: Fresh player
- **WHEN** a player spawns
- **THEN** thirst, hunger, energy, morale and health are 100 and heat is 0

### Requirement: Thirst
Thirst SHALL drain 0.1/s (6/min) at rest, ×2 in direct sun (day phase, on land, not in shade), ×3 while swimming instead of the sun factor, ×0.9 at night (a-solas; it was ×0.5). A player with nobody else in the run, alive or dead, and who has had nobody in it, SHALL drain ×1.2 (`thirst_lone_factor`) at every hour, and the night SHALL take nothing off it (×1, `thirst_lone_night_factor`, in place of ×0.9); the last one left of a party drains as the party did, also once the others have left the game, and in a run kept for another day while the others are not back in it. Work on a build that names a thirst cost adds that cost on top (a raft stage: +0.25/s, crafting-inventory "Work costs"). At 0, health drains 2/s. Coconut +15, rain cup +25, still cup +40, well cup +30. Seawater +10 then −30 over 120 s. (Base rate changed from 1/min in `docs/GAME_DESIGN.md` §4; the work cost adds to §4.)

#### Scenario: Seawater
- GIVEN a player of a party of two resting in shade at night with thirst 50
- WHEN the player drinks seawater
- THEN thirst reads 60 immediately and 19.2 after 120 s with no other input

#### Scenario: Working in the sun
- **GIVEN** a player of a party of two on land in direct sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 68

#### Scenario: Swimming does not add the sun
- **GIVEN** a player of a party of two swimming in the midday sun with thirst 80
- **WHEN** 60 s pass
- **THEN** thirst is 62

#### Scenario: A day in the shade
- **GIVEN** a player of a party of two with full thirst resting in shade at dawn
- **WHEN** one full day passes (12 real minutes)
- **THEN** thirst is 31

#### Scenario: Dry
- **GIVEN** a player with thirst 0 and health 100
- **WHEN** 10 s pass
- **THEN** health is 80

#### Scenario: Building the raft in the sun
- **GIVEN** a solo player in direct sun with thirst 80 holding interact on a raft site whose stage inputs are in
- **WHEN** 20 s pass
- **THEN** thirst is 70.2

#### Scenario: Solo, the only one in the run
- **GIVEN** exactly one player, offline, with thirst 80
- **WHEN** 60 s pass in direct sun, or 60 s of night on land
- **THEN** thirst is 65.6 after the sun and 72.8 after the night

#### Scenario: The last one left of a party
- **GIVEN** two players, one of them dead, and a night on land
- **WHEN** 60 s pass for the living one with thirst 80
- **THEN** thirst is 74.6

#### Scenario: Two friends, and one dies and leaves the game
- **GIVEN** a host whose only friend died, closed the game and was taken out of the run
- **WHEN** 60 s of night on land pass with thirst 80
- **THEN** thirst is 74.6, as with the friend there

#### Scenario: A kept run, and nobody else is back yet
- **GIVEN** a run of two kept for another day, and the host who goes on with it alone
- **WHEN** they land
- **THEN** they drain as a party does, and the host of a kept run that never had anybody else drains as whoever plays alone

### Requirement: Hunger
Hunger SHALL drain 0.05/s (3/min), ×2 while crafting or swimming. At 0, the energy cap is 50: energy above 50 drops to 50 and cannot rise past it until hunger is above 0; and health drains 0.2/s (`starving_health_per_s` in `survival_tuning.tres`) until hunger is above 0, so a full-health player lasts 500 s on an empty stomach. Hunger empties from full in about 33 minutes at rest, so the drain is a late-run cost, never a timer on the first islands. Foods restore per `docs/GAME_DESIGN.md`. Raw crab and raw fish have a 30% poison chance (−20 health over 30 s) unless the eater is a Pescador. (Rate changed from 0.5/min in `docs/GAME_DESIGN.md` §4.) The same holds with exactly 1 player, whose health reaching 0 is a last stand as from any other cause.

#### Scenario: Pescador eats raw fish
- GIVEN a Pescador
- WHEN they eat raw fish
- THEN there is no poison chance

#### Scenario: Crafting doubles hunger
- **GIVEN** a player with hunger 50
- **WHEN** they craft for 60 s
- **THEN** hunger is 44

#### Scenario: Starving caps energy
- **GIVEN** a player at rest with energy 80 and hunger 0.5
- **WHEN** 10 s pass and then they gain 20 energy
- **THEN** hunger is 0 and energy is 50

#### Scenario: Solo starves slowly
- **GIVEN** a solo player with hunger 0, thirst kept full and health 100
- **WHEN** 300 s pass
- **THEN** health is 40, and after 500 s they are in a last stand

#### Scenario: Eating stops the drain
- **GIVEN** a solo player with hunger 0 and health 98
- **WHEN** they eat and 10 s pass
- **THEN** health is still 98

### Requirement: Heat
Heat SHALL rise 0.75/s (45/min) in direct sun between in-game 10:00 and 16:00, ×2 in scorching calm; fall 0.75/s in shade, in water or outside that window; and reset to 0 at night. At 100, sunstroke: screen blur and speed −40% until heat < 60. At sea the same rules hold: a raft's toldo makes its deck shade (crossing "Toldo at sea"), and island-pressure's sea cap is off everywhere at sea, because the owner chose it "until the toldo ships" (its one switch, a negative `sea_heat_cap`). (Rates changed from +2/min and −4/min in `docs/GAME_DESIGN.md` §4; the sea cap in §4 is now off.)

#### Scenario: Sunstroke lingers
- GIVEN a player whose heat reached 100
- WHEN they move into shade and heat falls to 70
- THEN the screen blur and −40% speed still apply, and both end once heat drops below 60

#### Scenario: Midday sun
- **GIVEN** a player with heat 0 in direct sun at 10:00
- **WHEN** 120 s pass
- **THEN** heat is 90 and there is no sunstroke

#### Scenario: Scorching calm
- **GIVEN** a player with heat 0 in direct sun at 10:00 in scorching calm
- **WHEN** 70 s pass
- **THEN** heat is 100 and sunstroke has started

#### Scenario: Night resets heat
- **GIVEN** a player with heat 50
- **WHEN** night falls
- **THEN** heat is 0

#### Scenario: Solo midday at sea
- **GIVEN** a 1-player crossing launched at 11:00 in calm weather, the rider aboard a raft with no toldo with heat 40
- **WHEN** 45 s pass aboard
- **THEN** their heat reached 100 after 40 s and sunstroke has started

#### Scenario: Solo midday at sea under a toldo
- **GIVEN** the same crossing on a raft with a toldo, the rider aboard with heat 40
- **WHEN** 60 s pass aboard
- **THEN** their heat never rose, it is 0, and they have no sunstroke

#### Scenario: Boarding sunstruck
- **GIVEN** a 1-player run whose player has heat 100 and sunstroke when their raft crossing starts at 12:00, the raft with a toldo
- **WHEN** 55 s pass aboard
- **THEN** their heat is 58.75 and the sunstroke is over

#### Scenario: Back on land
- **GIVEN** a solo rider who arrived on the coast cay at 12:00 with heat 59
- **WHEN** they stand 60 s in direct sun on the beach
- **THEN** their heat is 100 and sunstroke has started

### Requirement: Energy
Energy SHALL drain per activity (swim 3/s, run 0.5/s, and work on a build at its work cost: 1/s on a raft stage, crafting-inventory "Work costs") and SHALL come back second by second while the player lies down (0.7/s asleep at night or in a bed, 0.4/s in a siesta or waiting: "Sleeping the night", "A day in the family's bed", "La siesta", "Waiting for the dark"), +10 per meal (anything that restores hunger) and by a breather ("Catching your breath"). It does not regenerate otherwise, but for the bolero ("The Músico's songs") and the sip of coffee that Tito trades (30 at once). What a rest gave stays, however short it was and whatever ended it, and no rest takes it past what the body can hold (100, or 50 on an empty stomach). At 0 the player can only crawl, and works a build that costs energy at its slow-work factor (raft: a quarter speed), paying only its thirst. (`docs/GAME_DESIGN.md` §4 "building 1/s" is the raft's work cost.)

#### Scenario: Running out of energy
- GIVEN a player on land with energy 5
- WHEN they run for 10 s
- THEN energy is 0 and they can only crawl

#### Scenario: A meal
- **GIVEN** a player with energy 40 and hunger 50
- **WHEN** they eat food that restores 20 hunger
- **THEN** hunger is 70 and energy is 50

#### Scenario: A night's sleep
- **GIVEN** a player with energy 20
- **WHEN** they sleep three hours of the night (90 s) in shelter
- **THEN** energy is 83

#### Scenario: A raft stage
- **GIVEN** a solo player with energy 100 at a raft site whose first stage's inputs are in
- **WHEN** they hold interact on it for its 30 s
- **THEN** energy is 70

### Requirement: Morale
Morale SHALL drain −30 on an ally's death (it hits every living player), −5/min at night with no teammate and no lit fire within 5 tiles, and restore +2/min with a teammate within 5 tiles, +4/min within 5 tiles of a lit fire, +5 per fire lit, what a song gives while it plays ("The Músico's songs"), +10 the first time in a run a player reads a found text (the old newspaper, 5). A player is hallucinating while they are in the lowest Ánimo tier (entered below 20 and left only at 25 or more; see "Ánimo tiers") or while visions are forced (see "Forced visions"). What they then see is drawn for them alone and is never a fake resource. (Threshold changed from 0 in `docs/GAME_DESIGN.md` §4; the 20 to 25 band added by `animo-tiers`.)

#### Scenario: Ally dies
- GIVEN a player with morale 45
- WHEN an ally dies
- THEN morale is 15 and the player is hallucinating

#### Scenario: Alone at night
- **GIVEN** a player with morale 50 and no teammate within 5 tiles at night
- **WHEN** 60 s pass
- **THEN** morale is 45

#### Scenario: Company
- **GIVEN** a player with morale 50 and a teammate 4 tiles away
- **WHEN** 60 s pass
- **THEN** morale is 52

#### Scenario: A fire ends the hallucinations
- **GIVEN** a hallucinating player with morale 15
- **WHEN** they light a fire, and then a second one
- **THEN** after the first morale is 20 and they are still hallucinating; after the second morale is 25 and they are not

#### Scenario: A fire keeps a lone player company
- **GIVEN** a player with morale 50, no teammate within 5 tiles and a lit fire 3 tiles away at night
- **WHEN** 60 s pass
- **THEN** morale is 54

#### Scenario: Sitting by the fire brings the color back
- **GIVEN** a lone hallucinating player with morale 15 at night
- **WHEN** they light a fire and stay within 5 tiles of it for 76 s
- **THEN** morale is over 25 and they are no longer hallucinating

### Requirement: Health and downed state
Health SHALL drop from attacks, thirst and poison, and SHALL come back with food and rest ("Food turns into health"). At 0 a player with another living player in the run is downed for 90 s plus their downed-timer bonuses: immobile, draggable, and still losing thirst and hunger. Giving water (a cup whose item revives) brings them up at 30 health. If the timer ends, the player dies (permadeath for the run). A player with no other living player (a one-player run, or the last one alive) is not downed: they get a last stand instead.

#### Scenario: Revive
- GIVEN a downed player with 40 s left
- WHEN a teammate uses a rain cup on them
- THEN the player stands with health 30 and thirst +25

#### Scenario: Nobody comes
- **GIVEN** a co-op player whose health just reached 0
- **WHEN** 90 s pass without a revive
- **THEN** the player is dead

#### Scenario: Solo
- **GIVEN** a solo player on run 1 with no downed-timer bonus, on land
- **WHEN** their health reaches 0
- **THEN** they are not downed but in a last stand, alive after 11.9 s and dead after 12 s

#### Scenario: Last one alive
- **GIVEN** a co-op player with no downed-timer bonus whose only teammate has died, on land
- **WHEN** their health reaches 0
- **THEN** they are in a 12 s last stand, without a 90 s downed timer

#### Scenario: Experiencia lengthens the downed timer
- **GIVEN** a co-op player with 10 s of downed-timer bonus
- **WHEN** their health reaches 0
- **THEN** they are downed for 100 s

#### Scenario: Poison
- **GIVEN** a player with health 100
- **WHEN** they are poisoned
- **THEN** health is 90 after 15 s and 80 after 30 s

### Requirement: Solo play
Every meter rule SHALL work for a single player: no meter needs a teammate to recover. A player with no living teammate is never downed, so being revived, fed or dragged by a teammate never applies to them. A lit fire keeps a lone player company at night. Drinking, eating, sleeping, fires, songs and found texts all work alone, and the drains leave one player able to reach the second nightfall on the sandbar on its coconuts (a-solas; a run sails on the first).

#### Scenario: A night alone by the fire
- **GIVEN** a solo player with morale 40 at dusk
- **WHEN** they light a fire and stay within 5 tiles of it through the night
- **THEN** morale is over 60 at dawn and they never hallucinate

#### Scenario: Three solo days on the sandbar
- **GIVEN** one player starting full at dawn with 16 coconuts (+15 thirst, +5 hunger each), spending half of each day phase in the sun and each night by a fire
- **WHEN** they drink a coconut whenever thirst drops below 15, for 3 in-game days
- **THEN** thirst and hunger never reach 0, at most 16 coconuts are used and morale never drops below 20

#### Scenario: Solo, to the second nightfall on the sandbar
- **GIVEN** one player starting full at dawn with the sandbar's 7 coconuts (+15 thirst, +5 hunger each), spending half of each day phase in the sun and the night by a fire
- **WHEN** they drink a coconut whenever thirst drops below 15, until the second dusk ends
- **THEN** thirst and hunger never reach 0, 6 coconuts are used and morale never drops below 20

### Requirement: Solo last stand
At 0 health a player with no other living player SHALL get a last stand of 12 s on land plus their downed-timer bonuses (Experiencia and the point boost: endings-progression); a crossing's rider gets the bonuses alone. They lie where they fell, still losing thirst and hunger, and can use a reviving cup on themselves to stand at 30 health. When it ends they die; at sea with no bonus (run 1) they die at once. (Changes the 0 s base of `docs/GAME_DESIGN.md` §4 "Last stand" and §14.)

#### Scenario: Last stand with Experiencia
- **GIVEN** a solo player on land with 15 s of downed-timer bonus (3 Experiencia levels)
- **WHEN** their health reaches 0
- **THEN** they are in a last stand, alive after 26 s and dead after 27 s

#### Scenario: Saving yourself
- **GIVEN** a solo player in a last stand with 5 s left and a rain cup
- **WHEN** they use the rain cup on themselves
- **THEN** they stand with health 30 and thirst +25

#### Scenario: Run 1 alone and dry
- **GIVEN** a 1-player run, offline, on run 1, a player on the sandbar with thirst 0, health 2, a coconut and a knife
- **WHEN** 1 s passes and then they drink the coconut
- **THEN** they were in a last stand and stand again at 30 health with thirst 15

#### Scenario: Run 1 at sea
- **GIVEN** a 1-player crossing on run 1 whose rider swims at 0 energy and 10 health
- **WHEN** 1 s passes
- **THEN** the rider is dead, with no last stand

### Requirement: Free revive
A player holding an unused free revive (the Medalla de la Caridad keepsake: one per run) SHALL, when their health reaches 0, stand at 30 health instead of going down, starting a last stand or dying, and the free revive is used up. It needs no reviver, so it works solo.

#### Scenario: The Medalla saves a solo player once
- **GIVEN** a solo player on run 1 on land holding the Medalla with its revive unused
- **WHEN** their health reaches 0, and later reaches 0 again
- **THEN** the first time they stand at 30 health and the revive is used up; the second time they are in a 12 s last stand

#### Scenario: The Medalla in co-op
- **GIVEN** a co-op player holding the Medalla with its revive unused
- **WHEN** their health reaches 0
- **THEN** they stand at 30 health instead of going down

### Requirement: HUD bars
The local player's screen SHALL show six labelled bars in the game's language (Ánimo and Calor only while they are not at rest: ui-shell "Rows that rest hide"), Salud first, then Sed, Hambre, Energía and Ánimo, and Calor last, apart from them, each with a 7×7 picture of its own before its label (a heart, a drop, a drumstick, a bolt, a face and a thermometer), the label left of its bar and the value right of it, each bar filled to its meter's value out of 100 and updated when the value changes, readable at 640×360 in the committed pixel font. Calor is a thermometer: it fills as heat rises, and its empty track is tinted by zone instead of the meters' plain empty colour (calm below the warning step at 50, warning from 50, critical from 75), with a notch standing 1 px above and below the bar at 50 and at 75. While the local player has sunstroke, their screen is blurred and an "Insolación" row says why ("Sunstroke tag on the HUD").

#### Scenario: Bars follow the meters
- **GIVEN** the HUD of a player with thirst 100
- **WHEN** thirst drops to 40
- **THEN** the Sed bar shows 40 of 100

#### Scenario: Heat fills up
- **GIVEN** the HUD of a player with heat 0
- **WHEN** heat rises to 75
- **THEN** the Calor bar is three quarters full

#### Scenario: Only the sunstruck player's screen blurs
- **GIVEN** the HUD of player A and a teammate B
- **WHEN** B gets sunstroke and A does not
- **THEN** A's screen is not blurred, and it blurs once A gets sunstroke

#### Scenario: Salud comes first, Calor last
- **GIVEN** the HUD of a solo player, offline, with exactly 1 player
- **WHEN** the meters are drawn with every row on show
- **THEN** the rows read Salud, Sed, Hambre, Energía, Ánimo and Calor from the top, each with a picture no other row has, its label left of its bar and the value right of it

#### Scenario: A cool player's thermometer is not empty
- **GIVEN** the HUD of a solo player, offline, with exactly 1 player, whose heat is 2
- **WHEN** the Calor row is drawn
- **THEN** its track shows the calm, warning and critical zones in their own tints, the notches stand at 50 and 75, and no part of the track is the meters' plain empty colour

### Requirement: Statuses are synced
A player's statuses (bleeding, and any later one) SHALL be host-authoritative and synced like the meters: only the host starts or ends one, and every peer, including one that joins later, reads the host's statuses for every player. A client never starts or ends a status. With exactly 1 player, offline, the player's own peer is the host and statuses work as before.

#### Scenario: A client knows it bleeds
- **GIVEN** a host and a client whose player is in the water during a crossing
- **WHEN** a shark bites the client's player on the host
- **THEN** the client's game has its own player bleeding, and when the host ends the bleeding, it ends on the client too

#### Scenario: A late joiner sees who bleeds
- **GIVEN** a host whose own player is bleeding
- **WHEN** a client joins
- **THEN** the client's game has the host's player bleeding

#### Scenario: Solo bleeding unchanged
- **GIVEN** a 1-player crossing, offline, whose player swims at energy 15
- **WHEN** the shark pass comes
- **THEN** the player bleeds, as before

### Requirement: Bleeding tag on the HUD
While the local player bleeds, their screen SHALL show a "Sangrando" status row in the meters window, under the meter rows: a red drop icon, the word in the alert red in the committed pixel font, and a time bar that holds the bleeding time left out of the tuning's full bleeding time and drains as it runs out, starting full again when a new wound restarts it. The row is hidden when the bleeding ends. It follows the player's synced status and synced time left ("Bleeding time on every peer"), so a client's row follows the host. The meters window with the row still fits inside (4,4) to (136,90). With exactly 1 player, offline, the row works the same.

#### Scenario: Solo player sees they bleed
- **GIVEN** the HUD of a 1-player run, offline, whose player is not bleeding
- **WHEN** a shark bite makes the player bleed, and later the bleeding ends
- **THEN** the "Sangrando" row shows with its icon and a full time bar while they bleed, and is hidden after

#### Scenario: The time bar drains
- **GIVEN** a solo player, offline, with exactly 1 player, who started bleeding 60 s ago with a 120 s bleeding time
- **WHEN** the "Sangrando" row is drawn
- **THEN** its time bar is half full

#### Scenario: A new wound fills the bar again
- **GIVEN** a solo player, offline, bleeding with 30 s of 120 s left
- **WHEN** a second bite lands
- **THEN** the time bar is full again

#### Scenario: A client's tag follows the host
- **GIVEN** a host and a client whose player is in the water during a crossing
- **WHEN** the host's shark bites the client's player, 60 s pass, and later the host ends the bleeding
- **THEN** the client's screen shows the "Sangrando" row with its time bar about half full at 60 s, then hides it

### Requirement: Cause of death
When a player dies the host SHALL record one cause id for the death: the cause of the health loss that took health to 0. A downed player, or a player in a solo last stand, keeps the cause of the loss that put them down until they die; a revive forgets it, and a free revive records nothing. Clients show the host's cause and already have it when their copy of the player dies. The rule is the same for 1 player and in co-op.

#### Scenario: A solo player dies of thirst
- **GIVEN** a solo player on run 1 on land with thirst 0 and health 2
- **WHEN** 13 s pass
- **THEN** the player is dead and the cause is `thirst`

#### Scenario: Downed by a shark, dry while down
- **GIVEN** a co-op player struck to 0 health by a reef shark
- **WHEN** their thirst empties while they are downed and the 90 s run out
- **THEN** the player is dead and the cause is `reef_shark`

#### Scenario: Revived, then dry
- **GIVEN** a co-op player on land downed by a reef shark and revived at 30 health with thirst 0, who is now the last one alive
- **WHEN** 27 s pass
- **THEN** the player is dead and the cause is `thirst`

#### Scenario: A solo last stand keeps its cause
- **GIVEN** a solo player on land with 15 s of downed-timer bonus pinched to 0 health by a land crab
- **WHEN** the 27 s run out
- **THEN** the player is dead and the cause is `land_crab`

#### Scenario: The Medalla records nothing
- **GIVEN** a solo player holding an unused free revive
- **WHEN** a reef shark strikes them to 0 health
- **THEN** they stand at 30 health and no cause is recorded

#### Scenario: A client has the cause with the death
- **GIVEN** a host and a client in a run
- **WHEN** the host's copy of the client's player dies of a reef shark strike
- **THEN** on the client, the cause reads `reef_shark` at the moment its copy of that player dies

### Requirement: Cause ids
Every loss of health SHALL name one cause id: `thirst` (health lost while thirst is empty), `hunger` (health lost while hunger is empty), `drowning` (a swimmer with no energy left in a crossing), `rock` (a swimmer cut on a rock in a crossing), `debris` (a swimmer hit by floating wood in a crossing), `rotten` (the harm of food eaten podrido), `poison` (a poison eaten or drunk, such as the manzanillo), the attacking creature's id (`reef_shark` for a strike or a crossing bite, `land_crab` for a pinch), or `other` (a loss that names nothing, and a death with no recorded cause). An effect that takes health names its cause in its data (a fixed id or a creature id), and the content check refuses one that takes health with no cause or names something that is not a cause. A loss spread over time records its cause at every step. A player whose thirst and hunger are both empty is recorded as dying of thirst. Heat, energy and morale never take health, so none of them is a cause. A creature added as data names its own cause with its id, with no script change. Each fixed id has a Spanish label: "sed", "hambre", "ahogamiento", "desconexión", "causa desconocida", "las piedras", "palos en el agua", "comida podrida" and "veneno".

#### Scenario: Drowning in a crossing
- **GIVEN** a 1-player crossing with the rider in the water at 0 energy and 100 health
- **WHEN** 10 s pass
- **THEN** the rider is dead and the cause is `drowning`, and after 9.9 s they were still alive

#### Scenario: A shark bite in a crossing
- **GIVEN** a 1-player crossing with the rider in the water at 25 health
- **WHEN** the shark pass bites them
- **THEN** the rider is dead and the cause is `reef_shark`

#### Scenario: A rock cuts a lone swimmer
- **GIVEN** a 1-player swim crossing with the swimmer at 10 health in the line of a rock
- **WHEN** the rock passes over them
- **THEN** the swimmer is dead, the cause is `rock` and its label is "las piedras"

#### Scenario: Floating wood hits a lone swimmer
- **GIVEN** a 1-player swim crossing with the swimmer at 4 health in the line of floating wood
- **WHEN** the wood passes over them
- **THEN** the swimmer is dead and the cause is `debris`

#### Scenario: Rotten food
- **GIVEN** a solo player on land with health 5 and thirst and hunger kept full
- **WHEN** they eat food podrido (12 health over 20 s) and 22 s pass
- **THEN** after 9 s they were in a last stand, and now they are dead and the cause is `rotten`

#### Scenario: The manzanillo
- **GIVEN** a solo player on land with health 10 and thirst and hunger kept full
- **WHEN** they eat a manzanillo (50 health over 60 s) and 30 s pass
- **THEN** the player is dead and the cause is `poison`

#### Scenario: Poison that names nothing
- **GIVEN** a solo player on land with health 10
- **WHEN** they are poisoned by a loss that names no cause (20 health over 30 s) and 27 s pass
- **THEN** the player is dead and the cause is `other`, and after 16 s they were in a last stand

#### Scenario: The content check asks for a cause
- **GIVEN** an effect that adds -10 to health
- **WHEN** it names no cause, or names `tiburon_volador`
- **THEN** the content check reports one problem; naming `poison` or `reef_shark` reports none

#### Scenario: Empty meters that do not kill
- **GIVEN** a solo player with energy and morale at 0, heat 100, and thirst and hunger kept full
- **WHEN** 5 minutes pass
- **THEN** the player is alive with full health and no cause

#### Scenario: Solo dies of hunger
- **GIVEN** a solo player with hunger 0 and thirst kept full
- **WHEN** their health runs out and the last stand ends
- **THEN** the player is dead and the cause is `hunger`

#### Scenario: Thirst and hunger together
- **GIVEN** a solo player with thirst 0 and hunger 0
- **WHEN** they die
- **THEN** the cause is `thirst`

### Requirement: Hits and drains are told apart
Every peer SHALL sort each body's losses of health from the health it already holds, with nothing sent for it. A loss at least the tuning's blow margin (1.5) more than the body's recent steady loss would give in the same time is a hit (a shark's 25, a crab's 5, a raid crab's 3, an ant's 2). A hit SHALL never count as part of the steady loss, so blows that come one a second are each a hit. While the body sleeps or plays, when a second of the player's holds many of the night's, the margin is the larger one the tuning names. Any other loss is a drain (thirst at 0, drowning, manzanillo). The first health a peer sees for a body, a rise and a dead body never count. Solo sorts them the same way, offline.

#### Scenario: A crab's pinch is a hit, solo
- **GIVEN** a solo run, offline, with exactly 1 player at 100 health
- **WHEN** a land crab pinches the player for 5
- **THEN** that loss counts as a hit of 5

#### Scenario: Thirst at 0 is a drain
- **GIVEN** a solo player whose thirst is 0, losing 2 health per second
- **WHEN** 3 seconds pass
- **THEN** every loss counts as a drain and none as a hit

#### Scenario: A gap in the sync is not a hit
- **GIVEN** a client whose own player is drowning in the crossing at 10 health per second
- **WHEN** half a second of the host's updates is lost and the next one shows 5 health less
- **THEN** that loss counts as a drain

#### Scenario: A hit during a drain
- **GIVEN** a player drowning at 10 health per second
- **WHEN** a shark bites them for 25
- **THEN** that loss counts as a hit of 25

#### Scenario: A late joiner sees no old hit
- **GIVEN** a co-op host at 60 health after a shark's bite
- **WHEN** a client joins and first sees the host's body
- **THEN** that client counts no hit or drain on it

#### Scenario: Healing and revives are not losses
- **GIVEN** a downed player at 0 health
- **WHEN** a teammate revives them to 30
- **THEN** nothing counts as a hit or a drain

#### Scenario: Nothing is sent for it
- **GIVEN** the player's state synchronizer
- **WHEN** this change is in
- **THEN** it lists the same property paths as before, and no message is added for hits

#### Scenario: Every bite there is, solo
- **GIVEN** a solo run, offline, with exactly 1 player whose wounds close by themselves
- **WHEN** each creature that harms at once bites them three times, a second apart
- **THEN** each of the three counts as a hit, whatever the creature

#### Scenario: A squeeze a second, seen from afar
- **GIVEN** a client that sees a teammate in a boa's coils through the host's updates
- **WHEN** the boa takes 10 health a second for four seconds
- **THEN** the client counts four hits

#### Scenario: No steady drain is a blow
- **GIVEN** a solo player who starves, thirsts, bleeds, is poisoned, burns, drowns or freezes, one at a time and all of them that go together
- **WHEN** a minute passes, awake, and a night at the speed of sleep
- **THEN** no loss counts as a hit

### Requirement: Jumps and cures are told apart
Every peer SHALL count a meter that moves at once by at least 3 more than its recent steady change as a jump, and a status that clears as a cure. A coconut's +15 thirst and +5 hunger, a revive's +30 health and sábila clearing bleeding are examples. Health losses at once are hits, not jumps. It is worked out from the state the peer already holds, with nothing sent. The first value seen, a slow regain and a dead body never count. Solo counts them the same way, offline.

#### Scenario: A coconut is two jumps, solo
- **GIVEN** a solo run, offline, with exactly 1 player at thirst 50 and hunger 50, holding a knife and a coconut
- **WHEN** they drink the coconut
- **THEN** thirst counts a jump of +15 and hunger a jump of +5

#### Scenario: A full meter jumps by what it gained
- **GIVEN** a solo player at thirst 95
- **WHEN** they drink a coconut
- **THEN** thirst counts a jump of +5

#### Scenario: Sábila is a cure
- **GIVEN** a solo player who is bleeding and holds sábila
- **WHEN** they apply it
- **THEN** bleeding counts as cured

#### Scenario: A teammate's coconut counts on every peer
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** Yuni drinks a coconut
- **THEN** Papo's peer counts the same jumps on Yuni's body

### Requirement: Change floats over the body
On a jump or a cure, every peer SHALL float a line from just above that body's head, clear of its name tag, rising a few pixels, stacked when several come at once. A line's place is chosen once, when it is born, those born together as one block, and kept over its body until it fades: it never goes to another place, and one that comes later is written over those on show instead of pushing them. The lines are:
- a jump: its signed change and meter word in the meter's colour ("+15 Sed");
- a cure: "Sin " and the status ("Sin sangrado").

A line over a body on the picture SHALL be moved in when an end of it would fall off the side, so it is read whole in both languages; for a body off the picture a line is written where all of it can be read, or not at all.
The lines SHALL start above any speech bubble, any call's window, any plate of what a friend points at or says, any interact prompt, any mark over a player's head (the eye that fills as somebody sees them, the rope, a friend's ring) and any arrow or sign at the view's edge (to a friend, with the name beside it; to the raft, with its picture; the smoke and the rag inland) that stands where they would be drawn, so none is written over; where they would leave the picture there, or lie on a window of the HUD (the crossing's bar and its line among them), they SHALL rise from under the body to its feet, below a bubble or a prompt that is there; with no room there either they SHALL rise beside the body, on its right or else on its left, on the side where no other player stands if there is one; and with no room at all they stay over the body whose meters the HUD shows (the local player, or the friend whom a dead player watches), and any other's are not written: over those meters they would read as theirs. Those that stay with no room SHALL still have a row each, over the ones that are up, or under them where over them is off the picture, and fade in the same three steps as soon as the meters on show are another's. A bubble, a call, a friend's plate, a prompt, a mark, an arrow, a sign or a window that comes over a line later SHALL find it fading: it goes in three steps within 0.15 s, where it is. When that happens in the first quarter of a second of its life, before anybody can have read it, it is born once more, in a place clear of what came.

Hits and drains float nothing (owner, Q3 A, 2026-11-14). Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo coconut floats two lines
- **GIVEN** a solo player at thirst 50 and hunger 50 with a knife and a coconut
- **WHEN** they drink the coconut
- **THEN** "+15 Sed" in Sed's blue and "+5 Hambre" in Hambre's colour float above their head and are gone 1.4 s later

#### Scenario: A teammate sees the float
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** Papo applies sábila while bleeding
- **THEN** "Sin sangrado" floats over Papo's body on Yuni's screen and on Papo's

#### Scenario: A hit floats no number
- **GIVEN** a solo player at 100 health
- **WHEN** a shark bites them for 25
- **THEN** no number floats over them; the blink, the edge flash and the bar chunk show the hit

#### Scenario: A drain floats nothing
- **GIVEN** a solo player whose thirst is 0
- **WHEN** health drains for 3 seconds
- **THEN** nothing floats over them

#### Scenario: Solo at the edge of the picture
- **GIVEN** a solo player 2 px from the left or the right edge of the picture
- **WHEN** a line floats over them
- **THEN** the whole line is on the view

#### Scenario: A drink while the body talks
- **GIVEN** a solo player whose line about the gull is still over their head
- **WHEN** they drink a coconut
- **THEN** "+15 Sed" and "+5 Hambre" rise from over the bubble and every word of the line can be read

#### Scenario: Words at the top of the picture
- **GIVEN** a solo player whose bubble stands against the top of the picture
- **WHEN** they drink a coconut
- **THEN** the lines float over the body, inside the picture

#### Scenario: Solo at sea, with a line up
- **GIVEN** a solo rider, offline, who is saying something under the crossing's line
- **WHEN** "+5 Ánimo" floats for them
- **THEN** it is written neither on their words nor on the crossing's line

#### Scenario: Solo, something is said after the drink
- **GIVEN** a solo player over whose head "+15 Sed" and "+5 Hambre" have floated for half a second
- **WHEN** they say a line there
- **THEN** both texts are gone 0.15 s later, and until then stay where they were

#### Scenario: Solo, one change after another
- **GIVEN** a solo player over whose head "+15 Sed" floats
- **WHEN** "+5 Ánimo" comes half a second later
- **THEN** it is written over "+15 Sed", which does not move but for its own rise

#### Scenario: Solo, words over and under the body
- **GIVEN** a solo player with a card right over their head and a line of their own under their feet
- **WHEN** "+17 Sed" floats for them
- **THEN** it rises beside them, clear of both, and stays on that side until it fades

#### Scenario: A friend just past the edge
- **GIVEN** a friend 4 px past the left edge of the picture, with an arrow and their name there
- **WHEN** "-1 Cuchillo" floats over them
- **THEN** it is written whole on the picture, on neither the arrow nor the name

#### Scenario: A friend under one's own meters
- **GIVEN** a co-op run, and a friend who stands where this player's meters are drawn, with no room for a line over them, under them or beside them
- **WHEN** they drink, or hand something over
- **THEN** nothing is written over this player's meters, and the friend reads their own line on their own screen

#### Scenario: Solo, under a window of the HUD
- **GIVEN** a solo player who has walked to a corner of the island, under a window of the HUD
- **WHEN** they drink a coconut
- **THEN** their lines are written over them all the same

#### Scenario: Watching a friend
- **GIVEN** a dead player who watches a friend standing under the meters window, which shows that friend's meters
- **WHEN** the friend drinks, with no room for a line over them, under them or beside them
- **THEN** "+9 Sed" is written over them

#### Scenario: Solo, seen while they are cured
- **GIVEN** a solo player with a soldier's eye filling over their head
- **WHEN** "Sin veneno" floats for them
- **THEN** it rises from over the eye, and no letter of it is drawn on the mark

#### Scenario: Solo, three changes and no room
- **GIVEN** a solo player, offline, with words over them, under them and at both sides
- **WHEN** they hand something over, eat and drink within a second
- **THEN** each change floats over them in a row of its own, and none is written on another

#### Scenario: Solo, three changes under the meters
- **GIVEN** a solo player, offline, in the corner of the island, where the picture stops and they stand under their own meters' window
- **WHEN** three things change for them, a sixth of a second apart
- **THEN** each line has a row of its own, one under the other, and all of each row is inside the picture

#### Scenario: Somebody else is watched
- **GIVEN** a dead player who watches a friend over whom "+9 Sed" is written with no room for it
- **WHEN** they turn to watch another friend
- **THEN** the line is gone 0.15 s later

#### Scenario: Solo, a companion calls out
- **GIVEN** a solo player, offline, beside a companion whose call is up
- **WHEN** they lose 5 energy
- **THEN** "-5 Energía" is written over the call or beside it, and both are read whole

#### Scenario: A friend points beside one
- **GIVEN** a friend's plate "Papo: ¡Mira! Coco" where "-5 Energía" would be written
- **WHEN** the player loses 5 energy
- **THEN** the line is written over the plate or beside it, and is read for all of its time

#### Scenario: Solo, a call comes over what changed
- **GIVEN** a solo player over whose head "-5 Energía" has floated for a third of a second
- **WHEN** a companion's call comes over it
- **THEN** the line is gone 0.15 s later

#### Scenario: Solo, under the arrow to the raft
- **GIVEN** a solo player at the foot of the picture, where the camera stops, with the arrow to the raft over their head
- **WHEN** something changes for them
- **THEN** the line lies neither on the arrow nor on the picture beside it

### Requirement: Hurt cue on the body
On a hit, every peer SHALL draw the hurt body white for 0.05 s, at any frame rate, then whole until 0.2 s after the hit so the blow is seen, then blink it until 0.6 s. A body that falls or lies SHALL never be hidden by the blink, and nor SHALL one in the middle of a swing: it is drawn white where it would have been hidden. The white and the red edge of the screen SHALL come for every hit, the small ones too, and so SHALL the flinch of a body on its feet. A drain shows nothing on the body. The cue is drawing only: it writes no position, meter, synced value or input, and a run with every art node stripped plays the same. With "Reducir destellos" on, the blink is a steady red tint for the same 0.6 s, which stands in for the white, and the edge does not flash. Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo pinch blinks the body
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** a land crab pinches the player
- **THEN** the player's sprite is white for 0.05 s, whole until 0.2 s, then blinks, and is drawn as before 0.6 s after the pinch

#### Scenario: A drain does not blink
- **GIVEN** a solo player whose thirst is 0
- **WHEN** health drains for 3 seconds
- **THEN** the sprite never blinks

#### Scenario: A teammate's hit shows on their body
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** a crab pinches Yuni
- **THEN** Yuni's body blinks on Papo's screen as well as on Yuni's

#### Scenario: Reduce flashes
- **GIVEN** a player with "Reducir destellos" on
- **WHEN** a shark bites them
- **THEN** their sprite is tinted red for 0.6 s and is never drawn white or hidden by a blink

#### Scenario: Same run with a hit, art or no art
- **GIVEN** the solo sandbar run with fixed intents that checks drawing never changes the simulation
- **WHEN** a crab pinches the player during it, once with art and once with every art node stripped
- **THEN** the positions, meters, inventories and creature states are equal at every frame

#### Scenario: A fall is seen whole
- **GIVEN** a solo player, offline, at 5 health
- **WHEN** a hit downs them
- **THEN** the sprite is white for 0.05 s and is never hidden while it falls and lies

#### Scenario: Solo, four pinches
- **GIVEN** a solo run, offline, with exactly 1 player who stands talking
- **WHEN** a raid crab pinches them for 3 four times, a second apart
- **THEN** each pinch turns the body white, bends it and reddens the edge of the screen

#### Scenario: Struck in the middle of a swing
- **GIVEN** a solo player who swings a machete just after a dog bit them
- **WHEN** the swing is drawn
- **THEN** the body is drawn in every frame in which the blade is

### Requirement: Bleeding drains health
While a player bleeds, the host SHALL take 0.1 health per second from them (6 per minute, the pace of resting thirst), every tick, so the loss is a drain and not a hit. Bleeding never takes a player's last point: at 1 health or less it takes nothing, so bleeding alone never downs or kills and names no cause of death. The wound's own damage is taken at once, as before. Solo bleeds the same way, offline. (Adds bleeding to `docs/GAME_DESIGN.md` §4, Health, "Drains from".)

#### Scenario: Solo bleeding drains health
- **GIVEN** a 1-player run, offline, whose player is at 100 health and starts bleeding
- **WHEN** 30 s pass
- **THEN** the player has 97 health and still bleeds

#### Scenario: Bleeding never takes the last point
- **GIVEN** a solo player, offline, at 2 health who bleeds
- **WHEN** 60 s pass
- **THEN** the player has 1 health, is neither in a last stand nor dead, and no cause of death is recorded

#### Scenario: A shark's strike, then the drain
- **GIVEN** a solo player at 100 health swimming in deep water
- **WHEN** a reef shark strikes them and 10 s pass
- **THEN** the strike took 25 at once and the bleeding has taken 1 since, leaving 74 health

### Requirement: Bleeding stops on its own
Bleeding SHALL end on its own 120 s (4 in-game hours) after the latest wound that started it; a new wound while bleeding restarts the 120 s, and does not add a second drain. The host keeps the time left and every peer receives it with the player's synced meters ("Bleeding time on every peer"), so a client's "Sangrando" bar drains with the host's. The time runs only while the player's meters run (not while waiting out of play). A revive leaves bleeding as it is. Solo works the same, offline.

#### Scenario: Solo bleeding ends after 120 s
- **GIVEN** a 1-player run, offline, whose player starts bleeding at 100 health
- **WHEN** 120 s pass
- **THEN** the player no longer bleeds, the "Sangrando" tag is hidden, and health is 88 and stops falling

#### Scenario: A second wound restarts the time
- **GIVEN** a solo player who started bleeding 100 s ago
- **WHEN** a shark strikes them again
- **THEN** they still bleed 119 s later, and no longer bleed 121 s after the second strike

#### Scenario: A client sees its bleeding end
- **GIVEN** a host and a client, where the host's shark struck the client's player
- **WHEN** 120 s pass on the host
- **THEN** the bleeding ends on the host, and the client's game has its own player no longer bleeding, with its bleeding time at 0

#### Scenario: Waiting out of play freezes the time
- **GIVEN** a bleeding rider who arrives on the next island and waits out of play for 60 s
- **WHEN** they come back into play
- **THEN** they still bleed with the same time left as when they started waiting

### Requirement: Bleeding time on every peer
The host SHALL keep each player's bleeding time left (bleeding-and-sabila D1) in a plain meter property that is synced like the other meters, and set it to 0 when the bleeding ends. Clients only read it. A late joiner gets it with the rest of the player's state. With exactly 1 player, offline, the property is the host's own and nothing is sent.

#### Scenario: A client reads the time left
- **GIVEN** a host and a client, the client's player bleeding on the host with 90 s left
- **WHEN** the client's game reads its own player's bleeding time
- **THEN** it reads 90 s, to within one sync interval

#### Scenario: Solo sends nothing
- **GIVEN** a 1-player run, offline, whose player bleeds
- **WHEN** the bleeding runs its course
- **THEN** the time left counts down to 0 on the player's own game and nothing is sent to anyone

### Requirement: Sunstroke tag on the HUD
While the local player has sunstroke, their screen SHALL show an "Insolación" status row in the meters window, above any "Sangrando" row: a sun icon, the word in the alert red in the committed pixel font, and a cooling bar ("Sunstroke cooling bar"). The row and the blur come and go together. It follows the player's synced sunstroke, so a client's row follows the host. With exactly 1 player, offline, the row works the same.

#### Scenario: A solo player sees why the screen blurs
- **GIVEN** the HUD of a 1-player run, offline, whose player's heat reaches 100
- **WHEN** sunstroke starts
- **THEN** the screen blurs and the "Insolación" row shows with its sun icon and a full bar

### Requirement: Sunstroke cooling bar
The "Insolación" row's bar SHALL show the heat still to shed before sunstroke ends: full at the tuning's sunstroke heat (`sunstroke_at`, 100) and empty at the heat where sunstroke ends (`sunstroke_ends_below`, 60), read from the tuning and the player's synced heat. With exactly 1 player, offline, the bar works the same.

#### Scenario: Cooling down
- **GIVEN** a solo player, offline, with sunstroke, whose heat falls to 80
- **WHEN** the "Insolación" row is drawn
- **THEN** its bar is half full, and the row and the blur go away once heat falls below 60

### Requirement: Reviving pays the reviver
When a player's use of an item stands a downed teammate up, the host SHALL add 15 morale (`revive_morale` in `party_tuning.tres`) to the player who used it, once, at the moment of the revive. The revived player stands as before, at 30 health with no other penalty and with their own morale unchanged by the revive. A use on a standing teammate, a free revive and a player standing themself up during a last stand pay nothing.

With exactly 1 player nobody can be revived by another, so this morale is never paid.

#### Scenario: A teammate revives
- **GIVEN** a player at morale 50 with a cup of rain water, beside a downed teammate at morale 40
- **WHEN** they use the cup on the teammate
- **THEN** the teammate stands at 30 health and morale 40, and the reviver's morale is 65

#### Scenario: The client sees it
- **GIVEN** a client whose player revives the host's downed player
- **WHEN** the host applies the use
- **THEN** the client's own morale reads 15 higher once the host's state arrives

#### Scenario: A drink for a standing teammate
- **GIVEN** a player at morale 50 beside a standing teammate
- **WHEN** they drink a cup, or use an item on the teammate that revives nobody
- **THEN** their morale is not raised by it

#### Scenario: Solo last stand
- **GIVEN** a 1-player run, offline, the player at morale 50 in a last stand with a cup of rain water
- **WHEN** they drink the cup
- **THEN** they stand at 30 health and their morale is still 50

### Requirement: Downed teammates drain morale
While a teammate is downed (not dead, and in play), every standing player of the run SHALL lose 4 morale a minute for each such teammate (`downed_teammate_morale_per_s` in `party_tuning.tres`), wherever they stand, on top of every other morale rule: with a teammate within 5 tiles the company's +2 a minute still counts. The drain ends when the teammate is revived or dies; a death then costs the −30 the "Morale" requirement already gives. A player who is downed, dead or in a last stand pays nothing. Only the host works it out, from the players of its own session.

With exactly 1 player health 0 is a last stand or death, never the downed state, and there is no teammate to count: the drain never applies.

#### Scenario: One teammate down
- **GIVEN** two players more than 5 tiles apart by day, one of them downed
- **WHEN** a minute passes
- **THEN** the standing player has lost 4 morale and the downed one none

#### Scenario: Two down
- **GIVEN** three players apart by day, two of them downed
- **WHEN** a minute passes
- **THEN** the standing player has lost 8 morale

#### Scenario: Staying beside them
- **GIVEN** a standing player within 5 tiles of their one downed teammate
- **WHEN** a minute passes
- **THEN** the standing player has lost 2 morale

#### Scenario: Revived
- **GIVEN** a standing player draining for one downed teammate
- **WHEN** the teammate is revived
- **THEN** the drain stops at once

#### Scenario: Host and client
- **GIVEN** a host whose player is downed and a client whose player stands
- **WHEN** time passes
- **THEN** the client's player loses morale 4 a minute faster than before on the host, and the client sees the host's value

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player at 0 health in a last stand
- **WHEN** the meters tick
- **THEN** no downed drain applies to anyone

### Requirement: Ánimo tiers
Morale SHALL put each player in one of three tiers read from data (`animo_tuning.tres`), each entered when morale falls below its `enter_below` and left upward only when morale is at its `leave_at` or more: *Entero* at rest, *Bajón* (below 50, left at 55) and *Hundío* (below 20, left at 25). Between a tier's two values the player stays in the tier they were in, so a morale that wobbles on a line changes the tier once. The tier is derived on every peer from the morale that peer has and is not itself sent. The lowest tier's entry value SHALL equal `hallucinate_below`. A lone player moves through the tiers by the same rules.

#### Scenario: Entering and leaving Bajón
- **GIVEN** one offline player at rest
- **WHEN** morale goes to 50, then 49.9, then 54.9, then 55
- **THEN** the tier is Entero, Bajón, Bajón, Entero

#### Scenario: A wobble changes the tier once
- **GIVEN** a player at rest
- **WHEN** morale alternates between 49 and 51 twenty times
- **THEN** the tier changed once and is Bajón

#### Scenario: A client's copy
- **GIVEN** a client whose copy of a player receives morale 10 from the host
- **WHEN** the value is set
- **THEN** that copy's tier is Hundío without any tick on the client

### Requirement: The lowest tier wears you out
While a player is in a tier whose data names an energy drain (Hundío: 0.1 per second), the host SHALL take that much energy per second, never taking energy below the tier's floor (25) and never changing energy that is already under it. No other tier costs energy, and forced visions cost none. The rule needs no teammate: a lone player pays it and ends it alone by raising morale to 25 (two fires lit, a found text read after a fire, a song).

#### Scenario: Solo drain
- **GIVEN** one offline player with morale 10 and energy 100, at rest
- **WHEN** 10 s pass
- **THEN** energy is 99

#### Scenario: The floor
- **GIVEN** the same player with energy 25.5
- **WHEN** 30 s pass
- **THEN** energy is 25; with energy 12 instead it stays 12

#### Scenario: Bajón is free
- **GIVEN** a player with morale 40
- **WHEN** 60 s pass
- **THEN** energy has not changed and they are not hallucinating

### Requirement: Forced visions
The host SHALL be able to make a player hallucinate at any morale for a time, by setting the `HALLUCINATING` status for that long (`forced_vision_s`, 60 s, unless the cause names its own). Three things do: the beach mushroom when its 40 % chance comes up (120 s, its effect's own time); the second swig of rum within 120 s of the first (60 s); and the moment sunstroke starts (60 s, once per sunstroke). A longer time already running is not cut short. Curing the status ends them. They do not change the Ánimo tier and carry no energy cost. A dead player gets none. A lone player gets them by the same rules.

#### Scenario: Solo eats the mushroom
- **GIVEN** one offline player with morale 100 and hunger 50
- **WHEN** they eat a beach mushroom and the roll is 0.1
- **THEN** they are hallucinating for 120 s and then are not; with a roll of 0.9 they never were

#### Scenario: Solo drinks twice
- **GIVEN** one offline player with a bottle of rum
- **WHEN** they take a swig, and 10 s later another
- **THEN** they are not hallucinating after the first and are for 60 s after the second; two swigs 121 s apart bring none

#### Scenario: Sunstroke
- **GIVEN** a player whose heat reaches 100
- **WHEN** sunstroke starts
- **THEN** they are hallucinating for 60 s, and the sunstroke lasting longer does not start them again

#### Scenario: A cure
- **GIVEN** a player 5 s into forced visions
- **WHEN** the status is cured
- **THEN** they are no longer hallucinating

### Requirement: Ánimo auras
Morale SHALL also change by the Ánimo auras a player stands in. An aura is a row of data (`animo_auras.tres`) with an id, a rate in morale per second (above 0 lifts, below 0 sinks), a radius in tiles and whether it keeps a player company at night. A creature, a structure's recipe and a set piece each name at most one aura by id. Each tick the host adds, for each player, the rates of the auras within their radius of that player; auras of the same id count once however many are in range, and different ids add. A living teammate in play carries the company aura (+2 a minute within 5 tiles, keeps company) and a lit fire carries the fire aura (+4 a minute, within 5 tiles, keeps company), so the company and fire rules of "Morale" are these two rows. The night drain SHALL apply only while no aura in range keeps company. A structure that can be lit carries its aura only while lit. The rule is the same with exactly 1 player, who has no company aura and can hold the night off with a fire or a place that keeps company.

#### Scenario: A place lifts morale within its radius
- **GIVEN** one offline player with morale 50 by day, 3 tiles from the Virgencita (+0.1 a second within 4 tiles)
- **WHEN** 60 s pass
- **THEN** morale is 56; 5 tiles from her, 60 more seconds change nothing

#### Scenario: A wreck sinks it, and two count once
- **GIVEN** one offline player with morale 50 by day, 1 tile from two wrecked rafts (-0.1 a second within 4 tiles each)
- **WHEN** 60 s pass
- **THEN** morale is 44

#### Scenario: Company is one aura
- **GIVEN** a player with two living teammates within 5 tiles
- **WHEN** the host works out the morale rate
- **THEN** it is +2 a minute, once; a dead teammate and a rider waiting out of play give nothing

#### Scenario: Something that keeps company stops a lone night
- **GIVEN** one offline player with morale 50 at night, 1 tile from a cross (keeps company) and no fire
- **WHEN** 60 s pass
- **THEN** morale has not fallen; with the cross gone, 60 more seconds take 5

#### Scenario: A fire's embers give nothing
- **GIVEN** a built fire that has gone out
- **WHEN** a player stands beside it at night with no teammate
- **THEN** the night drain applies; lit again, it does not

#### Scenario: A creature's aura follows it
- **GIVEN** a shore soldier (aura `miedo`, 5 tiles) 2 tiles from a player
- **WHEN** the host works out the morale rate
- **THEN** it includes -0.1 a second; with the soldier 6 tiles away it does not

### Requirement: La cruz
When a player dies on walkable land of the island, the host SHALL stand a cross on that cell on every peer, a joiner included: a flavour sign whose text is one epitaph from the epitaph pool, in Spanish and English, that names nobody, gives no cause and holds no number. Of the pool it SHALL be the one the host's game has never written, else the one it wrote longest ago, so no two crosses of a run say the same while the pool has another. A player who dies as a rider of a crossing, in the water or off the island's ground leaves no cross. The cross carries the cross aura (see "Ánimo auras"). When a living player reads a cross of this run and puts the note away, one line from the visit pool is written in that player's libreta, once per cross per run, on their own peer: one they have not read, or the one they read longest ago, so each cross of a run SHALL have another line of the pool, while there is one. At most 16 crosses stand on an island. A teammate is needed to visit a cross; the solo alternative is "The cross a run before left" (endings-progression).

#### Scenario: A cross where a teammate fell
- **GIVEN** two players on island 2, one of them standing on a sand cell
- **WHEN** that one dies
- **THEN** a cross stands on the centre of that cell with an epitaph of the pool in both languages, and 1 tile from it the survivor is in its aura

#### Scenario: The sea keeps no cross
- **GIVEN** two players, one of them in deep water
- **WHEN** that one dies
- **THEN** no cross stands, and the survivor carries the death all the same

#### Scenario: Every peer has it
- **GIVEN** a host and a client on island 3
- **WHEN** the host's player dies on land
- **THEN** the client has a cross at the same position with the same epitaph, and a player who joins afterwards has it too

#### Scenario: A visit is written once
- **GIVEN** a survivor reading a teammate's cross
- **WHEN** they put the note away, then read it and put it away again
- **THEN** their libreta gained one line, from the visit pool

#### Scenario: Two friends lost
- **GIVEN** three players, one of whom dies on island 2 and another on island 3
- **WHEN** the third reads both crosses
- **THEN** the two epitaphs differ

#### Scenario: Two crosses on one island
- **GIVEN** a survivor on an island with two crosses
- **WHEN** they read one and then the other
- **THEN** their libreta gains two different lines

### Requirement: Luto
When a player dies, the host SHALL apply the ally's-death morale change to every player still alive and each of them SHALL carry that death, marked with the number of the island the party was on (the island left, for a death during a crossing). A player's morale ceiling is 100 less 15 for each death carried, and never less than 55; morale SHALL never rise above the ceiling, and lowering the ceiling takes morale down to it at once. The ceiling reaches every peer. A dead player carries nothing. When a dead teammate comes back (coop-networking "A dead friend comes back once"), each living player puts down one death of the island the party leaves, and the ceiling rises with it. The game never shows how many deaths a player carries. Luto needs a teammate: with exactly 1 player nobody else can die, so a solo player never carries it (see "The rite" for what solo has instead).

#### Scenario: A teammate dies
- **GIVEN** three players on island 2, one of them with morale 60
- **WHEN** one of the others dies
- **THEN** each survivor's ceiling is 85, the one with 60 has 30, and the dead player's ceiling is still 100

#### Scenario: The ceiling holds
- **GIVEN** a player whose ceiling is 85 with morale 85
- **WHEN** they gain 50 morale, then lose 40
- **THEN** morale is 85, then 45

#### Scenario: A second death weighs more, to a limit
- **GIVEN** a player carrying one death
- **WHEN** a second teammate dies
- **THEN** their ceiling is 70; carrying any number, it is never under 55

#### Scenario: A solo player carries nothing
- **GIVEN** one offline player on island 3
- **WHEN** they play the island through
- **THEN** their ceiling is 100 throughout and nothing was sent

#### Scenario: The teammate is back
- **GIVEN** a player carrying the death of a teammate who died on this island
- **WHEN** the party lands on the next one and the teammate comes back
- **THEN** the player's ceiling is 100 again

### Requirement: The rite
From island 2 on, an on-graph island with a sand cell beside water SHALL have a rite point on its shore, on the same cell on every peer, and a memorial set piece SHALL have one beside it. A living player who carries a death from an earlier island may hold interact at either for 3 s; so may anyone at a memorial that has not been tended. If the holder carries 2 driftwood and no cross stands at that point, the rite plants a cross (the wood is taken, and the cross stands there carrying the rite's aura); otherwise it casts a flower to the sea and takes nothing. The host then lifts every death from an earlier island off the holder and off each living teammate within 5 tiles of the point, gives +10 morale to each player it lifted something from (and to the holder of a memorial's first rite), and each of those players' libretas gains one line. A memorial that has been tended carries the rite's aura instead of its own. Deaths from the island the party is on are not lifted. Solo alternative: a solo player carries no luto, so the shore's point offers them nothing; the rite at a memorial is theirs as an optional comfort, with the same +10, the same change to the place and a line in la libreta.

#### Scenario: A cross on the next island
- **GIVEN** a survivor who carries a death from island 2, on island 3 with 3 driftwood and morale 50
- **WHEN** they hold interact at the shore's rite point for 3 s
- **THEN** their ceiling is 100, their morale is 60, they have 1 driftwood, a cross stands by the water and their libreta has one more line

#### Scenario: A flower when there is no wood
- **GIVEN** the same survivor with 1 driftwood
- **WHEN** they hold the rite
- **THEN** the weight is lifted, they still have 1 driftwood and no cross stands

#### Scenario: Too soon
- **GIVEN** a survivor on the island where their teammate died
- **WHEN** they stand at the shore's rite point
- **THEN** no rite is offered; on the next island it is

#### Scenario: Standing in it
- **GIVEN** two survivors 4 tiles apart at the shore's point and a third 7 tiles away, all carrying a death from an earlier island
- **WHEN** one holds the rite
- **THEN** the two have nothing left to carry, and the third still does and can still hold it

#### Scenario: Only the host decides
- **GIVEN** a client whose player carries a death from an earlier island
- **WHEN** the client's own copy of the rite point reports a use
- **THEN** nothing changes on the host; when the host completes that player's hold, the client's ceiling is 100 and the cross stands on both

#### Scenario: A solo player tends a wreck
- **GIVEN** one offline player with morale 40 beside a wrecked raft's rite point
- **WHEN** they hold interact for 3 s
- **THEN** morale is 50, the wreck no longer sinks morale, la libreta has one more line, and a second hold is not offered

### Requirement: A background's manía
Each background SHALL have exactly one mild drawback in its data. A meter manía (`meter_drain_per_min`) takes that many extra points a real minute from the named meter while the player is on an island and standing (not down, captive, taken or dead); the host applies it. In the family's bed ("A day in the family's bed") a manía takes no thirst and no hunger: the house sees to both. It is wear, not an effort: the energy it takes does not end a breather or start its wait again ("Catching your breath"). A meter manía bound to dry land (`drain_away_from_water_tiles` above 0) takes nothing while a water cell (deep, shallows or brackish) lies within that many tiles of the player's cell, their own cell included; the host looks again every 0.5 s, so a tide that comes in or goes out counts. The Pescador's is bound to 3 tiles. A work manía (a BUILD_SPEED or REPAIR_SPEED modifier below 1) makes that player's bench and building work, or their raft mends and every other repair (escape-routes "A repair goes at the mender's pace"), take longer by that factor. A manía that takes Ánimo SHALL take it as slowly as the rest of the Ánimo is lost by whoever carries something that slows it (*Foto de la familia*, 30%). A player with no background has none. The manía applies to a lone offline player as to anyone; it needs no teammate.

#### Scenario: A solo Mecánico sweats
- **GIVEN** one offline Mecánico standing on an island
- **WHEN** 60 s pass
- **THEN** they have lost 0.6 more thirst than a player with no background would

#### Scenario: A Médico mends slower, and only mends
- **GIVEN** a Médico and the 10 s mend and the 20 s rope twist
- **WHEN** their times are read
- **THEN** the mend takes 13.3 s and the twist 20 s

#### Scenario: The Pescador by the water
- **GIVEN** one offline Pescador on an island
- **WHEN** 60 s pass with water 2 tiles away, 60 s standing in the shallows, then 60 s with no water within 3 tiles
- **THEN** his Ánimo is unchanged after the first two minutes and 0.5 lower after the third

#### Scenario: Solo, the Ex-militar catches his breath
- **GIVEN** one offline Ex-militar on an island with energy 0, whose manía takes 1 energy a minute
- **WHEN** he stands still for 30 s
- **THEN** he has about 12 energy, half a point less than a Pescador would, and the breather goes on

#### Scenario: Solo, the photo in a Pescador's bag
- **GIVEN** one offline Pescador with *Foto de la familia*, no water within 3 tiles
- **WHEN** 60 s pass
- **THEN** his manía has taken 0.35 Ánimo instead of 0.5

#### Scenario: Solo, a Mecánico in the family's bed
- **GIVEN** one offline Mecánico with 5 thirst left who lies down in the family's bed on the storm key
- **WHEN** the bed's whole rest passes
- **THEN** the manía has taken no thirst from them, and it takes it again once they are up

### Requirement: La siesta
A player SHALL be able to lie down for a siesta with the rest button, on the ground of any island, when the clock reads 12:00 to 15:00 (`rest_tuning.tres` `siesta_start_s`, `siesta_end_s`), they stand on land on a shaded cell, their thirst is not empty and they are alive, on their feet and not a captive. The host decides; a refusal changes nothing and tells that player why in one line. While the siesta lasts the body lies still and the host gives back `siesta_energy_per_s` (0.4) energy per second, never past the starving cap, and takes `siesta_thirst_per_s` (0.1) thirst per second on top of the ordinary drain. It ends at once when the player presses anything or their intent moves, runs or interacts; when they lose more than `hit_epsilon` (0.25) health in one host step; when thirst is empty; when the clock leaves the siesta hours; and when they are downed, captured or leave the island. While the raft waits for the dark (survival-meters "Waiting for the dark") the end of the siesta hours does not get the player up: they stay down and wait. A siesta counts as resting for the faster pace (weather-daynight "The night goes faster while the party sleeps"), is refused while a raid is warned or marching or a patrol squad is out, and ends when one comes. It needs no teammate: one offline player takes a siesta alone.

#### Scenario: Solo siesta in shade
- **GIVEN** one offline player at 12:40 on a shaded beach cell with energy 20 and thirst 80
- **WHEN** they press rest and 30 s pass
- **THEN** they are still in a siesta, energy is 32 and thirst is 73.4 (3.6 from the shade's drain, a fifth faster alone, and 3 from the siesta)

#### Scenario: Refused in the sun
- **GIVEN** one offline player at 12:40 on an unshaded cell of an island that has a roof
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Al sol no hay siesta: busca un techo."; on an island with no roof the line names the shade there is, or that there is none (ui-shell "Where the island has its shade")

#### Scenario: A hit ends it and a slow drain does not
- **GIVEN** one offline player in a siesta who is bleeding
- **WHEN** 5 s pass and then something takes 5 health at once
- **THEN** they are still resting after the 5 s and on their feet the step after the hit

#### Scenario: Three o'clock
- **GIVEN** one offline player in a siesta
- **WHEN** the clock reaches 15:00
- **THEN** they get up and read "Se acabó la siesta."

#### Scenario: Three o'clock with the raft ready
- **GIVEN** one offline player in a siesta, the raft built and a patrol boat that would see it launch
- **WHEN** the clock reaches 15:00
- **THEN** they stay down, now waiting for the dark

### Requirement: Sleeping the night
A player SHALL be able to lie down to sleep with the rest button during the night phase, on land, within `sleep_fire_radius_tiles` (5) of a lit fire or on a cell with a roof overhead (the layout's hut cells, or any roof the terrain has: the freighter's rooms), with thirst not empty, while no raid is warned or marching and no patrol squad is out. The host counts the seconds of that night each player sleeps. A sleeper wakes at once on their own press or intent, on a hit, on an empty thirst, when no lit fire is in reach and no roof is overhead, when they carry what feeds a fire and the last lit fires in reach turn low with no roof overhead (once each time they lie down), and with every other sleeper when a raid is warned or a patrol squad lands. While a player sleeps the host SHALL give them `sleep_energy_per_s` (0.7) energy per second of the clock, 21 an hour, never past the starving cap: an empty bar is full in under five hours, which one small fire burns. The energy is theirs as it comes: a sleeper who gets up, is woken or runs out of fire keeps it, and dawn pays nothing on top. When the night phase ends every sleeper gets up and reads whether they slept it through (at least `full_night_s`, 150 s) or how many hours they slept. The health of "Food turns into health" comes second by second as well, and waits for no dawn. Waking and sleeping again in the same night keeps the seconds already slept. A rule that speaks of the party holds for a party of one: one offline player sleeps by their own fire.

#### Scenario: Solo full night
- **GIVEN** one offline player with energy 0 asleep by a lit fire for 150 s of the night
- **WHEN** dawn begins
- **THEN** they get up, energy is 100 and they read "Amaneció. Dormiste la noche entera."

#### Scenario: Solo, to bed at half past two
- **GIVEN** one offline player with energy 0 who lights a small fire and lies down at 02:30
- **WHEN** dawn begins
- **THEN** they get up with energy 73 and read "Amaneció. Dormiste 3 h: algo es algo."

#### Scenario: Solo, up before dawn
- **GIVEN** one offline player with energy 20 asleep by a lit fire for 30 s
- **WHEN** they press a key
- **THEN** they get up with energy 41

#### Scenario: Solo, on an empty stomach
- **GIVEN** one offline player with energy 45 and hunger 0
- **WHEN** they sleep 30 s by a lit fire
- **THEN** energy is 50

#### Scenario: No bed
- **GIVEN** one offline player at night 6 tiles from the only lit fire, not under a roof
- **WHEN** they press rest
- **THEN** they stay up and read "Sin candela ni techo no se duerme. La fogatica lleva 2 madera, 1 yesca."; on a hut cell the same press lies them down

#### Scenario: The fire dies
- **GIVEN** one offline player asleep by a fire, not under a roof
- **WHEN** the fire goes out
- **THEN** they wake and read "Se apagó la candela y te despertaste."

#### Scenario: A raid wakes the sleeper
- **GIVEN** one offline player asleep by a fire
- **WHEN** the island's raid is warned
- **THEN** they wake at once, read "¡Arriba to' el mundo, que viene algo!", and cannot lie down again until the raid is over

#### Scenario: Solo, woken to feed the fire
- **GIVEN** one offline player asleep beside a small fire, not under a roof, with one driftwood in the bag
- **WHEN** the fire starts to burn low
- **THEN** they wake while it is still lit and read "La candela se apaga. Échale leña y sigue durmiendo." with the energy of the hours slept already theirs; if they feed it and lie down again, they sleep on to dawn

#### Scenario: Solo, a cabin for a bed
- **GIVEN** one offline player at night in a room of the freighter with no fire near
- **WHEN** they press rest
- **THEN** they lie down; out on the reef's sand the same press is refused for want of fire or roof

### Requirement: A fire at midday
Between 10:00 and 16:00 a lit fire SHALL add Calor to every living player within the table's distance of it (2 tiles) at the table's rate (1 per second; `game/resources/caldero.tres`), in shade or out of it, on top of the sun's own rise. Outside those hours, beyond that distance, or once the fire is out it adds nothing. The host applies it; a lone player is warmed by the same rule.

#### Scenario: Solo cooks at noon
- **GIVEN** one offline player with Calor 20 standing 1.9 tiles from a lit fire at midday
- **WHEN** 10 s pass
- **THEN** the fire has added 10 Calor; at 2.1 tiles, after 16:00, or with the fire out, it adds none

### Requirement: El Recomendado is a bit worse at everything
El Recomendado SHALL have no skill and no recipe of his own, SHALL work the bench, build sites and mends at 0.85 times the base speed, and while he stands on an island SHALL lose each minute 0.3 thirst, 0.3 hunger, 0.4 energy and 0.3 Ánimo more than a player with no manía. Every number is in his background file. Every recipe a run needs stays open to him, so one offline player can win as him.

#### Scenario: Solo, he works slower and tires sooner
- **GIVEN** exactly one offline player playing El Recomendado
- **WHEN** he works a recipe of 85 s, and stands 60 s on an island
- **THEN** the recipe takes him 100 s, and his energy is 0.4 lower than it would be with no manía

### Requirement: Mojao
The host SHALL keep a wetness from 0 to the soak tuning's most on every player. It rises while the player is in the water (swimming, diving or wading; a rider on a crossing's deck is not in the water) and while rain falls with no roof, tarp or canopy over the player; otherwise it falls: at the tuning's drying rate, multiplied in direct sun during the midday hours, by a smaller factor in direct sun at other hours and by a factor below 1 at night, plus a fixed rate within the tuning's distance of a lit fire. While the wetness is above 0 the player has the `SOAKED` status; at 0 the status ends. The status and the wetness are host state that every peer receives like the other meters; a client never sets either. Every number is in `soak_tuning.tres`. The rules are the same with exactly 1 player.

#### Scenario: A swim soaks
- **GIVEN** one offline player, dry
- **WHEN** they are in the water for 2 s
- **THEN** they are soaked and their wetness is at its most

#### Scenario: A roof keeps the rain off
- **GIVEN** a squall falling
- **WHEN** one player stands under cover for 10 s and then in the open for 2 s
- **THEN** they are dry under cover and soaked in the open

#### Scenario: A rider on the deck
- **GIVEN** a rider aboard a raft at sea in calm weather
- **WHEN** time passes
- **THEN** the sea under the deck does not soak them

#### Scenario: Noon dries faster than night
- **GIVEN** a fully soaked player out of the water
- **WHEN** they dry in direct noon sun, in shade by day, and at night alone
- **THEN** the noon sun takes the least time and the night the most

#### Scenario: A fire dries
- **GIVEN** a fully soaked player at night
- **WHEN** they stand within the tuning's distance of a lit fire
- **THEN** they are dry in less than a third of the time it takes alone

### Requirement: Soaked heat
While a player is soaked, a rise in Calor from the sun SHALL be the soak tuning's factor of what it would have been. A fall in Calor is unchanged.

#### Scenario: Slower rise
- **GIVEN** one soaked player in direct midday sun
- **WHEN** 1 s passes
- **THEN** Calor rises by the dry rise times the factor

#### Scenario: Same fall
- **GIVEN** one soaked player in shade by day at Calor 50
- **WHEN** 1 s passes
- **THEN** Calor falls by the ordinary rate

### Requirement: Mojao on the HUD
While the shown player is soaked the meters window SHALL show a "Mojao" row under the bars: a drop, the word and a bar filled to the wetness over its most, on the host and on clients. A soaked player out of the water SHALL be drawn with small drips beside the figure on every peer; with "Reducir destellos" on the drips hold still. Drying is shown as any status ending. Drawing only.

#### Scenario: The row
- **GIVEN** one offline player at half wetness
- **WHEN** the HUD is drawn
- **THEN** the "Mojao" row shows with its bar half full, and it is gone once they are dry

#### Scenario: The drips
- **GIVEN** one offline player who waded in and walked out
- **WHEN** the marks are drawn
- **THEN** the figure has the tuning's number of drips, and none once dry

### Requirement: Maximum Salud
Every player SHALL have a maximum Salud, 100 at the start of a run (data). Salud SHALL never rise above it, and lowering it takes Salud down to it at once. The maximum SHALL reach every peer with the player's other meters, including a peer that joins later. Nothing but a promise changes it during a run.

#### Scenario: Salud keeps under its maximum
- **GIVEN** a player whose maximum Salud is 80 with Salud 80
- **WHEN** they gain 50 Salud, then lose 30, then gain 10
- **THEN** Salud is 80, then 50, then 60

#### Scenario: One offline player starts full
- **GIVEN** one offline player starting a run
- **WHEN** the run begins
- **THEN** their maximum Salud is 100 and their Salud is 100

### Requirement: La promesa
The Virgencita's set piece SHALL have a promise point beside it, at the same place on every peer. A living player on their feet who has made no promise this run MAY hold interact there for 3 s; the host then lowers that player's maximum Salud by 20 for the rest of the run and they are owed one time of getting up alone. The host SHALL refuse a second promise in the same run, a promise from a player who is down or dead, and one that would leave the maximum under 40; the prompt SHALL NOT be offered in those cases. The promise is each player's own. A promise that is owed is kept once: the host stands the player up with 15 Salud and the promise is spent. When it is kept depends on who could have helped:
- Solo (exactly 1 player, or the last player alive): the moment Salud reaches 0, on land or at sea, with no last stand. This is the solo alternative to a teammate's revive.
- Co-op (another player alive): the player goes down as always; if the downed timer ends without a revive, the promise is kept in place of dying. A teammate's revive leaves the promise owed.
A keepsake's free revive is used before the promise.

#### Scenario: One offline player makes the promise and it saves them
- **GIVEN** one offline player with Salud 100 at the Virgencita
- **WHEN** they hold interact at the candle for 3 s, and later their Salud reaches 0
- **THEN** after the hold their maximum Salud is 80 and the prompt is gone; at 0 they are not in a last stand and not dead, their Salud is 15 and the promise is spent

#### Scenario: Solo, the second time is the ordinary last stand
- **GIVEN** a solo player whose promise was kept
- **WHEN** their Salud reaches 0 again on land
- **THEN** their last stand begins

#### Scenario: Co-op, nobody comes
- **GIVEN** a player with a promise owed and a living teammate
- **WHEN** their Salud reaches 0 and the downed timer runs out
- **THEN** they were downed for the whole timer, then stand with 15 Salud; the promise is spent

#### Scenario: Co-op, a teammate comes
- **GIVEN** a downed player with a promise owed
- **WHEN** a teammate revives them
- **THEN** they stand with the revive's Salud (never above their maximum) and the promise is still owed

#### Scenario: One promise a run
- **GIVEN** a player who made a promise on island 2
- **WHEN** they reach another Virgencita on island 4
- **THEN** no promise is offered and their maximum Salud is still 80

#### Scenario: A client cannot promise by saying so
- **GIVEN** a host and a client at the Virgencita
- **WHEN** the client's copy of the point reports a hold the host did not see
- **THEN** nothing changes on any peer

### Requirement: Sabor
A player whose background has the Ánimo skill (the Músico) SHALL carry a Sabor meter from 0 to 100, held by the host. Each second it SHALL gain 1.5 for every living teammate within 8 tiles of him who is working hard (a bench craft, a build site or a mend under way, or a paddle held on the crossing he rides) and 0.6 while he works himself. After 60 s in a row with no such work it SHALL lose 0.2 a second. A Músico who is down, captive or dead gains nothing. Every number is data (`sabor_tuning.tres`). Solo alternative: with exactly one player, offline, his own work is the only source, at the own-work rate, and that is enough to reach every song.

#### Scenario: A lone Músico fills it by his own work
- **GIVEN** exactly one offline player, a Músico, with Sabor 0, working at a bench
- **WHEN** 60 s pass
- **THEN** his Sabor is 36

#### Scenario: A teammate's work in reach fills it faster
- **GIVEN** a host Músico with Sabor 0 standing idle and a teammate working at a bench 1 tile away
- **WHEN** 10 s pass
- **THEN** his Sabor is 15; with the teammate working 10 tiles away it would still be 0

#### Scenario: Nobody else carries the meter
- **GIVEN** a Pescador working at a bench
- **WHEN** 10 s pass
- **THEN** their Sabor is 0

### Requirement: The Músico's songs
The three songs SHALL be data rows named after styles (son at 30, guaguancó at 60, bolero at 100), never a real song. When the Músico uses an instrument (the maracas) the host SHALL start the best song his Sabor opens and take that song's threshold from the meter; below 30, or while a song plays, the maracas do only what they do for anyone: 8 Ánimo to the one who plays and to every living player within 5 tiles, a use spent, and the noise a patrol hears. While a song lasts (45 s the son, 60 s the others) every living player within 8 tiles of him, himself included, and every rider of the crossing he rides SHALL gain its Ánimo each second (0.2, 0.2, 0.3), the bolero's energy (0.3 a second), and work the bench, build sites and mends at the song's factor (1.25 for the guaguancó and the bolero). Solo alternative: with exactly one player the song's gifts land on the Músico himself.

#### Scenario: Solo, the maracas start the son
- **GIVEN** exactly one offline player, a Músico, with Sabor 36 and Ánimo 40, carrying maracas
- **WHEN** he plays them
- **THEN** the son plays, his Sabor is 6, and 5 s later his Ánimo is above where the maracas left it

#### Scenario: The guaguancó speeds the work
- **GIVEN** a Músico (who works at 0.9) with Sabor 60 and a recipe of 100 s
- **WHEN** he plays, and then works the recipe
- **THEN** it takes him 88.9 s instead of 111.1 s while the guaguancó lasts, and 111.1 s again once it ends

#### Scenario: One song at a time
- **GIVEN** a Músico whose son is playing, with Sabor 100
- **WHEN** he plays the maracas again
- **THEN** no new song starts and his Sabor is still 100

#### Scenario: The maracas in anybody's hands
- **GIVEN** a party of three with Ánimo 40, a Pescador with the maracas, one teammate 4 tiles from him and one 7 tiles away
- **WHEN** he plays them
- **THEN** he and the near one have 48 and the far one 40; alone he has 48

### Requirement: Catching your breath
A player who keeps their hands off the controls (no move direction, interact not held) SHALL start a breather after `breather_delay_s` (5 s): energy then comes back at `breather_energy_per_s` (0.5 per second) up to `breather_energy_cap` (25), and never past the starving cap. The player may stand on land or float in the water; a breather SHALL NOT run while they swim under their own power, craft, ride a crossing, lie downed, stand in a last stand, are held captive, or lie in a siesta or asleep (rest-and-sleep gives its own energy). Any energy spent, a move direction or a held interact SHALL end the breather and start the wait again; energy an oficio's manía wears away is not spent, so every oficio gets its breath back. The ordinary drains (thirst, hunger, heat) go on during it. The three numbers are data in `survival_tuning.tres`; a delay or a rate of 0 turns the rule off. Only the host runs it; energy reaches clients as it always does. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, out of strength with nothing to eat
- **GIVEN** one offline player on land with energy 0 and no food
- **WHEN** they stand still for 5 s, then 20 s more
- **THEN** energy is 0 after the 5 s and 10 after the rest, and they walk instead of crawling

#### Scenario: The cap
- **GIVEN** a player with energy 24 standing still
- **WHEN** 60 s pass
- **THEN** energy is 25

#### Scenario: Never lowers
- **GIVEN** a player with energy 60 standing still
- **WHEN** 60 s pass
- **THEN** energy is 60

#### Scenario: Effort starts the wait again
- **GIVEN** a player with energy 0 who has stood still for 4 s
- **WHEN** they take a step, then stand still for 4 s
- **THEN** energy is still 0

#### Scenario: Standing in the shallows
- **GIVEN** a player in the shallows with energy 0 and no move direction
- **WHEN** 15 s pass
- **THEN** energy is 5

#### Scenario: Not on a crossing
- **GIVEN** a player riding a crossing with energy 0 and hands off the controls
- **WHEN** 30 s pass
- **THEN** energy is 0

#### Scenario: Starving
- **GIVEN** a player with hunger 0 (starving cap 50) and energy 0, standing still
- **WHEN** 120 s pass
- **THEN** energy is 25

#### Scenario: A manía is not an effort
- **GIVEN** one offline player of an oficio whose manía wears energy, with energy 0
- **WHEN** they stand still for 90 s
- **THEN** energy has come back up to the cap of 25 and stays there

### Requirement: A float keeps its breather
A player in the water who gives no move direction and holds no interact SHALL be floating for the breather of "Catching your breath", whether the body has no energy or some: the breather SHALL start after its wait and SHALL go on as energy comes back, up to its cap. A move direction in the water (a stroke) SHALL end it, as any energy spent does, except while the player is winded (player-movement "Swimming"): a winded player's strokes are ignored, so they count as floating, and their breath comes back at `winded_energy_per_s` (1.5 a second) instead of the breather's rate until the cap. A dive SHALL NOT count as floating. Thirst and wetness in the water are unchanged. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, floating with no strength
- **GIVEN** one offline player in deep water with energy 0 and hands off the controls
- **WHEN** 15 s pass
- **THEN** energy is 15 (winded: 5 s of wait, 10 s at 1.5)

#### Scenario: A stroke ends it once the breath is back
- **GIVEN** a floating player whose breather is running and who is not winded
- **WHEN** they swim for 1 s
- **THEN** the breather has stopped and the swim cost energy

#### Scenario: Under water
- **GIVEN** a player in a dive with no move direction
- **WHEN** 15 s pass
- **THEN** no breather has started

### Requirement: Sunburn from the sun
The host SHALL burn a player (the `SUNBURN` status, "Quemao") in any tick where their Calor stands at the sunstroke mark while they are in direct sun: the day phase, not shaded and not in the water, on land or on a deck at sea. The burn lasts the tuning's `sunburn_s` (720 s, one day of the clock) and then ends by itself; while the player stays at the mark in direct sun its time is held at full. Shade, water and the night never burn. Sábila ends the burn at once. Companions have no Calor and never burn. The rules are the same with exactly 1 player.

#### Scenario: Solo, a noon burns
- **GIVEN** one offline player at Calor 0 in direct sun at 10:00 on the sandbar
- **WHEN** 140 s pass
- **THEN** sunstroke has started and the player is burnt with a day of burn left

#### Scenario: Shade never burns
- **GIVEN** one player at Calor 100 in shade by day
- **WHEN** 10 s pass
- **THEN** they are not burnt

#### Scenario: The burn wears off
- **GIVEN** one player burnt by the sun
- **WHEN** a day of the clock passes out of the sun
- **THEN** the burn has ended by itself

#### Scenario: Sábila
- **GIVEN** one burnt player holding sábila at full health
- **WHEN** they use it
- **THEN** the burn ends and one sábila is spent

### Requirement: Burnt heat
While a player is burnt, a rise in Calor from the sun SHALL be the tuning's `sunburn_heat_rise_factor` (1.5) times what it would have been. A fall in Calor is unchanged, and the burn takes no health. With the `SOAKED` status both factors apply.

#### Scenario: Faster rise
- **GIVEN** one burnt player in direct midday sun
- **WHEN** 1 s passes
- **THEN** Calor rises by the plain rise times 1.5

#### Scenario: Same fall
- **GIVEN** one burnt player in shade by day at Calor 50
- **WHEN** 1 s passes
- **THEN** Calor falls by the ordinary rate and health is unchanged

#### Scenario: The next noon comes sooner
- **GIVEN** one player burnt the day before, at Calor 0 in direct sun at 10:00
- **WHEN** 90 s pass
- **THEN** sunstroke has started, where an unburnt player needs 134 s

### Requirement: A status started again keeps the longer time
When a timed status is started again while it is on, it SHALL keep the longer of the time it has left and the new time. A status's drain of health SHALL last only the seconds its own source gave it, even while the status goes on longer.

#### Scenario: A guao touch on a sun burn
- **GIVEN** one player burnt by the sun with 700 s left
- **WHEN** they touch a guao (a 20 s burn draining 10 health)
- **THEN** the burn still has about 700 s left, and after 30 s they have lost 10 health and lose no more

#### Scenario: The sun on a guao burn
- **GIVEN** one player with the guao's 20 s burn
- **WHEN** the sun burns them as well
- **THEN** the burn has a day left and its drain stops after the guao's 20 s

### Requirement: A burn's time on every peer
The host SHALL write the burn's time left to the player's synced `burn_left_s` whenever the status starts, ends or counts down, and every peer's "Quemao" row SHALL fill its bar to that time over the tuning's `sunburn_s`. A client never sets it.

#### Scenario: The bar empties
- **GIVEN** one offline player burnt by the sun 360 s ago, out of the sun since
- **WHEN** the HUD is drawn
- **THEN** the "Quemao" row shows with its bar half full

#### Scenario: A client sees it
- **GIVEN** a host and a client, the client's player burnt by the sun on the host
- **WHEN** the state reaches the client
- **THEN** the client's "Quemao" row shows with the host's time

### Requirement: A burn is said
When a player's burn starts, every peer SHALL put one of the `burnt` lines of the meter voices (by night one of `burnt_noche`, which name the cure and send nobody to a shade) over that player in the quick-chat bubble (with its cure in the bag, a line that names the cure: "A wound is said"), once per burn, as soon as the player can speak, and on their own screen not while somebody is talking to them (ui-shell "Your own head waits its turn"). The sun burns whoever it strikes in the same moment: a burn of the sun's that came with a sunstroke SHALL be said once the stroke has passed, if it is still there, and by day in the water with one of the `burnt_in_water` lines, which name the cure and send nobody to a shade. A burn that starts with less than half of a sun burn's time is a plant's (the guao, a manchineel's drip): it SHALL be said with one of the `burnt_sap` lines instead, which say that a plant burned them, never name it and never send anybody into the shade. A burn already on, also when a run is taken up again or a friend joins, says nothing more. Feedback only. Alone, the one player says it.

#### Scenario: Solo, said once
- **GIVEN** one offline player
- **WHEN** the sun burns them with a stroke, they cool off in the shade and stay burnt for a minute more
- **THEN** the stroke was said first, and then, once it had passed, one `burnt` line, once

#### Scenario: Solo, told by night
- **GIVEN** one offline player whose burn is told after nightfall
- **WHEN** the line shows
- **THEN** it is one of the three `burnt_noche` lines, and names aloe and no shade

#### Scenario: Solo, a guao at night
- **GIVEN** one offline player with no sábila
- **WHEN** they touch a guao at night
- **THEN** one `burnt_sap` line was shown over them, once, and no `burnt` line

#### Scenario: Solo, a run taken up again with an old burn
- **GIVEN** one offline player whose sun burn has less than half of its time left
- **WHEN** they continue the run
- **THEN** nothing is said of the burn, and a guao touched after it has healed still gets its own line

### Requirement: Mangrove canopy
A mangrove cell SHALL be shade from the sun: heat falls there as in any shade and no sunstroke or sunburn builds. It is not a roof: rain, a squall and the soak reach a player in the roots as in the open. With exactly 1 player, offline, nothing differs.

#### Scenario: Midday in the roots
- **GIVEN** a 1-player run, offline, a player with heat 60 on mangrove at 12:00 in clear weather
- **WHEN** 40 s pass
- **THEN** heat is 30

#### Scenario: Rain still falls in the roots
- **GIVEN** a player on mangrove when a squall starts
- **WHEN** the rain falls on them
- **THEN** they are not under a roof, and they soak as in the open

### Requirement: The fall
`fall` SHALL be a cause of death ("la caída"), with its own death lines, recorded when a cliff fall's harm takes the last of a player's health. The fall's harm is data (`SurvivalTuning.cliff_fall_health`). With exactly 1 player nothing differs.

#### Scenario: A fall that kills names the cliff
- **GIVEN** a player with health 5 on a cliff cell beside deep water
- **WHEN** they walk off the cliff and nobody stands them up before their time runs out
- **THEN** they die, the cause is `fall`, and the death line is one of the fall's

### Requirement: The hurricane's harm
While the hurricane blows, the host SHALL take health from every exposed living player (player-movement "The hurricane's wind" says who is exposed) at the hurricane's harm rate (0.5 a second), with the cause `hurricane` ("el ciclón"), so a player who stays out the whole storm from full health dies of it. The harm stops the moment the player is sheltered and starts again when they leave shelter. A death from it has its own death lines, one-liners and notice. With exactly 1 player, offline, the lone player is harmed by the same rule.

#### Scenario: Solo out in the storm
- **GIVEN** one offline player on open sand with 100 health when the hurricane comes in
- **WHEN** 60 s of storm pass with them in the open
- **THEN** they have 70 health and the cause of the loss is `hurricane`

#### Scenario: In and out of the house
- **GIVEN** one offline player who spends the first 20 s of the storm in the open and the rest in the family's house
- **WHEN** the storm passes
- **THEN** they lost 10 health, all in the first 20 s

### Requirement: The lightning's harm
A bolt that strikes a player (weather-daynight "Stay low") SHALL take the hazard's damage from them at once (20 health), decided by the host, with the cause `lightning` ("el rayo"). A player whom it puts in a last stand dies of it when nothing stands them up, and nobody on the ground is struck. A death from it has its own death lines and its own label on the notice row and the summary. With exactly 1 player, offline, the lone player is struck by the same rule.

#### Scenario: Solo struck
- **GIVEN** one offline player with 100 health standing where a bolt falls
- **WHEN** it falls
- **THEN** they have 80 health and the cause of the loss is `lightning`

#### Scenario: Killed by the bolt
- **GIVEN** one offline player with 15 health standing where a bolt falls
- **WHEN** it falls and their last stand ends
- **THEN** they are dead and the cause is `lightning`, labelled "el rayo"

#### Scenario: Lines of its own
- **WHEN** the death one-liners are read
- **THEN** the cause `lightning` has at least two lines of its own, in Spanish and English

### Requirement: Stung
The STUNG status SHALL last `stung_s` after the latest sting, drain thirst `stung_thirst_factor` times as fast while it lasts, and show "Picao" on the meters panel.

#### Scenario: A sting
- **WHEN** a player is stung
- **THEN** "Picao" shows, thirst drains 1.5 times as fast, and both end 30 s later

#### Scenario: Solo
- **WHEN** one player offline is stung
- **THEN** the same happens

### Requirement: Floats can be read
A change float SHALL show whole, outline included, for the first 60% of its 1.4 s, then fade out, unless something is written over it meanwhile ("Change floats over the body"), and SHALL rise fastest at first and slow down (ease-out).

#### Scenario: Halfway
- **WHEN** a float is halfway through its time
- **THEN** it is fully opaque and has made three quarters of its rise

### Requirement: Poison and burns drain health
While a player is poisoned or burnt by an item (crafting-inventory "Harm from items"), the host SHALL take the effect's health evenly over its time, every tick, so the loss is a drain and not a hit. Like bleeding, it never takes the last point: at 1 health or less it takes nothing, so it never downs or kills and names no cause of death. Starting it again while it is on starts its time again; a cure ends it and its drain at once; when its time is up it ends on its own. A loss of health spread over time, or a meter drain made faster, whose cause is poison (the manchineel, the lionfish's spines) SHALL be the POISON status while it runs: the status and its time start with it, and a cure ends it with everything it was still doing. Unlike a status's own drain it keeps the numbers and the death of its item (the manchineel can kill). A loss or a faster drain with any other cause (rotten food's health, taken over 20 s) is no poison and no cure of poison touches it. Solo the same, offline.

#### Scenario: Poison at low health
- **GIVEN** a solo player, offline, at 5 health
- **WHEN** they are poisoned by canned meat and 40 s pass
- **THEN** they have 1 health and are neither down nor dead

#### Scenario: The guao's burn
- **GIVEN** a solo player at 100 health
- **WHEN** they pick up a guao and 10 s pass
- **THEN** they are burnt and have 95 health; sábila ends the burn

#### Scenario: Solo, the noni ends the manchineel
- **GIVEN** a solo player, offline, at 100 health who ate a manchineel 6 s ago
- **WHEN** they eat a noni
- **THEN** no more health is owed, their thirst drains as before and they are not poisoned

#### Scenario: Solo, the noni and the lionfish
- **GIVEN** a solo player, offline, with every meter full who brushed a lionfish
- **WHEN** they eat a noni
- **THEN** it is not refused: the poison and its thirst end

### Requirement: Speech stays sharp under the sunstroke blur
While the sunstroke blur is on the local player's screen, every speech bubble on screen (a meter voice, a quick-chat phrase, a sign, a loudhailer line), up to eight at once, SHALL be drawn unblurred: the blur leaves the bubble's plate and tail, grown by 1 px, as it is. The crossing's strip and its line row, while they show, are left sharp the same way and come first among the eight. When the blur is off, or a bubble goes, nothing is cut out. Drawing only; with exactly 1 player, offline, the same.

#### Scenario: A solo player reads the meter voice under sunstroke
- **GIVEN** a solo player, offline, with sunstroke, and a meter voice's bubble over them
- **WHEN** the screen is drawn
- **THEN** the screen is blurred except the bubble's plate and tail, which stay sharp

#### Scenario: A solo player reads the squall's call under sunstroke
- **GIVEN** a solo player at sea, offline, with sunstroke, 10 s before a squall
- **WHEN** the screen is drawn
- **THEN** the screen is blurred except the crossing's strip and "¡Amárrate, que ahí viene!", which stay sharp

### Requirement: Every status row has an icon
Each status row in the meters window SHALL show a 7×7 icon beside its word: Insolación's sun and Sangrando's drop from their art files, Mojao's drop, Picao's man o' war, Envenenao's skull and Quemao's flame drawn from pixels in the HUD's outline and the row's own colour. Drawing only; with exactly 1 player, offline, the same.

#### Scenario: Stung, poisoned and burnt
- **GIVEN** a solo player, offline, stung by a man o' war, poisoned by bad food and burnt by the guao
- **WHEN** the meters window is drawn
- **THEN** the Picao, Envenenao and Quemao rows each show their icon in the row's colour

### Requirement: A day in the family's bed
A player SHALL be able to lie down in a bed (`docs/ISLANDS.md` §7, the family house: "a bed (costs a day, restores everything)") by holding interact on it for 1 s, at any hour, while they are alive, on their feet, free and on the island. The host lies them down unless the island's hurricane is warned or blowing (they read "Esa cama, pa' cuando pase el ciclón."; "That bed is for after the hurricane.", which holds while it blows too, when the rest button does lie them down under that roof), a raid is warned or marching or a patrol's squad is out (the night's line), or their thirst is empty (the night's line). Any number of players MAY lie in the same bed. A player in the bed sleeps until they have slept a whole day in it: `day_s` (720) seconds of the island's clock, the same hour the next day. The host counts those seconds, and they add up over the stay when the player gets up and lies down again. While a player lies in a bed, their thirst and hunger SHALL not fall and an empty thirst or hunger SHALL do them no harm; the other meters run as they would, and energy comes back as in a night's sleep (`sleep_energy_per_s`). A player in the bed wakes at once on their own press or intent (the hold that lay them down is no press until the button has come up), on a hit, and with every other sleeper when a raid is warned or a patrol's squad lands. Neither dawn, nor dusk, nor a fire going out, nor an empty meter gets them up. When a player has slept the whole day, the host SHALL get them up and restore them: health to their maximum health, thirst, hunger and energy to full, morale to its ceiling, heat to 0, no sunstroke, no wetness, and no status or course on their body (bleeding, burning, poison, paralysis, slowness, stings, sunburn, visions, soaking, the raw-water sickness and any harm still to come from what they ate or drank); they read "Dormiste un día entero en la cama de la familia. Te levantas de paquete." ("You slept a whole day in the family's bed. You get up good as new."), and the count starts again from 0. The maximum health, the morale ceiling and its luto, keepsakes, promises and items are not changed. A player who gets up before the day is out keeps the energy they slept back and is restored in nothing else yet. A rule that speaks of the party holds for a party of one: a lone player sleeps the day in the bed alone.

#### Scenario: Solo, a day in the bed
- **GIVEN** one offline player on the storm key after the hurricane has passed, with health 40 of 100, thirst 30, hunger 20, energy 10, bleeding and sunburnt
- **WHEN** they hold interact on the family's bed for 1 s and nothing wakes them
- **THEN** they lie in it, and when 720 s of the island's clock have passed they get up with health 100, thirst, hunger and energy full, no bleeding and no sunburn, and read "Dormiste un día entero en la cama de la familia. Te levantas de paquete."

#### Scenario: Cared for through the day
- **GIVEN** one offline player with thirst 5 and hunger 0 lying in the family's bed
- **WHEN** 600 s of the clock pass
- **THEN** their thirst is still 5, their hunger 0, their health has not fallen, and they are still asleep

#### Scenario: Not with the hurricane on top of us
- **GIVEN** one offline player in the family's house while the hurricane is warned
- **WHEN** they hold interact on the bed for 1 s
- **THEN** they stay up and read "Esa cama, pa' cuando pase el ciclón."; the same holds while it blows, and after it has passed the same hold lies them down

#### Scenario: Up before the day is out
- **GIVEN** one offline player who has slept 300 s of the clock in the bed
- **WHEN** they press a button
- **THEN** they get up with their energy full and nothing else restored; lying down again, they get up restored when 420 s more have passed

#### Scenario: Grief is not slept off
- **GIVEN** one offline player whose morale ceiling luto has lowered to 70 and whose maximum health is 90
- **WHEN** they have slept a whole day in the bed
- **THEN** their morale is 70 and their health 90, and the luto and the lower maximum stay

#### Scenario: A raid gets everyone up
- **GIVEN** one offline player asleep in the bed
- **WHEN** the island's raid is warned
- **THEN** they wake at once, read the night's raid line, and cannot lie down again until the raid is over

#### Scenario: The button still down
- **GIVEN** one offline player who holds interact on the bed until they lie down
- **WHEN** they keep holding it, and then let go
- **THEN** they stay in bed, and the next press gets them up

### Requirement: A night at the dominoes table
When a player's *Jugar* use of the dominoes completes on the host (crafting-inventory "Dealing the dominoes"), the host SHALL seat a table round that player (the dealer) or tell the dealer why not, in this order: a game already at the table («Ya hay una partida en la mesa.»), the dealer in the water («En el agua no se juega dominó.»), a raid warned or marching or a patrol squad out («Con eso encima nadie se sienta a jugar.»), the dealer's thirst empty («Con esta sed no hay quien juegue.»), nobody to play with («Pa' jugar dominó hace falta con quién. A solas no se juega.»). A dealer who is not awake or cannot act is told nothing and nothing happens.

Who sits: the dealer, then every other player within 3 tiles of the dealer who can act (alive, on their feet, free, on the island), is awake (not in a siesta, asleep or in a bed), stands still at that moment (no move, run or held interact), is on land and whose thirst is not empty, nearest first, up to four players at the table. When no other player sits, the nearest companion travelling with the party within 3 tiles that is alive, not frightened and not fled takes the seat (the solo alternative: a lone player plays with a companion); with neither, nobody to play with. Every player seated reads «¡A lavar las fichas! La noche es de dominó.»

At the table a player's rest state is `DOMINO`: they stand still where they sat, and they count as asleep for the faster night, at the table's own pace (weather-daynight "The night goes faster while the party sleeps"). They are awake: the table gives no energy. Nobody leaves mid-game: the game SHALL end for the whole table, everyone at it getting up at once, when anyone at it moves, runs, holds interact or presses a key («Alguien se paró de la mesa. Se acabó la partida.»), loses health by a hit (the same line), runs out of thirst (the same line), has no lit fire within `sleep_fire_radius_tiles` (5) («Se apagó la candela y ya no se ven las fichas. Se acabó la partida.»), or when a raid is warned or a patrol squad lands («¡Arriba to' el mundo, que viene algo!»). A companion who took the seat ends it the same way by dying, being frightened, fleeing, leaving the island or standing more than 5 tiles from where the game was dealt (the first line). The host counts the seconds of the night the table plays; a player at it gets none of the night's sleep counted.

When the night phase ends the game ends. If it was played at least `full_night_s` (150 s) of the night, every player at the table gets Ánimo to its ceiling (100, or the luto's ceiling for a player who carries a death) and reads «¡Amaneció jugando dominó! El ánimo por las nubes... y los ojos, por el piso.»; whoever slept before sitting down keeps the energy that sleep gave them. A shorter game gives nothing: «Amaneció con la partida a medias.»

At the dawn after a full game the host SHALL take, within 12 tiles of where the game was dealt, every loose food pick-up (an item with the food tag lying on the ground, all of its stack) and every food stack on an open bundle (a jaba spread open or a cooler with its lid up); a sealed bundle or closed cooler, lying or carried, the raft's locker, racks, pots and everything any player carries are left. Every player on the island reads «Mientras se jugaba, los cangrejos se dieron banquete con to' lo que quedó destapao.» when anything was taken, else «Los cangrejos rondaron la mesa to' la noche, pero no encontraron na' destapao.» A game that broke up, or a shorter game, takes nothing. Every number is data (`domino_tuning.tres`, the rest's tuning).

#### Scenario: Solo, a night with a companion
- **GIVEN** one offline player at 22:00 by a lit fire with Ánimo 40 and energy 30, a companion 2 tiles away, a raw fish lying 6 tiles away and a sealed jaba with food in their bag
- **WHEN** they use *Jugar* with the dominoes in hand and stay at the table until dawn
- **THEN** they sat with the companion, the night ran 6 times faster, at dawn their Ánimo is 100, their energy has not risen, the fish is gone, the jaba is untouched and they read the crabs' line

#### Scenario: Solo, nobody to play with
- **GIVEN** one offline player at night by a lit fire, with no companion
- **WHEN** they use *Jugar*
- **THEN** they stay on their feet and read «Pa' jugar dominó hace falta con quién. A solas no se juega.»

#### Scenario: Nobody leaves mid-game
- **GIVEN** two players at the table at night, the pace 6
- **WHEN** one of them walks off
- **THEN** both are on their feet, both read «Alguien se paró de la mesa. Se acabó la partida.», the pace is 1, and at dawn neither's Ánimo rises and nothing is taken

#### Scenario: The fire dies
- **GIVEN** one offline player at the table with a companion, the only lit fire 1 tile away
- **WHEN** the fire goes out
- **THEN** they are on their feet and read «Se apagó la candela y ya no se ven las fichas. Se acabó la partida.»

#### Scenario: The companion leaves the table
- **GIVEN** one offline player at the table with a companion
- **WHEN** the companion stands 6 tiles from where the game was dealt
- **THEN** the player is on their feet and reads «Alguien se paró de la mesa. Se acabó la partida.»

#### Scenario: A short game
- **GIVEN** one offline player who sat at the table with a companion at 03:00 (90 s of the night left)
- **WHEN** dawn begins
- **THEN** they are on their feet, read «Amaneció con la partida a medias.», their Ánimo has not risen and nothing is taken

#### Scenario: Luto keeps its ceiling
- **GIVEN** one offline player whose Ánimo ceiling is 70 for a death they carry, at the table with a companion for the whole night
- **WHEN** dawn begins
- **THEN** their Ánimo is 70

#### Scenario: No sleep for the table
- **GIVEN** one offline player who slept 150 s of the night by a fire, then got up and sat at the table with a companion for 150 s
- **WHEN** dawn begins
- **THEN** their Ánimo is at its ceiling and their energy is what it was when they sat down

### Requirement: Burying a companion
A living player who can act, on land and not captive, SHALL be able to hold interact at a companion's open grave for 2.5 s to dig a spadeful: one by hand, four with a tool that digs in hand (the shovel-oar), which loses one use. Each spadeful costs the digger 1.5 energy. The work SHALL stay in the ground between holds and add up whoever digs; at 12 the host SHALL lay the body in and close the grave: every living player within 5 tiles of it gains 15 Ánimo (never past their ceiling); a cross with an epitaph from the luto's epitaph pool stands on it with the cross aura, and reading it writes the cross's visit line as any cross does; the closed grave stays as a mound; a body that lay ashore is gone; the run gets the flag `set_piece:the_funeral:<companion id>_enterrado`; and every player on the island reads «<name> ya descansa bajo la arena.». Solo: a lone player digs it all and is the one within 5 tiles.

#### Scenario: Solo, by hand
- **GIVEN** one offline player with 60 energy and morale 40 at Marisol's open grave, nothing in hand
- **WHEN** they hold interact twelve times
- **THEN** the grave is closed, a cross stands on it, their energy is 42, their morale is 55 and they read «Marisol ya descansa bajo la arena.»

#### Scenario: Solo, with the shovel
- **GIVEN** the same player with the shovel-oar in hand
- **WHEN** they hold interact three times
- **THEN** the grave is closed, their energy is 55.5 and the shovel has three uses fewer

#### Scenario: The work stays
- **GIVEN** a grave with 5 spadefuls dug
- **WHEN** the digger walks away and comes back an hour later
- **THEN** it still holds 5, and seven more close it

#### Scenario: Standing by
- **GIVEN** two players 4 tiles from a grave as it closes and a third 7 tiles away
- **WHEN** the twelfth spadeful goes in
- **THEN** the two gain 15 Ánimo and the third does not

#### Scenario: A body ashore goes into its grave
- **GIVEN** Alfredo's body lying on the sand and his grave beside it
- **WHEN** the grave closes
- **THEN** his body is gone from the island

### Requirement: Leaving a companion unburied
An open grave SHALL cost the party 15 Ánimo once, whichever comes first. The gulls come 180 s of the island clock after the body came to the island, never at night (they wait for dawn): every living player on the island loses 15 and reads «Las gaviotas ya dan vueltas sobre <name>.», and they circle over the body until the grave is closed. A route that takes the last living players off the island while the grave is open and the gulls have not come costs every living player of the run 15, and each reads «<name> se quedó sin tumba allá atrás.». A capture that moves the party costs nothing. A grave closed after the gulls came still gives its 15. Solo: the one player carries it the same way.

#### Scenario: Solo, the gulls
- **GIVEN** one offline player with morale 50 and Marisol's body on the shore since 10:00, unburied
- **WHEN** the clock reaches 16:00
- **THEN** their morale is 35, the gulls circle over her and they read «Las gaviotas ya dan vueltas sobre Marisol.»

#### Scenario: Not at night
- **GIVEN** a body that came at 20:00 and is still unburied
- **WHEN** the clock reaches 02:00
- **THEN** no gulls came; at dawn they do

#### Scenario: Solo, sailing away
- **GIVEN** one offline player with morale 50 and an open grave whose gulls have not come
- **WHEN** they launch the raft and leave the island
- **THEN** their morale is 35 and they read «Marisol se quedó sin tumba allá atrás.»

#### Scenario: Once
- **GIVEN** a grave over which the gulls already circle
- **WHEN** the party sails away from it
- **THEN** nobody loses anything more

### Requirement: The waterspout's harm
A swimmer cut where a waterspout comes down in a crossing SHALL lose the same health as on a rock, and the loss SHALL name the fixed cause `waterspout`, labelled "la tromba" (English "the waterspout"), with death lines of its own. It works the same with exactly 1 player, offline.

#### Scenario: A lone swimmer under it
- **GIVEN** a 1-player swim crossing with the swimmer at 10 health in the line of a waterspout
- **WHEN** it passes over them
- **THEN** the swimmer is dead, the cause is `waterspout` and its label is "la tromba"

### Requirement: Waiting for the dark
By dawn, day or dusk, while the island's raft is built, or another way off is ready to leave on (ui-shell "The goal follows another way off"), and a patrol boat would see it launch (the rule of the goal row's "Espera la noche pa' zarpar"), a player SHALL be able to lie down with the rest button on a shaded land cell and wait. In the siesta hours the siesta comes first. Lying there gives `siesta_energy_per_s` (0.4) energy per second, as a siesta does, and takes nothing of its own: thirst, hunger, the weather, the patrols and every other clock run through the same seconds. It needs no teammate: one offline player waits alone. Whoever waits gets up when there is nothing to wait for any more, and is told which: that nobody would see the launch now, or, should what they waited beside be gone at that moment, that nothing is left to leave on; a lone player always reads the first. Outside the hours of siesta, wait and sleep, the refusal says when: before noon how long until the siesta, after it how long until night; and to a player whose energy a meal would do good it adds what does help meanwhile: standing still and food under 25 energy, which is as far as a stop gives, food alone above it. For whoever cannot act it names no hour; at sea it says that nobody sleeps there (ui-shell "Rest at sea says why not"). At siesta time a player under 25 energy who stands in the sun is told that a siesta wants a roof.

#### Scenario: Solo waits out the day
- **GIVEN** one offline player at 08:00 in shade with the raft built and a boat that would see it launch
- **WHEN** they press rest
- **THEN** the pace is 20 until night falls, and then they get up at the ordinary pace and read "Cayó la noche. ¡A zarpar!"

#### Scenario: Solo, tired from the build
- **GIVEN** one offline player with energy 10 waiting for the dark
- **WHEN** 40 s of the day pass
- **THEN** energy is 26

#### Scenario: The sky clears the way
- **GIVEN** one offline player waiting for the dark
- **WHEN** a squall sends the patrol boats to port
- **THEN** they get up and read "Ya no hay quien te vea zarpar. ¡Arriba!"

#### Scenario: Nothing to wait for
- **GIVEN** one offline player at 08:00 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Todavía no: la siesta empieza en 4h."

#### Scenario: Too thirsty to wait
- **GIVEN** one offline player waiting for the dark
- **WHEN** their thirst comes down to 20
- **THEN** they get up, before the thirst costs any health

#### Scenario: Too late for a siesta
- **GIVEN** one offline player at 17:30 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Todavía no: se duerme de noche (en 3h)."

#### Scenario: Solo, with the skiff mended and no raft
- **GIVEN** one offline player at 08:00 in shade, no raft built, the skiff ready to leave on and a boat that would see it launch
- **WHEN** they press rest
- **THEN** they lie down and wait until night, as with the raft

#### Scenario: Solo, worn out at three in the afternoon
- **GIVEN** one offline player at 15:00 with 10 energy
- **WHEN** they press rest
- **THEN** they read "Todavía no: se duerme de noche (en 5h). Mientras, párate a coger aire y come algo."; with 60 energy it ends "Mientras, un bocao da fuerza.", and with 100 it says the hour alone

#### Scenario: What they waited beside is gone
- **GIVEN** a host and a client, one of them lying down until dark beside the raft
- **WHEN** the raft leaves the island with the other
- **THEN** the one who stayed gets up and reads "Ya no queda en qué salir, así que tampoco hay qué esperar. ¡Arriba!", and not that nobody would see them go

### Requirement: The health still to be lost
The Salud bar SHALL draw the last part of its fill hollow, dark between one row of the fill's own colour over it and one under it: the whole points of health that the bleeding, the draining statuses and the losses spread over time on that body will still take if nothing changes. Bleeding and draining statuses stop at 1 health, so they never owe that last point; a loss spread over time can owe the whole bar. The host works the number out and syncs it to every peer. A cure takes its share off at once. With exactly 1 player, offline, the bar shows the same and nothing is sent.

#### Scenario: Solo, a bite
- **GIVEN** one offline player at 100 health who starts bleeding (0.1 a second for 120 s)
- **WHEN** the HUD is drawn
- **THEN** the fill's last 12 points are hollow, and none are once the bleeding ends

#### Scenario: Poison near death
- **GIVEN** one offline player at 10 health with a poison that would take 50
- **WHEN** the HUD is drawn
- **THEN** 9 points are hollow and 1 stays whole

#### Scenario: A client's bar
- **GIVEN** a client poisoned on the host
- **WHEN** the state arrives
- **THEN** the client's Salud bar shows the host's number

### Requirement: A song on tape
A player who uses the keepsake *Casete de son* SHALL start the *son* on the host around themselves, whoever they are: the same song a Músico's 30 Sabor opens, with its listeners, its Ánimo, its call, its sound on every peer and its calm for the dogs. It spends no Sabor, gives no one a meter and draws no pips. It plays once a day for each holder and never over a song the holder already has playing; any other use that day only crackles. The songs above the son stay the Músico's. Solo alternative: with exactly 1 player, offline, the song's Ánimo lands on its holder.

#### Scenario: Solo, a Pescador's son
- **GIVEN** exactly one offline player, a Pescador at Ánimo 40 with the cassette
- **WHEN** they play it and 10 s pass
- **THEN** the son plays and their Ánimo is 42; used again later that day it plays nothing, and the next day it plays

#### Scenario: A client puts it on
- **GIVEN** a host and a client 2 tiles apart, neither a Músico
- **WHEN** the client plays the cassette
- **THEN** both peers hear the son and both players gain its Ánimo

### Requirement: Under a ship's deck
The floor of a ship's rooms (sound plate or rotten) SHALL be shade and a roof: heat falls there as in any shade, no sunstroke or sunburn builds, rain and the hurricane do not reach a player, and a siesta can be taken. A hole where a plate gave way and a flooded room are water. A steel deck open to the sky is not shade. With exactly 1 player, offline, nothing differs.

#### Scenario: Solo, noon in the galley
- **GIVEN** one offline player with heat 60 in the freighter's galley at 12:00 in clear weather
- **WHEN** 40 s pass
- **THEN** heat is 30, and on the shore beside her it would have climbed

#### Scenario: Rain on the ship
- **GIVEN** one offline player, soaked, in the freighter's cabin
- **WHEN** a squall's rain falls
- **THEN** they dry as in any shade

#### Scenario: Siesta aboard
- **GIVEN** one offline player in the galley at 12:40
- **WHEN** they press rest
- **THEN** they lie down for the siesta

### Requirement: Sting and poison time on every peer
The host SHALL keep each player's sting time left, poison time left, and the time the latest dose of poison left when it started, in plain meter properties synced like the other meters, each set to 0 when its status ends. Clients only read them. The time of a manchineel's poison or a lionfish's venom is poison time like any other. A late joiner gets them with the rest of the player's state. With exactly 1 player, offline, the properties are the host's own and nothing is sent.

#### Scenario: A client reads the poison time
- **GIVEN** a host and a client, the client's player poisoned on the host by a 40 s dose 20 s ago
- **WHEN** the client's game reads its own player's poison time and its length
- **THEN** it reads 20 s of 40 s, to within one sync interval

#### Scenario: Solo poison until cured
- **GIVEN** a 1-player run, offline, whose player is poisoned with no time given
- **WHEN** the game reads the poison time
- **THEN** it reads 0, and the poison lasts until cured

#### Scenario: A client eats a manchineel
- **GIVEN** a host and a client whose player eats a manchineel
- **WHEN** the client's HUD and the host's copy of a poisoned teammate are read
- **THEN** "Envenenao" shows with its 60 s on the client's own screen, a teammate's poison is on their body on every screen, and both end when the host lands the noni

### Requirement: The back of the hut's roof is shade
Wherever a building's picture shows a person who stands behind its front as inside it, that ground SHALL be under its roof to them, on every island with a building: no sun heats them and no rain wets them there, they may lie down for a siesta, for the wait for the dark and for the night as on the roof's own cells, it hides them as the hut does, and it shelters them from the hurricane. Solo the same.

#### Scenario: Solo at noon behind the hut
- **GIVEN** one offline player at noon on the row right behind the sandbar's hut
- **WHEN** 5 s pass
- **THEN** their Calor falls

#### Scenario: Two rows behind
- **GIVEN** the same player one row further north, still drawn inside the hut
- **WHEN** 5 s pass
- **THEN** their Calor falls too, and in the siesta's hours the rest button lies them down

#### Scenario: Solo in the hammock while it rains
- **GIVEN** one dry offline player two rows behind the hut's front with a squall over the island
- **WHEN** 5 s pass
- **THEN** their wetness is still 0

#### Scenario: Clear of the picture
- **GIVEN** the same player five tiles to the west, in the open
- **WHEN** 5 s pass at noon
- **THEN** their Calor rises and there is no siesta

#### Scenario: Solo, the family's house in the hurricane
- **GIVEN** one offline player coming to the family's house from the dune behind it with the hurricane blowing
- **WHEN** they reach the first row of ground where they are drawn inside
- **THEN** they are sheltered

### Requirement: Waiting out the hurricane
While the island's hurricane blows, a player on a sheltered land cell (a roof, or a pit the sea has not reached) SHALL be able to lie down with the rest button and wait it out, as "Waiting for the dark" does: the same energy, every clock running. The siesta and the night's sleep come first in their hours. It ends when the storm passes (a siesta does too, a night's sleep goes on), when the sea takes the shelter, at thirst 20, or at a threat, a hit or their own press. One offline player waits alone.

#### Scenario: Solo rides it out
- **GIVEN** one offline player under the family's roof at 11:00 with the hurricane blowing
- **WHEN** they press rest
- **THEN** the pace is 20 until it passes, and then they get up at the ordinary pace with their health as it was

#### Scenario: Out in the wind
- **GIVEN** one offline player on the open dune with the hurricane blowing
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Aquí afuera el viento te lleva: busca un techo o un hueco."

#### Scenario: Still only warned
- **GIVEN** one offline player under the family's roof with the hurricane warned
- **WHEN** they press rest in the morning
- **THEN** they stay on their feet: there is a raft to tie down

#### Scenario: Three o'clock under the storm
- **GIVEN** one offline player in a siesta under a roof with the hurricane blowing
- **WHEN** the clock reaches 15:00
- **THEN** they stay down, now waiting it out

### Requirement: What refuses and what ends a wait
A wait for the dark SHALL be refused, with a line saying why, in the sun, in the water, with thirst at or under `wait_thirst_min` (20), while a raid is warned or marching or a patrol squad is out, and while the hurricane is warned; while it blows, "Waiting out the hurricane" holds. It ends at nightfall, as soon as no boat would see the launch, at thirst 20, on a threat, the hurricane's warning, a hit, or the player's own press or move, and the player reads which, except for their own press.

#### Scenario: Solo is not hurried past the warning
- **GIVEN** one offline player at 08:00 waiting for the dark on the storm cay
- **WHEN** the hurricane is warned
- **THEN** they get up, and a new wait is refused until it blows

### Requirement: What a night's sleep pays is said
The hint to lie down SHALL say how much energy doing it now gives, and how much Salud to whoever is hurt, as every price is written and in whole points rounded down: what is missing, or what the hours left of the night (or of the siesta) have time for, or with no roof overhead what the last fire in reach has left to burn (until it burns low for whoever carries wood for it, who is woken then to feed it; until the rain that falls or is called puts it out), or the ground before the tide comes in over it, or the storm that a siesta waits out, or the Sed, which gets a sleeper up when it is gone and which a siesta takes faster; and nothing when there is none to gain. What it says SHALL be worked out by the rules that the rest itself runs on, all of them at once and in the order they come: the Salud, what the rest and the body's own mending give for as long as the stomach pays, less what a wound or a poison takes in that time; the energy, less what a sunk Ánimo takes while it is sunk, one that sinks in that night's dark or that the fire lifts included; what the background wears away; the songs that play; and the Sed that a sting, a poison, a glass of sea water or a swig of rum still takes. It does not count on being stood up by a medal or a promise. A stomach that is empty, or will be before the rest ends, holds the energy at half and takes Salud: the hint counts both, no further than their Salud lasts, and the energy may then be below 0 ("Salud -20 de hambre"; with a wound that takes more meanwhile, the sum of the two and no "de hambre"). A wound alone is not said: it goes on as it would on their feet, and the bar marks it. Where nobody else is near it SHALL also say the Ánimo that the hours with no fire will take ("Ánimo -25 a oscuras"): under a roof with none, the whole night left; with one that dies before dawn, the hours after it. The host tells every client the tens of seconds of wood each fire has left, rounded down, so a client's number is what the host's own would be or a few points under it, never over; a stomach that may empty in the ten seconds a client does not know counts as empty there; how fast a wound goes a client takes from what it still owes in all, at its worst; a glass of sea water or a swig of rum, which only the host knows, a client does not count, and to a player whom what is already on them will put down it offers no number; with less than ten seconds left it offers none. The wait for the dark promises no number, since nobody knows when the sky will clear; that it gives strength is said only to whoever would have more by nightfall. Insects are not in the numbers, since a cloud drifts on: they are said over closed eyes. Over closed eyes the energy bar shows it filling (ui-shell "Eyes closed"); once the energy of a sleeper or a siesta has nothing left to gain one line says so, and that the Salud still rises when it does. A hurt sleeper too hungry for the rest to heal reads that, and one with an empty stomach that hunger is eating their Salud and to get up and eat; one asleep, or waiting, inside a cloud of mosquitoes or sand flies reads that the insects are feasting on them, and to light a fire or lie down elsewhere. In co-op these lines follow the party's count, in two rows where one is too narrow, and are read the same with an eye open while a friend is still up. In a bed that cares for its sleeper none is said. The line does not send them off: health and the night go on. Dawn says how many hours were slept when it was less than a whole night's sleep, or that it was hardly any when it was less than one. Hours in that line are the game's (30 s each) and round down; each peer SHALL know its own player's: the host tells it when the player lies down, gets up or joins, and the clock adds the rest. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, what lying down gives
- **GIVEN** one offline player with energy 40 by a lit fire at nightfall
- **WHEN** they stand there
- **THEN** the hint reads "[R] Acostarte a dormir (Energía +60)"; with one hour of night left it reads "(Energía +21)", with 70 health "(Energía +60, Salud +30)", and with energy 100 only "[R] Acostarte a dormir"

#### Scenario: Solo, to bed with an empty stomach
- **GIVEN** one offline player with energy 40 and hunger 10 by a fire that lasts the night, at nightfall
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +10, Salud -20 de hambre)", and dawn finds them with 50 energy and 20 Salud less

#### Scenario: Solo, a stomach that the background empties sooner
- **GIVEN** one offline Maestro with energy 40 and hunger 16 by a fire that lasts the night, at nightfall
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +10, Salud -6 de hambre)", and that is what dawn finds; anybody else with hunger 16 reads "(Energía +60)"

#### Scenario: Solo, a dying fire
- **GIVEN** one offline player with energy 0 at midnight, with no roof and a fire that has 30 s left
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +21)", and they wake with 21 as the fire goes out

#### Scenario: Two friends by the same fire
- **GIVEN** a host and a client with energy 0 at night, by a fire with 70 s of wood left
- **WHEN** both read the hint
- **THEN** both read "[R] Acostarte a dormir (Energía +49)"

#### Scenario: Solo, thirsty at nightfall
- **GIVEN** one offline player with 5 energy and 4 Sed by a fire that lasts the night
- **WHEN** they read the hint and lie down
- **THEN** it names the energy of the time that Sed lasts, and they get up with it

#### Scenario: Solo, nothing left to gain
- **GIVEN** one offline player asleep by a fire
- **WHEN** their energy reaches 100
- **THEN** the screen says "Pilas cargadas: energía completa" and they sleep on; with Salud still coming back it says "Pilas cargadas. La Salud sigue subiendo"

#### Scenario: Solo, asleep and hungry
- **GIVEN** one offline player asleep with 60 health and hunger 20
- **WHEN** they read the screen
- **THEN** the Salud bar stands still and the line says "Con esta hambre la Salud no sube"; at hunger 0 it falls and says "El hambre te 'tá comiendo la Salud: levántate y come"

#### Scenario: Solo, a bed in the dark
- **GIVEN** one offline player with energy 40 under the hut's roof at nightfall with no fire
- **WHEN** they stand there
- **THEN** the hint reads "[R] Acostarte a dormir (Energía +60, Ánimo -25 a oscuras)"; with a fire near that lasts until dawn it names no Ánimo

#### Scenario: Solo, asleep among mosquitoes
- **GIVEN** one offline player lying in the shade at dusk to wait for the dark, with the raft built, inside a cloud of mosquitoes and with no fire
- **WHEN** they read the screen
- **THEN** the energy's arrow points the way the number goes, and a line says that the insects are feasting on them

#### Scenario: Short of a full night
- **GIVEN** one offline player who has slept 70 s of the night
- **WHEN** dawn begins
- **THEN** they read "Amaneció. Dormiste 2 h: algo es algo."

#### Scenario: A client's own count
- **GIVEN** a host and one client asleep by a fire
- **WHEN** the client's player gets up
- **THEN** the client knows the same seconds slept as the host counted

### Requirement: A wound is said
When bleeding, a sting, poison or sunstroke starts on a player, every peer SHALL put a line over that player that says it with what cures it and how else it passes, once an island for each, as soon as the player can speak and if it is still on. When the player carries an item that cures it, the line SHALL name that item instead, each time one starts, unless it is a plant the party has not identified, or on a crossing, where nothing in the bag can be used: there no line names a cure. Two that start together are said one after the other, the worst first. Feedback only: no harm, time or cure depends on it. Alone, the one player says it.

#### Scenario: Solo, bleeding with nothing for it
- **GIVEN** one offline player with an empty bag
- **WHEN** they start to bleed, stop, and bleed again on the same island
- **THEN** a line that names aloe and says the bleeding dries up on its own was shown once

#### Scenario: Solo, the cure in the bag
- **GIVEN** one offline player carrying aloe
- **WHEN** they start to bleed, on two occasions
- **THEN** each time a line says that they carry aloe

#### Scenario: Solo, bleeding on a crossing
- **GIVEN** one offline player on a crossing, carrying aloe
- **WHEN** they start to bleed
- **THEN** a line says so, that nothing out there stops it, and that it dries up on its own; in the water it says to get out of it

#### Scenario: Aloe does nothing for poison
- **GIVEN** one offline player carrying aloe and no noni
- **WHEN** they are poisoned
- **THEN** the line names noni, and not the aloe they carry

#### Scenario: An unnamed fruit is not given away
- **GIVEN** a player carrying a noni the party has not identified
- **WHEN** they are poisoned
- **THEN** no line says that they carry noni

### Requirement: The medal says it raised you
When a keepsake's free revive stands a player up at zero health, that player's own screen SHALL say on the notice row, with a sound, that the medal raised them and will not again this run. The host tells a client it happened to, and nobody else is told. With exactly 1 player, offline, it SHALL be the same and nothing is sent.

#### Scenario: Solo
- **WHEN** a lone player carrying the Caridad medal would go down
- **THEN** they stand with the revive's health and the notice says the medal raised them and will not again this run

#### Scenario: A client's player
- **WHEN** the medal raises a client's player on the host
- **THEN** that client's screen says it and the host's does not

### Requirement: Food turns into health
A living player's health SHALL come back for the food in them, on the host. **On their feet:** ashore and out of the water, with hunger and thirst both at or above 50 (`mend_hunger_at`, `mend_thirst_at`) and nothing on their body still taking health (bleeding, a poison, a burn's drain, a loss spread over time) and not out in the hurricane, they SHALL gain 0.1 health a second (`mend_health_per_s`), whatever they are doing. **Lying down:** in a siesta or asleep at night they SHALL gain 0.2 health a second more (`rest_tuning.tres` `heal_health_per_s`), thirsty or not, while their hunger is above 20 (`heal_hunger_min`). Each point of health gained either way SHALL cost 0.25 hunger (`heal_hunger_per_point`) on top of the ordinary drain, and healing SHALL never take hunger below 20 while resting. Neither gives anything past the player's maximum health, and at full health neither costs anything. Nothing comes back at sea, in the water, or to a player who is down, in a last stand or dead; waiting for the dark ("Waiting for the dark") adds nothing of its own, and a day in the family's bed keeps its own rule. Every number is data. No teammate is needed: the same holds for one offline player.

#### Scenario: Solo, well fed
- **GIVEN** one offline player ashore at 40 health with hunger and thirst full
- **WHEN** 60 s pass
- **THEN** health is 46

#### Scenario: Solo, thirsty
- **GIVEN** one offline player ashore at 40 health with hunger full and thirst at 45
- **WHEN** 60 s pass
- **THEN** health is still 40

#### Scenario: Solo, bleeding
- **GIVEN** one offline player ashore at 40 health, fed and watered, who bleeds
- **WHEN** 10 s pass, the bleeding is stopped and 10 more pass
- **THEN** health was 39 when it stopped and is 40 at the end

#### Scenario: Solo, half a night by the fire
- **GIVEN** one offline player at 30 health and thirst 45 asleep by a lit fire
- **WHEN** 150 s of the night pass
- **THEN** health is 60, and the sleep has cost them 7.5 hunger more than lying awake

#### Scenario: Solo, an empty stomach
- **GIVEN** one offline player at 40 health and hunger 20
- **WHEN** they sleep by a lit fire for 60 s
- **THEN** health is still 40

#### Scenario: Solo, back in shape before the next night
- **GIVEN** one offline player at 30 health with hunger 60 at noon in the shade
- **WHEN** they take a siesta to three o'clock, eat one cooked fish and sleep half the night by a fire
- **THEN** health is 85 or more and they are not hungry

### Requirement: Nobody left standing
A downed player SHALL be able to use a reviving cup of their own on themself, as in a solo last stand, while no other player of the run could come to them: every other one is dead, downed too, a captive, disconnected or off the island. The host decides it when the use arrives. Their downed seconds, what they may use (only what revives) and what it gives (30 health, and what the cup gives) are unchanged, and while a teammate stands their own cup is refused as before. A player alone in the run has the last stand instead, with the same way up.

#### Scenario: The whole party on the ground
- **GIVEN** two players downed on an island, one with a rain cup
- **WHEN** that one uses the cup on themself
- **THEN** they stand at 30 health and can help the other

#### Scenario: A friend still stands
- **GIVEN** a downed player with a rain cup and a teammate standing far away
- **WHEN** the downed player tries to use the cup
- **THEN** it is refused and the cup stays

#### Scenario: The friend was taken
- **GIVEN** a downed player with a rain cup whose only teammate is a captive
- **WHEN** they use it on themself
- **THEN** they stand at 30 health

#### Scenario: Alone
- **GIVEN** a solo player, offline, in a last stand with a rain cup
- **WHEN** they use it on themself
- **THEN** they stand at 30 health, as before

### Requirement: No sun under a closed sky
While the weather lets no direct sun through (its `direct_sun` is false: the squall, the fog, the hurricane), no player SHALL count as in direct sun, on land or on a deck at sea: Calor falls as in the shade, thirst drains at its resting rate, no sunburn starts or is held at full, and wet clothes do not dry by the sun. The warning before a squall is still a clear sky, and the norte's grey sky changes no meter. With exactly 1 player, offline, the same holds.

#### Scenario: Solo at noon in a squall
- **GIVEN** one offline player on an open beach at noon with Calor 90
- **WHEN** a squall blows for 20 s
- **THEN** their Calor is lower than 90, they have neither sunstroke nor sunburn, and their thirst fell at the resting rate

#### Scenario: Solo when the sun comes back
- **GIVEN** the same player
- **WHEN** the squall gives way to the trade wind
- **THEN** their Calor rises again

### Requirement: Floats of two bodies side by side
When the lines born over one body would be drawn on those over another, they SHALL be written higher, all together, so that every line has a row of its own (9 px), and stay there. When two bodies come together with lines over both, the lines of the later of the two in the session's order SHALL fade where they would be drawn on the other's. Lines that do not touch do not change. With exactly 1 player nothing changes.

#### Scenario: A wave over two riders
- **GIVEN** two players 12 px apart
- **WHEN** both lose 9 energy at once
- **THEN** both "-9 Energía" can be read, one row over the other, until they fade

#### Scenario: Alone
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** a line floats over them
- **THEN** it rises from right over their head

### Requirement: The inside of a building is data
The ground inside a building SHALL come from data and never from its art: a house covers four rows behind its roof and, where that roof is three cells wide, a cell past each side of the first three rows; a building of another size names its cells. To everything but a player's sun, rain, rest, cover and shelter it SHALL be open ground: nothing is placed, spawned, grown or painted by it. Every peer reads the same ground from the island's text. Solo the same.

#### Scenario: What is drawn is what counts
- **GIVEN** each building as the game stands it on its island, for one player
- **WHEN** a grown person is stood on each cell of ground round it, at high tide and at low, and its picture covers half of them or more
- **THEN** that cell is under its roof, and no cell is where it covers less than a quarter of them

#### Scenario: Solo beside the hut
- **GIVEN** one offline player at noon on the cell beside the sandbar's hut
- **WHEN** 5 s pass
- **THEN** their Calor rises

#### Scenario: The island does not move
- **GIVEN** an island with a building, built with this ground and without it
- **WHEN** its pick-ups, scenery, strangers' places, hideouts, tide band, plants and painted ground are compared
- **THEN** they are the same

### Requirement: Water is never inside
Ground inside a building that the low tide dries SHALL be under its roof while it is dry, and ground that the tide or the hurricane's surge covers SHALL NOT be. A siesta, a wait or a night's sleep on the ground ends when the sea covers the cell the player lies on, and they read why. Solo the same.

#### Scenario: Solo at noon on the floor of the kiosk
- **GIVEN** one offline player at noon in a rental kiosk whose back stands in the sea at high tide
- **WHEN** they stand on the beach the low tide left inside it
- **THEN** their Calor falls, the rain does not wet them and the rest button lies them down

#### Scenario: Solo, the tide comes in
- **GIVEN** one offline player waiting for the dark on the beach under a kiosk's roof
- **WHEN** the tide comes in over it
- **THEN** they get up and read "En el agua no se duerme."

#### Scenario: Solo, the surge in the back room
- **GIVEN** one offline player waiting out the hurricane in the back of the family's house
- **WHEN** the surge covers their cell
- **THEN** they get up, and the nearest shelter is a room still dry

### Requirement: No wait for the dark with a hurricane on its way
While the island's hurricane is warned and does not blow yet, the wait for the dark SHALL be refused, and a wait under way SHALL end, with a line of its own: "Con el ciclón en camino nadie se echa a esperar la noche." ("Nobody lies around waiting for dark with a hurricane on the way."). The siesta, the night's sleep and, once it blows, waiting it out under a roof stay as they are. With exactly 1 player, offline, the same.

#### Scenario: Solo, the warning comes
- **GIVEN** one offline player waiting for the dark in shade
- **WHEN** the island's hurricane is warned
- **THEN** they are on their feet and read "Con el ciclón en camino nadie se echa a esperar la noche."

### Requirement: Who sleeps in the family's bed is seen
While players lie in the storm key family's bed, the bed on the island and the one on the sleep screen SHALL show their own heads, asleep, under the blanket and inside the net: one to four, each in their own look. A player who sleeps elsewhere is not shown in it. It is drawing only.

#### Scenario: Solo, a woman sleeps in it
- **GIVEN** exactly one offline player, a woman
- **WHEN** she lies down in the family's bed
- **THEN** the head on the pillow has her hair and her skin

#### Scenario: Two in one bed
- **GIVEN** two players
- **WHEN** both lie in it
- **THEN** two heads are seen

### Requirement: Nothing left to wait for
A player downed ashore whom no other player of the run could come to ("Nobody left standing"), with nothing of their own that would stand them up, SHALL be able to end their wait by holding interact for the data's `let_go_hold_s` (1.5 s), and the hint row SHALL say so; with a promise still owed it SHALL say that the promise gets them up ("Mantén [E] y la promesa te levanta", "Hold [E] and the promise gets you up"), and it does. The button SHALL have come up since they fell. It is a real hold with "Un toque en vez de mantener la tecla" too: a tap never ends anybody's wait. On a phone the button it names SHALL be bright. On a crossing, or held on the next shore, nobody is offered it. The host checks both conditions when it is asked, and the seconds run out as if they had passed; the other players' seconds stay as they are. With exactly 1 player there is no such wait: they get the solo last stand, whose 12 s the button does not shorten.

#### Scenario: Two on the ground with nothing to drink
- **GIVEN** two players downed on an island with no reviving cup
- **WHEN** one lets go of interact and holds it for 1.5 s
- **THEN** that one's wait is over and the other's goes on

#### Scenario: Somebody may still come
- **GIVEN** a downed player whose teammate stands
- **WHEN** they hold interact
- **THEN** nothing changes

#### Scenario: Solo
- **GIVEN** exactly one player, offline, in a last stand with 12 s left
- **WHEN** they hold interact for 3 s
- **THEN** the hold takes nothing from their seconds

#### Scenario: On the raft
- **GIVEN** two players on a crossing, one of them down with no drink
- **THEN** the hint row is empty and holding interact does nothing: the shore ends that wait

#### Scenario: A promise still owed
- **GIVEN** two players downed ashore with no drink, one of them owed the Virgencita's promise
- **WHEN** that one holds interact for 1.5 s
- **THEN** the row had said that the promise gets them up, and they stand

### Requirement: A companion in trouble wakes the sleepers
While every living player on the island rests with their eyes closed (a siesta, a wait, the night's sleep or the family's bed; not at the dominoes table), the host SHALL look after the companions on that island. It SHALL wake every sleeper, and each SHALL read a line with the companion's name, when a companion:

- has thirst 0, so its health is going: "%s te sacude: ni una gota en el pomo. Sin agua no llega a mañana.";
- has thirst 0 or hunger 0 and its health at or under the line at which its badge says "'Tá mal": "¡%s 'tá en las últimas! Agua o comida, y que sea ya.";
- dies: "%s no despertó. Ya le debe 'tar haciendo el cuento entero a San Pedro."

Each SHALL be told once: whoever lies down again sleeps on until it gets worse, and lying down is never refused for it. A trouble that ends is told again if it comes back. While any player on the island is up nobody is woken for it, and a death that somebody was awake for wakes nobody later: whoever slept reads it on the notice row once they are up (ui-shell "A companion's death is told"). With several companions in trouble at once the worst off is named. The host decides and tells each client which companion it was. A companion's drains and what they cost do not change. The rule is the same with exactly one player, offline.

#### Scenario: Solo, she runs dry
- **GIVEN** one offline player asleep by a fire, and El Chino beside them with thirst 1 and an empty flask
- **WHEN** his thirst reaches 0
- **THEN** the player wakes with his health still whole and reads "El Chino te sacude: ni una gota en el pomo. Sin agua no llega a mañana."

#### Scenario: Solo, back to sleep knowing it
- **GIVEN** that player, who lies down again with no water to give
- **WHEN** 20 s of the night pass
- **THEN** they sleep on; they are woken again when his health falls to 40, and once more if he dies

#### Scenario: Solo, awake
- **GIVEN** one offline player on their feet while a companion runs dry and dies
- **WHEN** they lie down afterwards
- **THEN** they read no line about it and sleep on: the badge had told them

#### Scenario: Solo, only hungry
- **GIVEN** one offline player asleep and a companion with hunger 0, thirst 50 and full health
- **WHEN** 20 s pass
- **THEN** nobody is woken

#### Scenario: Two players
- **GIVEN** a host and a client, both asleep, and Marisol with nothing left to drink
- **WHEN** her thirst reaches 0
- **THEN** both wake, and both read her name

### Requirement: Shade with no roof
A place whose data says that what shades its cells is open to the sky SHALL be shade and no roof to a player: whoever stands there is out of the sun and out of a patrol's sight, and may lie down to sleep there when no hurricane blows, but gets wet in the rain and is not sheltered from the hurricane or from lightning. Where another rule shelters or keeps dry whoever stands on a roofed cell, these cells are not one. The beached almendrón is one. What is placed, laid or dressed by the roofs of an island SHALL read those cells as before, so no island changes. The same with exactly 1 player, offline.

#### Scenario: Solo, by the beached car
- **GIVEN** exactly one offline player at the half-built hotel, standing by the beached almendrón
- **WHEN** the sun is up, then the rain falls, then the hurricane blows
- **THEN** they are out of the sun, then they get wet, then the wind pushes and harms them

#### Scenario: Solo, in the rental shack
- **GIVEN** the same player under the rental shack's roof
- **WHEN** the rain falls and the hurricane blows
- **THEN** they are dry and sheltered

### Requirement: What goes on beside a sleeper is in the offer
What the hint to lie down says ("What a night's sleep pays is said") SHALL count the tide that comes back into a cave's low-tide chamber as it counts the one that comes over the beach, less the energy that the chamber's flood takes from whoever it catches. It SHALL count the work that goes on by itself beside whoever lies down: a craft at a bench, and a build that asks for no holding, each for the seconds it still takes them alone, with the hunger of working and whatever its recipe costs. A build with stages stops as its builder lies down and is not counted. A fire that is not lit yet is not promised: the offer counts the ones that burn. A client counts the same from what it is sent. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, on the chamber's dry rock
- **GIVEN** one offline player with no energy on the rock of a cave's low-tide chamber, by a fire that lasts the night, seventy seconds before the tide turns
- **WHEN** they read the hint and lie down
- **THEN** it reads "[R] Acostarte a dormir (Energía +37)" and not "(Energía +100)": seventy seconds of sleep give 49 and the flood takes 12
- **AND** that is what they get up with

#### Scenario: Solo, a Fogata goes on being built
- **GIVEN** one offline player whose hunger would just last until dawn, by a fire that lasts the night, with a second Fogata just begun in reach and everything in it
- **WHEN** they read the hint and lie down
- **THEN** it counts the hunger of building it, and what it says is what dawn finds

### Requirement: Heat under a grey sky, and with a wound
The heat and burn sets of "Spoken meter lines" SHALL have words of their own (at least one each, a set named with `_nublao`) for while a norte's clouds cover the sky: they say that the heat goes on although no sun is seen. While the player bleeds, the heat sets' `_bleeding` words SHALL be said in place of any other on an island: they name shade, and never send anybody into the water. On an island where no cell gives shade both SHALL have words of their own (`_nublao_no_shade`, `_bleeding_no_shade`) that send nobody to a roof or to shade: under the grey sky they name the water, and while the player bleeds they name the cut first, and the water only for after it is closed. A speaker with their own set of lines keeps it. A player in the water or on a crossing keeps the words of those places, but for the first Calor step on a crossing, which has its own for that sky (ui-shell "Heat at sea under a grey sky"). One whom the guard holds has only the words of ui-shell "Heat in the guard's hands". Words only: the meters are the same. Solo the same.

#### Scenario: Solo, hot under a norte
- **GIVEN** exactly one player, offline, on a reef under a norte's clouds
- **WHEN** their Calor passes 50
- **THEN** what they say calls the sky grey and names a roof or the water

#### Scenario: Solo, hot and bleeding
- **GIVEN** exactly one player, offline, who bleeds in the sun
- **WHEN** their Calor passes 50
- **THEN** what they say sends them to the shade and not to the water

### Requirement: Nobody lies down in the hurricane's wind
While the hurricane blows, nobody SHALL lie down on a cell that does not shelter from it, by a lit fire or by the beached almendrón either, by day or by night: the rest is refused with the line that says the wind will take them, also where the sea has come in. A cell whose cover the surge will take SHALL not be refused while it is dry, but no hint SHALL offer to lie down there, since the goal sends them on. Whoever lies there as the cell stops sheltering SHALL be woken with that line; whoever the surge reaches under a roof that still shelters SHALL be woken with the line about sleeping in the water, which sends nobody out. The same with exactly 1 player, offline.

#### Scenario: Solo, by the car in the storm
- **GIVEN** one offline player by the beached almendrón while the hurricane blows, at siesta time and then at night
- **WHEN** they would lie down
- **THEN** no hint offers it, and the refusal reads "Aquí afuera el viento te lleva: busca un techo o un hueco."; on a night with no storm they sleep there

#### Scenario: Solo, the sea comes in under the roof
- **GIVEN** one offline player lying under the rental shack's roof while the hurricane blows
- **WHEN** the surge reaches their cell
- **THEN** they are awake with "En el agua no se duerme.", and the goal reads "Aguanta aquí a que pase"

#### Scenario: Solo, a pit on the beach
- **GIVEN** one offline player in a pit that the surge will fill, a second into the storm
- **WHEN** the HUD is drawn, and later the sea fills the pit
- **THEN** the goal leads to a roof and no hint offers to lie down; if they had lain down there anyway, they are woken with the wind's line, and asking again there gives the same one

### Requirement: The hour a bed lets go
The line a player reads while they lie in a bed SHALL name the hour at which the bed lets them go, and SHALL say that it is tomorrow's ("Te levantas mañana a las 22:30" / "You get up tomorrow at 22:30") until midnight. Once midnight has passed it SHALL say the hour alone. In co-op it is read once everybody on the island lies down (ui-shell "Eyes close together"). Each player's own screen works it out; the same with exactly 1 player, offline.

#### Scenario: Solo, to bed late at night
- **GIVEN** one offline player who lay down in the family's bed at 22:30
- **WHEN** the clock reads 22:57
- **THEN** the line says they get up tomorrow at 22:30

#### Scenario: Solo, after midnight in the same bed
- **GIVEN** that player still asleep
- **WHEN** midnight has passed
- **THEN** the line says they get up at 22:30

#### Scenario: Solo, to bed before dawn
- **GIVEN** one offline player who lay down in the family's bed at 05:30
- **WHEN** the clock reads 06:05
- **THEN** the line says they get up tomorrow at 05:30

### Requirement: Company aboard
On a crossing, whoever rides the player's own vessel and is no player, a companion or a man pulled out of the water, SHALL keep that player company as a teammate does: the company aura, measured from the middle of the deck and counted once however many ride. So the night takes no Ánimo for being alone, and no word beside Ánimo says that the player is. The same on every peer, and with exactly 1 player, offline.

#### Scenario: Solo, at night with Papo aboard
- **GIVEN** one offline player on a raft at night, with Papo aboard
- **WHEN** their Ánimo is reckoned
- **THEN** it does not fall for being alone, and rises as it does beside a friend

#### Scenario: Solo, with nobody aboard
- **GIVEN** one offline player on a raft at night, with nobody else
- **WHEN** their Ánimo is reckoned
- **THEN** it falls as on any night alone, and the word says so

#### Scenario: Somebody else's companion
- **GIVEN** a companion who boarded another crossing with another player
- **WHEN** this player's Ánimo is reckoned
- **THEN** that companion keeps them no company

#### Scenario: Solo, with Papo's flask empty
- **GIVEN** one offline player on a raft with Papo, whose flask is empty and ashore would sink their Ánimo
- **WHEN** their Ánimo is reckoned
- **THEN** he is only company, because his needs wait at sea

### Requirement: A grave says whose it is
The prompt of a companion's open grave SHALL name whose it is, in the language of the peer that reads it ("Cavar la tumba de Marisol", "la tumba del Viejo Tomás"), for any party size. The same with exactly 1 player, offline.

#### Scenario: Solo, at the grave
- **GIVEN** one offline player at the open grave of Marisol
- **WHEN** the prompt shows
- **THEN** it reads "[E] Cavar la tumba de Marisol"
