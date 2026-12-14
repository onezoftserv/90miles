## ADDED Requirements

### Requirement: Sea creatures of the crossing
From the third island's crossing on, a crossing SHALL be able to roll the remora, a jellyfish bloom and (at night) the needlefish; from the fifth island's crossing on, also the hammerhead and (rarely, once a run) the sperm whale. No crossing creature SHALL ride along off the sandbar or the coast cay. The crossing creature roll SHALL use the crossing's real distance band: islands 1 and 2 COAST, 3 and 4 MID, 5 FAR and the last FINAL.

#### Scenario: The band follows the island
- **GIVEN** a journey of six islands
- **WHEN** the band is asked for islands 1 to 6
- **THEN** it is COAST, COAST, MID, MID, FAR and FINAL

#### Scenario: Nothing rides off the sandbar
- **GIVEN** one offline player leaving the sandbar
- **WHEN** the crossing launches
- **THEN** no crossing creature rides along

### Requirement: The remora steals fish until shooed
A remora SHALL cling beside the deck and, every steal interval, take one raw or cooked fish from the rider aboard or tied who carries the most. A shoo from a rider within reach SHALL make it let go and swim away; it SHALL take nothing more.

#### Scenario: A lone rider loses a fish, then shoos it off
- **GIVEN** one offline rider carrying two raw fish on a crossing with a remora clinging
- **WHEN** a steal interval passes
- **THEN** the rider carries one raw fish
- **WHEN** the rider shoos it from the deck
- **THEN** it swims off and the rider keeps the last fish

### Requirement: The jellyfish bloom stings in its lane
A jellyfish bloom SHALL drift down a lane near the vessel's course. A rider SHALL be stung as it reaches them and lose health while inside it. A vessel steered out of its lane SHALL pass it unhurt.

#### Scenario: Steering away misses it
- **GIVEN** one offline rider on a crossing with a bloom in the lane ahead
- **WHEN** the rider steers well to one side before it arrives
- **THEN** the bloom passes and the rider is not stung

### Requirement: The needlefish leaps at a fire at night
A needlefish SHALL only leap while the phase is night and the stove burns aboard, and its leap SHALL hit only a rider beside the fire.

#### Scenario: No fire, no leap
- **GIVEN** one offline rider on a night crossing with a needlefish and the stove out
- **WHEN** several minutes pass
- **THEN** it never leaps

### Requirement: The hammerhead only strikes a swimmer who stays in
A hammerhead SHALL never harm a rider aboard or tied. A rider in the water SHALL be stalked and, if still in the water when its circle ends, struck once with bleeding.

#### Scenario: A lone rider who stays aboard is safe
- **GIVEN** one offline rider aboard on a crossing with a hammerhead
- **WHEN** the crossing runs for a minute
- **THEN** the rider loses no health to it

#### Scenario: A lone rider who stays in the water is struck
- **GIVEN** the same rider in the water
- **WHEN** the circle time passes and they are still in the water
- **THEN** they lose health and are bleeding

### Requirement: The sperm whale lifts spirits and rocks the raft
A sperm whale SHALL surface beside the vessel, raise each rider's Ánimo once a run, then dive, its wake taking integrity from the vessel once. It SHALL attack nobody.

#### Scenario: A lone rider sees the whale
- **GIVEN** one offline rider on a crossing with a sperm whale
- **WHEN** it surfaces and dives
- **THEN** the rider's Ánimo rises once and the vessel loses integrity once
