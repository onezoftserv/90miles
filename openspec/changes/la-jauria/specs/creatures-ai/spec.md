# Spec Delta

## ADDED Requirements

### Requirement: The feral dog
The feral dog (`perro_jibaro`, `docs/BESTIARY.md` row 28) SHALL be a land creature of a pack machine: 15 health, a 6-health bite (cause `perro_jibaro`, health only) within 0.8 tiles, 5 tiles a second (a dart runs 1.6 times that), a sight of 8 tiles, a 0.6 s crouch before each dart, 1.5 s backing off after a bite, 2–3.5 s between the pack's darts and a leash of 20 tiles. It drops nothing of its own; meat it holds falls where it dies.

#### Scenario: Solo, a dog is killed
- **GIVEN** one offline player with a knife beside a feral dog holding a raw fish it took
- **WHEN** the player strikes it twice
- **THEN** it is dead, the run counts one `perro_jibaro` kill, and the raw fish lies where it died with nothing else

#### Scenario: Faster than a walk, slower than a run
- **GIVEN** the shipped feral dog
- **WHEN** its speed is compared with a player's walk and run
- **THEN** it is faster than the walk (4 tiles a second) and slower than the run (6), and its dart is faster than the run

### Requirement: The den by day
By day, and at dusk and dawn, each feral dog SHALL lie at its den, the cell it was posted on. A player within 5 tiles of its den is growled at: the dog stands, faces them and growls while they stay. A player within 2.5 tiles of its den is driven off: that dog and the dogs it calls hunt them as at night until the player is more than 5 tiles from the den, then go back to it. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, growled at
- **GIVEN** a feral dog at its den at 09:00 and one offline player 4 tiles from the den
- **WHEN** 1 s passes
- **THEN** the dog stands facing the player in the state GROWL and has not bitten them

#### Scenario: Solo, pressing the den
- **GIVEN** three feral dogs at their dens at 09:00 and one offline player who walks to within 2 tiles of one den and stands there
- **WHEN** 15 s pass
- **THEN** the player has been bitten at least once, never by two dogs within the same 0.6 s; once they walk 6 tiles from the den the dogs go back and lie down

#### Scenario: Solo, passing at a distance
- **GIVEN** a feral dog at its den at 09:00
- **WHEN** one offline player walks past 7 tiles from the den
- **THEN** the dog stays lying in the state DEN

### Requirement: The night hunt
From nightfall until dawn the feral dogs SHALL prowl within 16 tiles of their dens. A dog that sees an unsheltered player on their feet within 8 tiles hunts them and calls up to 4 dogs within 12 tiles. The hunters circle the player 3.5 tiles out; one at a time a dog crouches (the drawn tell), darts and bites, then backs off. After each dart no hunter crouches for 2–3.5 s. Of several players they hunt the one with the fewest teammates within 5 tiles. Solo: the lone player.

#### Scenario: Solo, one at a time
- **GIVEN** a night, four feral dogs at their dens and one offline player standing still 10 tiles from them on open ground
- **WHEN** 40 s pass
- **THEN** the dogs have found and circled the player, the player was bitten for 6 health each time, no two dogs were crouching or darting at once, and between two bites at least 2 s passed

#### Scenario: Solo, a walk does not outpace a dart
- **GIVEN** a night and one offline player walking across open ground while three feral dogs hunt them
- **WHEN** 20 s pass
- **THEN** at least one dart has bitten them

#### Scenario: Solo, a run does
- **GIVEN** the same hunt with the player running in a straight line on open ground with energy to spare
- **WHEN** 6 s pass
- **THEN** no dart has reached them

#### Scenario: The straggler
- **GIVEN** a night, three players standing together and a fourth 12 tiles away, all within 8 tiles of a prowling feral dog
- **WHEN** the dog finds them
- **THEN** it and the dogs it calls hunt the fourth

### Requirement: The pack's bite cap
A feral dog SHALL land at most 3 bites between one dawn and the next. After its third it goes back to its den and lies there until dawn, growling as it does by day but never biting. A meal or a hand-over is no bite. With exactly 1 player, offline, a full-health player who stands still in the open through a whole night among 5 dogs is not killed by them.

#### Scenario: Solo, a night among five
- **GIVEN** a night, five feral dogs and one offline player at full health standing still on open ground with no food
- **WHEN** the whole night passes
- **THEN** the player is alive, was bitten at most 15 times (at most 90 health), and every dog ends the night at its den

### Requirement: Shelter from the pack
A feral dog SHALL never step into water, into a lit fire's or a holding lamp's light, or within the raft-safe distance of a beached raft, and leaves a light lit round it. A hunted player who stands in one of these ends the hunt: the dogs show the give-up tell, go to their dens and rest 30 s before they hunt again. A downed, captive or taken player is never hunted or bitten. Solo: a player in their last stand is left alone the same way.

#### Scenario: Solo, into the shallows
- **GIVEN** a night, one offline player hunted by three feral dogs 3 tiles from the shallows
- **WHEN** the player walks into the shallows and stays
- **THEN** within 2 s every hunter is in GIVE_UP or walking home, none entered the water, and the player is not bitten while they stay

#### Scenario: Solo, by a fire
- **GIVEN** a night and one offline player 2 tiles from a lit fire, with three feral dogs prowling 8 tiles away
- **WHEN** 60 s pass
- **THEN** no dog came within the fire's light and the player was not bitten

#### Scenario: Solo, downed
- **GIVEN** a night and one offline player who goes down while three feral dogs hunt them
- **WHEN** 20 s pass
- **THEN** no dog bites them again

### Requirement: Meat draws the pack
A feral dog SHALL take meat (the MEAT tag) instead of a bite: a darting dog takes one unit of meat the player has in hand, a player within 1.5 tiles can hand it one, and a prowling dog fetches meat lying within its sight (by day within 5 tiles of its den). It eats where it took it for 45 s; uncowed dogs within 12 tiles drop their hunt and lie round it. Solo: a lone player's meat works alike.

#### Scenario: Solo, the fish in hand
- **GIVEN** a night, one offline player with a raw fish in hand hunted by three feral dogs
- **WHEN** the next dog darts in
- **THEN** the player loses one raw fish and no health, that dog lies down eating, the other hunters walk over and lie round it, and none bites anyone for 45 s

#### Scenario: Solo, a stash in the dark
- **GIVEN** a night, a pick-up of 2 raw fish on the ground 6 tiles from a prowling feral dog and no fire
- **WHEN** 20 s pass
- **THEN** the pick-up holds 1 raw fish and the dog lies by it in FEAST

#### Scenario: Not meat
- **GIVEN** a night, one offline player with a coconut in hand hunted by a feral dog
- **WHEN** the dog darts in
- **THEN** it bites them and the coconut stays

### Requirement: A song calms a creature
A creature whose file has a SONG counter SHALL give that counter's response while it stands within a playing song's radius of the Músico who plays it, and for the counter's time after the song ends. A feral dog's response is CALM: it lies down facing the Músico, and does not hunt, crouch, bite or fetch meat. A lone Músico, offline, calms them with their own song.

#### Scenario: Solo, the Músico plays
- **GIVEN** a night and one offline Músico hunted by three feral dogs, with a song's threshold filled
- **WHEN** they play and the song starts
- **THEN** every dog within the song's 8 tiles lies down in CALM, none bites while the song lasts, and they stay calm 30 s after it ends

#### Scenario: Out of earshot
- **GIVEN** the same song and a fourth feral dog 12 tiles from the Músico
- **WHEN** the song plays
- **THEN** that dog is not calmed

### Requirement: A struck dog backs off
A feral dog that is struck and lives SHALL back off from its striker for 4 s without biting, and the dogs it calls turn on the striker unless they are sheltered. A blow while it crouches or darts cancels the dart. With exactly 1 player, offline, a player who strikes each dog as it crouches takes no bite from that dart.

#### Scenario: Solo, struck as it crouches
- **GIVEN** a night and one offline player with a knife and a feral dog crouching 1 tile from them
- **WHEN** the player strikes it
- **THEN** the dog lives, backs off without biting, and does not crouch again for 4 s

### Requirement: A broken pack keeps to its den
Once 2 feral dogs have died on an island, the living ones there SHALL go to their dens and keep to them, cowed, for the rest of the stay: they growl at a player within 5 tiles and never hunt, bite or fetch, though one still takes meat handed to it. Solo: one offline player breaks a pack by killing two.

#### Scenario: Solo, two kills
- **GIVEN** a night, one offline player with a knife and four feral dogs hunting them
- **WHEN** the player kills two
- **THEN** the other two go to their dens and lie COWED, and over the next 60 s neither bites, even when the player stands within 2 tiles of a den

### Requirement: The pack keeps to its den in the hurricane
While a weather the feral dog's file names as a den weather blows (the storm key's hurricane), every feral dog SHALL keep to its den as it does by day, at any hour: it lies there, growls at a player within 5 tiles and drives off one within 2.5 tiles, and never prowls. Solo: the same.

#### Scenario: Solo, a night in the hurricane
- **GIVEN** a night with the hurricane blowing and one offline player 10 tiles from three feral dogs' dens
- **WHEN** 60 s pass
- **THEN** every dog is at its den in DEN and the player was not bitten

### Requirement: Feral dogs at the resort
A creature post rule SHALL stand 3 to 5 feral dogs within 4 tiles of the storm key resort's generator shed, on scrub, dune or beach, each more than 1 tile from anything else that stands there. Its dice come after every other post rule, so no other island's posts move. An island without the shed (the family's storm key, every other chain) gets none. With exactly 1 player nothing differs.

#### Scenario: Resort keys
- **GIVEN** 40 run seeds of the storm key pinned to the resort
- **WHEN** their posts are rolled
- **THEN** each has 3 to 5 feral dogs, every one within 4 tiles of the shed's anchor, and every other post stands where it stood without the rule

#### Scenario: The family's key
- **GIVEN** 40 run seeds of the storm key pinned to the family's
- **WHEN** their posts are rolled
- **THEN** none has a feral dog
