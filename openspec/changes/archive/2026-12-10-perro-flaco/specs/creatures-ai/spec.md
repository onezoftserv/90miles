# Spec Delta

## ADDED Requirements

### Requirement: The stray follows whoever feeds it
The stray dog SHALL be a creature file with the STRAY_FOLLOW behavior and no damage, run by the host. Unfed, it keeps to the spot it was placed at and offers nothing to a player with no food in hand. A living player with food in hand (its `ITEM_FED` counter) is offered the feeding verb; the press uses one unit up and the dog follows that player for the counter's `duration_s`, on dry land only: it waits at the waterline and never boards a raft, so it stays on its island. A later feeding by anyone makes that player its owner. When the meal's time is up it is hungry for its `retreat_time_s`, shown on every peer, and still follows; fed in that time it stays, otherwise it leaves its owner, walks back to its spot and is a stray that can be fed again. Solo: one offline player feeds and keeps it alone; nothing here asks for a teammate.

#### Scenario: Solo feeds it and walks off
- **GIVEN** one offline player beside the stray with one coconut in hand
- **WHEN** they press, then walk 13 tiles down the beach, then swim out
- **THEN** the coconut is gone, the dog follows and is within about 2 tiles 5 s later, and it does not enter the water

#### Scenario: Solo lets it go hungry
- **GIVEN** a fed stray following one offline player
- **WHEN** the meal's time passes, they feed it again, and then a meal's time and its hungry time pass with no food
- **THEN** it showed hungry and kept following, stayed after the second meal, then left and went back to its spot; fed there once more, it follows again

#### Scenario: Nothing to give
- **GIVEN** one offline player beside the stray with empty hands, then with rope in hand, then with a coconut in hand
- **WHEN** the prompt is asked each time
- **THEN** only the coconut offers the feeding verb

### Requirement: It barks before the threat, and the bark is heard
While it follows, the stray SHALL bark when an awake creature whose data has a `scare_radius_tiles` is within that radius plus the dog's `hearing_radius_tiles` of it, so the bark comes before ambient wildlife scatters from the same threat. A water-only creature that is no patrol is barked at only while the owner is in the water. A bark stops the dog for its `windup_s`, turns it to the threat, adds one to its synced bark count (every peer draws the bark on that side) and raises a noise of `emitted_noise_radius_tiles` on the world's bus with the source `bark`, which a patrol boat answers by its own noise rule. Barks are at least `attack_cooldown_s` apart and go on while a threat stays in range. An unfed stray never barks.

#### Scenario: Solo is warned of a raider
- **GIVEN** a fed stray beside one offline player and a raid crab 9 tiles away, outside the 7 tiles at which wildlife scatters from it
- **WHEN** 0.2 s pass
- **THEN** the dog has barked once, faces the crab, its bark count is 1, and one noise of 12 tiles with the source `bark` is on the bus; 7 s later it has still barked once, and 2 s after that, twice

#### Scenario: The bark and the boat
- **GIVEN** the stray's bark radius and the patrol boat's noise rule
- **WHEN** a boat is 1 tile inside that radius, and 1 tile outside
- **THEN** the first hears the bark and the second does not; and the distance at which the dog first barks at a boat is greater than the bark's radius

#### Scenario: Quiet cases
- **GIVEN** a fed stray and its owner on the sand
- **WHEN** a reef shark circles offshore, or a sleeping raid crab lies 5 tiles away
- **THEN** it does not bark

#### Scenario: An unfed stray
- **GIVEN** a stray nobody fed and a raid crab 4 tiles from it
- **WHEN** 6 s pass
- **THEN** it has not barked and no noise is on the bus
