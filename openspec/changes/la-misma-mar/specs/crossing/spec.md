## ADDED Requirements

### Requirement: The run's seed deals its seas
Every crossing a run launches SHALL be rolled from dice the host seeds with the run's seed, the journey index of the island it leaves, its route and how many crossings the run launched by that route from that island before. The creatures that ride along and the perching bird's choice SHALL be dealt from the same seed. The count SHALL be kept with a run that is put down, and the crossings SHALL go on being numbered from it. A crossing's dice SHALL be read by the host only; clients receive the plan. Nothing a player does ashore changes them, but the sky, the number of riders and the ramp stage still weigh on what they give. The same holds with exactly 1 player, offline.

#### Scenario: Solo, the same run meets the same sea
- **GIVEN** one offline player who leaves the sandbar by raft in two runs of the same seed, under the same sky
- **WHEN** the two crossings are compared
- **THEN** they have the same length, the same beats at the same times and in the same lanes, and the same creatures aboard, and a run of another seed has others

#### Scenario: Solo, sent back to try again
- **GIVEN** one offline player who leaves the same island by the same route a second time in one run
- **WHEN** the second crossing is rolled
- **THEN** it differs from the first, and it is the one every run of that seed gets on its second try

#### Scenario: Solo, a run put down
- **GIVEN** one offline player who crossed once, left the run on the second island and goes on with it later
- **WHEN** they launch from there
- **THEN** the sea is the one the run would have met without the pause

## MODIFIED Requirements

### Requirement: Threat plan
On entering, the host SHALL roll the crossing's plan in time order from the route's risk profile, the distance band, the weather and the number of riders: a squall line that follows a squall the sky has warned or is running, or else is rolled by the squall's chance when the crossing is long enough for its warning; a shark pass by the band's chance times the route's factors; and the paced beats of "Crossing pacing". The length, the squall, the sharks, the paced beats and what is added to them SHALL each be drawn from dice of their own, all taken from the crossing's one draw, so what one part spends moves no other. Clients receive the plan and never roll it. With exactly 1 player the plan is rolled for one rider.

#### Scenario: A squall warned on the island follows the riders
- GIVEN a squall warned 40 s before a 90 s raft crossing starts
- WHEN the crossing starts
- THEN its plan holds a squall line hitting at 40 s

#### Scenario: Same seed, same plan
- GIVEN the same route, band, weather, number of riders and seed
- WHEN the plan is rolled twice
- THEN both plans hold the same beats at the same times, in the same lanes and on the same sides

#### Scenario: A solo plan is rolled for one rider
- **GIVEN** a 1-player run launching the raft
- **WHEN** the host rolls the plan
- **THEN** the plan is the one the same seed rolls for one rider, and it reaches nobody else

#### Scenario: A squall on its way changes only the squall's part
- **GIVEN** one offline player's crossing, dealt once under a calm sky and once with a squall already warned
- **WHEN** the two plans are compared
- **THEN** both last the same and both have a shark pass or neither has
