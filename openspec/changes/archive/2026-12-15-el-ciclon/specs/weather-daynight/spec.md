## MODIFIED Requirements

### Requirement: Weather states
The manager SHALL hold one of: calm (scorching), trade-wind, squall, fog, hurricane. Transitions other than the squall are rolled per phase with chain-based weights; the squall comes from the squall pressure (see "Squall pressure"); a squall is announced 60 s early by a dark horizon line; the hurricane is never rolled and comes only on the storm key, warned from the party's landing (see "Hurricane boss").

When a phase begins and no weather is warned or still running its duration, the host picks the next weather among the `WeatherData` states whose trigger is the phase roll and that are allowed in that phase, by their weight for the chain family of the island the run is on (el-alisio): a state that lists chain families rolls only on those, and its family weight, where its data names the family, replaces its roll weight. With no island known (no run, or a client) every state rolls at its roll weight and a state limited to chain families does not roll. A state whose trigger is the pressure is never picked. Calm and the trade wind are in the phase roll. A squall, however it began, is warned at once (`weather_warned`, the horizon line shows), starts 60 s later, lasts 2 real minutes and is followed by the trade wind for 180 s and then calm (tarp-sail); no roll happens while a weather is warned or running, a squall or the hurricane included. `weather_changed` is emitted on every change; what a squall does to fires, rafts, patrols and morale belongs to the capabilities that listen for it. Weather works the same with exactly 1 player.

#### Scenario: Squall warning
- **GIVEN** the squall pressure breaks
- **WHEN** it is 60 s before the squall starts
- **THEN** a dark horizon line appears

#### Scenario: Squall runs its course
- **GIVEN** a squall warned
- **WHEN** 60 s pass, and then 120 s more
- **THEN** the weather turns to squall after the 60 s and to the trade wind after the 120 s, `weather_changed` firing each time, and the horizon line is gone once the squall starts

#### Scenario: No roll during a squall
- **GIVEN** a squall that is warned or running
- **WHEN** a new phase begins
- **THEN** no weather is rolled and no second squall is warned

#### Scenario: The squall is not in the phase roll
- **GIVEN** the shipped calm and squall
- **WHEN** 40 phases begin in calm weather with the pressure standing still
- **THEN** no squall is warned

#### Scenario: The roll leans by chain
- **GIVEN** the shipped weather
- **WHEN** the day phase's roll is weighed on a reef, on the coast cay, on the first sandbar and with no island known
- **THEN** the trade wind's chance is 1 in 4 on the reef, 0.25 in 3.25 on the coast cay, and none on the sandbar or with no island; on the dawn, dusk and night rolls it is none everywhere

#### Scenario: No roll during the hurricane
- **GIVEN** the hurricane warned on the storm key, and later blowing
- **WHEN** a new phase begins in each case
- **THEN** no weather is rolled and no squall is warned

### Requirement: Squall pressure
The host SHALL keep a hidden squall pressure for the run. It starts at 0 when a run starts and does not rise for the data's grace time (240 s). After that it rises every second in which no weather is warned and no storm is falling (a squall, or the hurricane on the storm key), by the data's rise for the number of islands reached (0.14 a second on the first island up to 0.24 on the sixth and after). When it reaches its goal, a value between the data's two bounds (80 and 120) picked from the run seed and the squall's number, the squall is warned exactly as a rolled weather would be. When a storm starts (a squall, whatever began it, or the hurricane), the pressure returns to 0 and does not rise for the data's rest time (180 s) of open sky after the storm. So a run always gets a squall, never one at its start and never two in a row, and two runs with the same seed and the same journey get their squalls at the same times. A new run resets it. While weather rolls are off (`rolls_enabled` false: a client, or a test that freezes the weather) the pressure does not move. With exactly 1 player, offline, the pressure runs the same on the one sky; no rule here needs a teammate.

#### Scenario: Solo always gets a squall, never at the start
- **GIVEN** one offline player starting a run on the first island, for each of several run seeds
- **WHEN** the sky runs for the grace time plus the time the largest goal takes plus the warning
- **THEN** exactly one squall has started, and it was not warned before the grace time plus the time the smallest goal takes

#### Scenario: Never two in a row
- **GIVEN** a run on its last island, where pressure rises fastest
- **WHEN** 100 minutes pass
- **THEN** several squalls have come, and each was warned no sooner after the last one ended than the rest time plus the time the smallest goal takes

#### Scenario: A squall from elsewhere rests the pressure
- **GIVEN** a pressure near its goal
- **WHEN** a squall is started by something else
- **THEN** the pressure is 0, and nothing is warned during that squall or the rest time after it

#### Scenario: Same seed, same squalls
- **GIVEN** two runs with the same seed and a third with another
- **WHEN** each sky runs for the same time in the same steps
- **THEN** the first two warn their squalls at the same seconds and the third at others

#### Scenario: Later islands sooner
- **GIVEN** the same seed with 1 island reached and with 6
- **WHEN** each sky runs from the start
- **THEN** the first squall is warned earlier with 6

#### Scenario: Frozen weather
- **GIVEN** a sky with weather rolls off
- **WHEN** over an hour passes
- **THEN** the pressure is still 0, nothing was forecast or warned and the weather is calm

#### Scenario: The hurricane rests the pressure
- **GIVEN** a pressure near its goal when the hurricane is warned on the storm key
- **WHEN** the hurricane is warned, blows and passes
- **THEN** no squall is warned before the hurricane has passed and the rest time after it has gone by, and the pressure is 0 when the hurricane starts

### Requirement: Hurricane boss
On the storm key (`storm_family`) the hurricane SHALL be the island's boss, a scripted storm run by the host on the one sky, the same for 1 to 4 players. When the party lands, the host warns the hurricane (`huracan`): it comes in after its warning (150 s), blows for its duration (240 s) and is followed by the trade wind (180 s), then calm. Every peer reads the warning and the storm from the synced weather (the weather sync carries the warning and the time left), so a client and a joiner, even one who joins mid-storm, see the same storm. The hurricane is never rolled and never comes on another island. While it is warned or blowing no other weather starts.

While it blows:
- **The dark.** The island is as dark as night under the storm's tint, whatever the clock says; the fire's pool and a player's own sight still light it.
- **The wind** pushes every exposed player downwind (player-movement "The hurricane's wind").
- **The harm.** Every exposed player loses health (survival-meters "The hurricane's harm").
- **The surge.** The sea climbs the island's land by rings, a ring being the land cells at the same Chebyshev distance from the island's built water: ring 1 at 40 s, ring 2 at 80 s and ring 3 at 120 s into the storm ("water rises 3 tiles over 2 minutes"), and goes back down, ring 3 at 180 s, ring 2 at 210 s and ring 1 at 240 s, when the storm ends. A flooded cell is shallows on every peer for movement and drawing while it is under; a player on it wades or swims, a pit on it shelters no one, a lit fire on it goes out and a pick-up lying on it is swept away (gone, on every peer). When the water goes down the cell is the ground it was (the tide band follows the tide again).
- **What breaks.** When it comes in, every lit fire goes out (roofed or not), the host tears away every solar still and rain catcher (gone, on every peer, what they held with them), and smashes a raft that is not tied down (escape-routes "Tying the raft down"); a tied raft loses the hurricane's damage to a tied raft. Things lying on the ground stay unless the surge reaches them.
- **Shelter.** A player standing on a roofed cell (the family's house) or in a pit that is not under water is sheltered: no wind, no harm.

When it passes (the trade wind comes in), the host lays again every pick-up of the island that refills after a squall, as a squall's end does, and lays every pick-up that refills after the hurricane (the wreck field's) at three times its laid count. The sea is closed to launches from the landing until the hurricane has passed (escape-routes "The sea closed by the hurricane"). A run that reaches the storm key again by a restart of the island gets its hurricane again. With exactly 1 player, offline, the lone player is warned, shelters, and waits it out the same way; nothing needs a teammate.

#### Scenario: Sheltered behind the dune
- **GIVEN** the hurricane night has started with players standing in pits dug in the dune
- **WHEN** 2 minutes pass
- **THEN** the water has risen 3 tiles and those players have taken no damage

#### Scenario: Solo waits the hurricane out in a pit
- **GIVEN** one offline player who has just landed on the storm key
- **WHEN** they dig a pit in the dune and stand in it from 140 s after the landing until the hurricane has passed
- **THEN** the hurricane came in 150 s after the landing and blew 240 s; their health never fell from the storm; the trade wind followed; and the wreck field lies laid at three times its count

#### Scenario: Out in the open
- **GIVEN** one offline player standing on open scrub when the hurricane comes in
- **WHEN** the storm blows
- **THEN** they are pushed downwind and lose health every second they stay exposed, and a player who stays out the whole storm from full health dies of *el ciclón*

#### Scenario: The surge climbs and falls
- **GIVEN** the hurricane blowing on the storm key
- **WHEN** 120 s have passed, and later when the storm ends
- **THEN** at 120 s every land cell within 3 tiles of the built water is shallows and a fire lit on one of them is out; at the end every one of them is its own ground again

#### Scenario: A joiner during the storm
- **GIVEN** a host and a client on the storm key, 100 s into the hurricane, and a second client joining
- **WHEN** the joiner's island loads
- **THEN** it reads the hurricane blowing with the host's time left, its ground floods the rings the host's has, and it is pushed and sheltered by the same rules

#### Scenario: Never on another island
- **GIVEN** a run on a reef, a lighthouse key or the final bar
- **WHEN** the party lands and stays there
- **THEN** no hurricane is warned or blows
