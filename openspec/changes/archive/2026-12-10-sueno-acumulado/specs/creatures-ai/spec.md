# Spec Delta

## ADDED Requirements

### Requirement: Fed from the hand
A creature's `ITEM_FED` counters SHALL name what it takes, by item id or item tag. For a player whose item in hand a creature takes, the creature's prompt SHALL be the feeding verb and a press SHALL hand one unit over, on the host, within the counter's radius; for any other player the creature offers its own verb as before. A creature that is asleep takes nothing. A creature that moves and whose counter answers with SLEEP SHALL take the item itself from the first living player who comes within the counter's radius with it in hand.

#### Scenario: Solo baits the crab nest
- **GIVEN** one offline player beside a quiet crab nest with 2 sleepy baits, one in hand
- **WHEN** they read the prompt and press
- **THEN** the prompt named the bait and not the kick, the press took no hold, the nest is asleep and not kicked in, and 1 bait is left; a second press on the sleeping nest takes no bait

#### Scenario: Solo swimmer with bait in hand
- **GIVEN** one offline bleeding swimmer floating 2 tiles from a reef shark with sleepy bait in hand
- **WHEN** 0.2 s pass
- **THEN** the shark is asleep and the bait is gone; for the next 8 s the shark does not move and the swimmer loses no health

### Requirement: Sleep that shortens
A SLEEP counter SHALL put its creature to sleep for the counter's `duration_s`; each later sleep of the same creature SHALL last the data's `sleep_repeat_factor` of the one before, never less than `sleep_min_s`. While asleep the creature's brain does not run, it is drawn asleep on every peer, and a crab nest's night raid does not start: the wait goes on when it wakes. Solo: it works with one offline player; nothing here asks for a teammate.

#### Scenario: The second sleep
- **GIVEN** a crab nest one offline player put to sleep for 240 s, awake again
- **WHEN** they bait it again
- **THEN** it sleeps 144 s; the fiftieth sleep would last its floor of 30 s

#### Scenario: The raid waits
- **GIVEN** a sleeping crab nest whose night raid is 1 s from its warning
- **WHEN** 5 s pass
- **THEN** no warning has started and the raid is still 1 s from it

### Requirement: Noise wakes a sleeper
A sleeper with stir rules SHALL keep its stir meter running and SHALL wake when the meter reaches the alert step; it never swarms while asleep, and wakes at alert, not past it. There are no hits, so nothing else wakes it but its time running out.

#### Scenario: Solo walks, then runs, beside a sleeping nest
- **GIVEN** one offline player beside a sleeping crab nest
- **WHEN** they walk beside it for 2 s, then run beside it
- **THEN** it sleeps through the walk, wakes within 3 s of running, and has not swarmed

#### Scenario: A horn beside a sleeping dog
- **GIVEN** a sleeping fisherman's dog
- **WHEN** a noise of 6 tiles is made one tile from it
- **THEN** it is awake, and it has not barked yet

#### Scenario: Floating past a sleeping shark
- **GIVEN** a sleeping reef shark and one offline swimmer 2 tiles from it
- **WHEN** the swimmer floats for 8 s, then swims in place
- **THEN** the shark sleeps through the floating and wakes within 6 s of the swimming
