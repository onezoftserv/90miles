## ADDED Requirements

### Requirement: The arrow post is heard
As a player turns the journey's arrow post, each peer SHALL hear `arrow_id` from the post, never softer than `arrow_far_db`, and from no side when the post is out of hearing. A heading that a joiner is told SHALL NOT be heard. Like all the sounds of this change, it SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, another island
- **GIVEN** one offline player at the post of an island with a fork
- **WHEN** they turn the arrow
- **THEN** `arrow_turn` is heard once, from the post

#### Scenario: Somebody far away
- **GIVEN** a listener who is out of hearing of the post
- **WHEN** the arrow is turned
- **THEN** `arrow_turn` is heard from no side, at `arrow_far_db`

### Requirement: Food that turns is heard
When a kind of food loose in the player's own bag turns pasado or podrido, that player alone SHALL hear `turned_id`, at `rotten_pitch` for podrido, and not again within `turned_gap_s`. Food that came in already turned SHALL NOT be heard, nor what is tied up in a bundle, nor any of it while somebody in the party is down, on their last stand or dead.

#### Scenario: Solo, a bag of fish
- **GIVEN** one offline player with a raw fish and a piece of fruit
- **WHEN** the fish turns pasado, and the fruit a moment later
- **THEN** `fly_visit` is heard once

#### Scenario: Solo, old fish picked up
- **GIVEN** one offline player with a fresh fish
- **WHEN** they pick up fish that is pasado
- **THEN** no fly is heard

#### Scenario: A friend is down
- **GIVEN** two players, one of them down
- **WHEN** the other's food turns
- **THEN** no fly is heard

### Requirement: A thing put away is heard
A thing that goes on the drying rack, in the buried pit, in an open bundle, in the cooler, in a fish trap as bait or that sets the cauldron up SHALL be heard with `put_down` as it goes in. A tool that is put away with one of `stow_prompts` on its last use SHALL NOT be heard to break, nor a light to die. A press SHALL be judged by what the prompt offered just before it, so that it sounds the same solo and on the host, where it has done its work before anything listens, as for a guest. Taking the thing back SHALL NOT be heard with `put_down`.

#### Scenario: Solo, the last cut of a machete
- **GIVEN** one offline player whose machete has one use left, beside an open cooler
- **WHEN** they put it in
- **THEN** `put_down` is heard once, and `tool_break` is not

#### Scenario: Solo, hung and taken back
- **GIVEN** one offline player who hangs the only fish in their hand on the rack
- **WHEN** they press again and take it back, still raw
- **THEN** `put_down` was heard once, as it was hung, and taking it back is only the pick-up

### Requirement: The rack that is done is heard
Each peer SHALL hear `rack_id` from a drying rack as its catch turns dry. A rack seen dry for the first time SHALL NOT be heard.

#### Scenario: Solo, tomorrow's lunch
- **GIVEN** one offline player near a rack with fish on it
- **WHEN** the fish is dry
- **THEN** `rack_ready` is heard once, from the rack

### Requirement: A no to lying down is heard
A player whose press to rest or to deal the dominoes is answered with one of `no_rest_notes` SHALL hear `no_rest_id`, each time. A note that tells how a rest ended SHALL NOT be heard as a no, nor one told to a player who is still lying down.

#### Scenario: Solo, twice at the wrong hour
- **GIVEN** one offline player at an hour that is neither night nor siesta
- **WHEN** they ask to lie down, twice
- **THEN** `refuse` is heard twice

#### Scenario: Solo, what gets a sleeper up
- **GIVEN** one offline player asleep
- **WHEN** thirst or the hurricane wakes them, with the same line that would deny them a rest
- **THEN** `refuse` is not heard

### Requirement: A plant that gets its name is heard
When the party finds out what a plant is, each peer SHALL hear `plant_id`. What was known from before SHALL NOT be heard.

#### Scenario: Solo, tasting it
- **GIVEN** one offline player with a plant nobody can name
- **WHEN** they learn what it is
- **THEN** `recipe_new` is heard once

### Requirement: The boatman's going is heard
When a boatman leaves the island each peer SHALL hear him from where he was last seen: `motor_away_id` with his motor fixed, else `row_away_id`, `row_away_pulls` times, one each `row_away_every_s`, each `row_away_step_db` softer than the last. He SHALL be heard `away_after_s` after he is gone, for he goes as the dusk begins and `night_near` is heard at that same moment: it SHALL have rung out by then. Whoever sails on SHALL NOT hear the rest of him on the next island.

#### Scenario: Solo, both endings
- **GIVEN** one offline player near the boatman
- **WHEN** he leaves with his motor fixed, or in another run without
- **THEN** `motor_away` is heard once, or `oar_pull` four times, each softer

#### Scenario: Solo, at dusk
- **GIVEN** one offline player near a boatman who has waited all day
- **WHEN** the dusk begins, and he leaves
- **THEN** `night_near` is heard first, and he is heard once it is over

### Requirement: The old raft is heard coming apart
When wood of the raft that landed is taken for the new one, each peer SHALL hear `salvage_id` from the raft's site, `salvage_after_s` after the screen of the arrival is gone. A kept run that is gone on with lands again as it was kept, and its raft SHALL NOT be heard again.

#### Scenario: Solo, just landed
- **GIVEN** one offline player whose raft landed worn out
- **WHEN** the screen of the arrival opens
- **THEN** `take_apart` is heard once, and not before

#### Scenario: Solo, going on with that run
- **GIVEN** one offline player who left a run for later on that island
- **WHEN** they go on with it
- **THEN** `take_apart` is not heard

### Requirement: What does not fit is heard at one's feet
What is dropped because a bag is full SHALL be heard as it lands, `fell_db` softer than a thing set down, and `mate_db` softer again at a teammate's feet. Several things that land together SHALL be one sound. What is set down by hand, thrown, or a fish that was just heard to flop SHALL NOT be heard this way.

#### Scenario: Solo, no room
- **GIVEN** one offline player with a full bag
- **WHEN** they are given something and it falls
- **THEN** `put_down` is heard once, as it lands

### Requirement: A light that dies is heard
A flare that burns out, and a lamp on the ground that runs dry, SHALL be heard with `light_out_id` from where they lay, and a light in the player's own hand as its last use burns. Flares left behind with an island SHALL NOT be heard, nor a light set down on its last use, nor one that went into something built. The empty lamp that stays in the hand SHALL NOT be heard as a pick-up.

#### Scenario: Solo, out of oil
- **GIVEN** one offline player with a lit lamp on its last use
- **WHEN** it runs dry
- **THEN** `stove_hiss` is heard once, and `pickup` is not

#### Scenario: Solo, the lamp of the camp
- **GIVEN** one offline player who set a lamp down at night
- **WHEN** it runs dry there
- **THEN** `stove_hiss` is heard once, from where it stands

### Requirement: A set piece answers
A choice of a set piece MAY name a sound (`outcome_sound_id`), which SHALL be in the bank. As the choice takes effect, each peer SHALL hear it from the site. A piece taken earlier, or told to a joiner, SHALL be silent.

#### Scenario: Solo, the captain's chest
- **GIVEN** one offline player at the captain's chest
- **WHEN** they choose what to take
- **THEN** `chest_open` is heard once, from the chest

#### Scenario: A friend's choice
- **GIVEN** two players near a set piece
- **WHEN** one of them takes a choice that names a sound
- **THEN** the other hears it too, from its side

### Requirement: Small finds are heard
Each peer SHALL hear `vault_id` from a sunken yacht as its hatch gives, and `heavy_lift` from the blue hole at each dive that works at its motor. Whoever takes a page of a manual SHALL hear `page_turn`.

#### Scenario: Solo, under the water
- **GIVEN** one offline player diving at a sunken yacht
- **WHEN** its hatch gives
- **THEN** `find_box` is heard once, from the yacht

### Requirement: A vision has no sound
What only a shaken mind sees SHALL have no sound: none that tells the player it is not there, and none that says it is.

#### Scenario: Solo, somebody at the edge of the view
- **GIVEN** one offline player who is seeing things
- **WHEN** a figure, a false arrow or a false patrol shows and goes
- **THEN** nothing is heard of it
