## ADDED Requirements

### Requirement: The sea is heard to open and to shut
When a line of `open_lines` tells this peer's player that nobody watches the sea, their own lure or somebody else's signal fire, this peer SHALL hear `sea_open_id` once, `sea_after_s` later. When the sea is watched again it SHALL hear `sea_shut_id` once, in place of the all-clear of the boat whose squad was away. After the party's own smoke or noise that is also as soon as somebody is seen: the boat's alarm SHALL then be heard alone, or `sea_shut_id` `sea_after_s` later if the boat gives none. At somebody else's signal fire it SHALL be only when the squad is back aboard, whoever is seen meanwhile. What was not heard to open SHALL NOT be heard to shut, and the boat's own call is heard then. A line of the notice row that is not shown, because a screen is over the run or the player is off the island, SHALL open nothing. The line of somebody else's signal fire waits under a sign that is being read, and SHALL be heard at once. Once the player is off the island, nothing more of it SHALL be heard. Like all the sounds of this change, it SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, smoke draws the squad away
- **GIVEN** one offline player whose fire burns far from their raft
- **WHEN** the squad goes ashore after it, and is back aboard having found nobody
- **THEN** `patrol_alert`, `sea_open` and `sea_shut` are heard, once each and in that order, and `patrol_calm` is not

#### Scenario: Solo, seen
- **GIVEN** one offline player who heard the sea open
- **WHEN** the boat gives the alarm because it saw them
- **THEN** `patrol_alert` is heard, and `sea_shut` is not

#### Scenario: Solo, a fire beside the raft
- **GIVEN** one offline player whose fire burns beside their raft
- **WHEN** the squad goes ashore after it and comes back
- **THEN** only `patrol_alert` and `patrol_calm` are heard

#### Scenario: Solo, somebody else's signal fire
- **GIVEN** one offline player who heard the sea open because the squad went to somebody else's fire
- **WHEN** a soldier sees them, and later the squad is back aboard
- **THEN** nothing is heard to shut at the sighting, and `sea_shut` is heard once at the end

#### Scenario: Solo, the words were covered
- **GIVEN** one offline player with a screen over the run as the squad goes ashore after their smoke
- **WHEN** they close it, and the squad is back aboard
- **THEN** `patrol_alert` and `patrol_calm` are heard, and neither `sea_open` nor `sea_shut`

#### Scenario: Solo, another boat
- **GIVEN** one offline player on a cay with two boats, one of them drawn away
- **WHEN** the other one gives its all-clear
- **THEN** `patrol_calm` is heard, and `sea_shut` only when the squad of the first is back

#### Scenario: By two ways
- **GIVEN** a guest whom the line and the call of the boat reach some frames apart, in either order
- **WHEN** the sea is watched again
- **THEN** one sound is heard: `rowed_off` if a friend is aboard, and else `sea_shut`

### Requirement: A friend rowed off is no all-clear
When a patrol boat goes on its way with a player aboard, rowed out by its squad or hauled from the water, every peer on the island SHALL hear `rowed_off_id` in place of the all-clear, once for each player taken and boat, and once for all who go in the same boat. It SHALL be heard in place of `sea_shut_id` too. While the scene of a party that was caught plays, the boat's going SHALL NOT be heard. A peer that joins later SHALL NOT hear it for whoever was taken or hauled aboard before, and SHALL hear it for whoever was still in the soldiers' hands ashore.

#### Scenario: A friend is taken
- **GIVEN** two players on an island, one of them in the squad's hands
- **WHEN** the squad is back aboard and the boat goes on its way
- **THEN** both peers hear `rowed_off` once, and `patrol_calm` is not heard

#### Scenario: Joining between the two
- **GIVEN** a player who joins while a soldier leads a friend to the dinghy
- **WHEN** the boat goes on its way with that friend
- **THEN** they hear `rowed_off`, as everybody does

#### Scenario: Solo, caught
- **GIVEN** one offline player who is caught
- **WHEN** the scene of the capture plays and the boat goes
- **THEN** neither `rowed_off` nor `patrol_calm` is heard

### Requirement: The last seconds of a whole party are heard
While this peer's own player is on the ground and nobody is left who could come (`UsePlan.may_stand_self`), the loop `last_stand_id` SHALL be held at `last_stand_far`, and at full level in the last `last_stand_loud_s`. A lone player's last stand SHALL be at full level from the first. It SHALL stop when the player is up, dead, off the island or in the guard's hands, or when somebody else stands.

#### Scenario: Solo, a last stand
- **GIVEN** one offline player
- **WHEN** their last stand begins
- **THEN** the loop is at full level at once, and stops as they get up

#### Scenario: Everybody on the ground
- **GIVEN** two players, both down, the listener with sixty seconds left
- **WHEN** the time runs down to fifteen
- **THEN** the loop goes from `last_stand_far` to full level

#### Scenario: A friend stands up
- **GIVEN** two players, both down
- **WHEN** the other one drinks their cup and stands
- **THEN** the listener's loop stops

#### Scenario: The rest are caught
- **GIVEN** two players, the listener down and the other just caught
- **WHEN** the scene of the capture holds everybody out of play
- **THEN** the loop is not heard

### Requirement: The heavy find is heard going aboard
As a raft sails with a heavy find beside it, each peer within hearing SHALL hear `lift_id` from the find, once, before it goes. A find that somebody still carries SHALL be heard put down instead. No delay SHALL be put on the launch.

#### Scenario: Solo, the motor
- **GIVEN** one offline player whose raft is ready, with the motor beside it
- **WHEN** they launch
- **THEN** `heavy_lift` is heard once, and `heavy_drop` is not

#### Scenario: Solo, nothing heavy
- **GIVEN** one offline player whose raft has no heavy find beside it
- **WHEN** they launch
- **THEN** `heavy_lift` is not heard

### Requirement: A prize that completes something is the big one
A prize of the summary that is the last of its kind (every cay, every way off, a landing with every oficio) SHALL be heard with `prize_big_id`, except a landing that this peer's player did not live to see. Pressing an ending that nobody has read, or a cay or a way that nobody has seen, SHALL be heard as refused, but not where the press is how a row is read on a touch screen.

#### Scenario: Solo, the last cay
- **GIVEN** one offline player who has seen every cay but one
- **WHEN** the summary of a run shows them the last
- **THEN** `prize_big` is heard, and `prize` is not

#### Scenario: Solo, an ending nobody has read
- **GIVEN** one player on the page of the endings
- **WHEN** they press one they have not read
- **THEN** `refuse` is heard, and `ui_press` is not

### Requirement: A keepsake's record is heard
When a run completes the record of a keepsake that this player has not opened, this peer SHALL hear `record_id` at `record_db`, once, `record_after_s` after the deed. It SHALL wait while anybody is on the ground or the scene of a capture plays, and be heard `record_after_s` after that ends. It SHALL NOT be heard when a feat, a boss or a favour was celebrated at the time of the deed or while it waited, when somebody dies while it waits or died less than `mourn_s` before the deed, nor for what was so when the run was joined or gone on with.

#### Scenario: Solo, the third crossing
- **GIVEN** one offline player with two of the three crossings that a keepsake asks for
- **WHEN** they make the third
- **THEN** `feat_done` is heard once, softly, two seconds later

#### Scenario: Solo, a feat that completes it
- **GIVEN** the same player
- **WHEN** the deed that completes the record is a feat too
- **THEN** the feat's sound is heard, and nothing after it

#### Scenario: Solo, the first capture
- **GIVEN** one offline player whose capture completes a record
- **WHEN** the scene ends and they are free
- **THEN** what the end of the scene sounds like is heard first, and `feat_done` two seconds later

#### Scenario: A friend who does not get up
- **GIVEN** two players, one of them on the ground, and a record that waits
- **WHEN** that player dies
- **THEN** `died` is heard, and `feat_done` is not, then or later

### Requirement: People at sea speak with an instrument
When a line comes up on the strip of a crossing with words in quotes, this peer SHALL hear a phrase of those words on the instrument of whoever says them, by the same rules as ashore, at `voice_db` and from where they are, once for each line, `talk_after_s` after it comes up. A line without quotes SHALL NOT be spoken. The words of somebody who was left behind SHALL NOT be spoken. Any other line that takes the strip SHALL hush it, and so SHALL a cutter that bears down, whose loudhailer has the strip. A line that was already up when a peer joined SHALL NOT be spoken.

#### Scenario: Solo, the fisherman of channel 68
- **GIVEN** one offline player on the last crossing
- **WHEN** the fisherman comes and calls to them
- **THEN** `habla_armonica` plays a phrase from where his boat tows, straight ahead, below the calls of the sea

#### Scenario: Solo, the other raft
- **GIVEN** one offline player beside another raft
- **WHEN** they give what its people ask for
- **THEN** the raft's hail is heard first, and then a phrase on the instrument of its crew

#### Scenario: Solo, a danger
- **GIVEN** one offline player to whom somebody at sea is talking
- **WHEN** a danger is called on the strip
- **THEN** no further note of the talk is heard

#### Scenario: Solo, the cutter
- **GIVEN** one offline player to whom the other raft has just called something
- **WHEN** the cutter is called out before the first note
- **THEN** no note of theirs is heard while it bears down

#### Scenario: Solo, left behind
- **GIVEN** one offline player who does not reach a castaway
- **WHEN** what he shouts as he drifts off comes up on the strip
- **THEN** no instrument is heard

#### Scenario: Solo, a turtle
- **GIVEN** one offline player who comes upon a turtle
- **WHEN** its lines come up
- **THEN** no instrument is heard

### Requirement: A dead friend's crab is heard putting its load down
When the crab of a dead player puts down what it carried, or goes away and leaves it, each peer within hearing SHALL hear `laid_id` from the thing, once, as it is seen on the ground beside the crab. A load that is not laid down there SHALL NOT be heard.

#### Scenario: A lemon for the living
- **GIVEN** two players, one of them dead and a crab
- **WHEN** the crab lays a thing beside the living one
- **THEN** `put_down` is heard once

#### Scenario: Back to watching
- **GIVEN** two players, one of them dead and a crab with a rope on its back
- **WHEN** that player goes back to watching, or is alive again
- **THEN** `put_down` is heard once, from the rope

#### Scenario: Solo, no crab
- **GIVEN** one offline player
- **WHEN** they play a run
- **THEN** `put_down` is never heard for a crab, for there is none

### Requirement: The host's phone is heard in the lobby
While this peer waits in a lobby, it SHALL hear `Said.NO_ANSWER` when the host's phone goes to another app, and `Said.DONE` when the host is back. In a run the signal that goes and comes back SHALL be heard as before, and nothing else.

#### Scenario: The host answers a call
- **GIVEN** a guest in a lobby
- **WHEN** the host's phone goes to another app and comes back
- **THEN** `no_answer` is heard, and then `keepsake_pick`

#### Scenario: Solo, no lobby
- **GIVEN** one offline player
- **WHEN** their own phone goes to another app
- **THEN** none of this is heard, for nobody waits for them

## MODIFIED Requirements

### Requirement: Loudhailer
Each time a patrol boat calls out (each new loudhailer line shown over it), every peer SHALL play one sound once: `patrol_alert` while the boat is on alert, and `patrol_calm` for any other call. In place of `patrol_calm`, `rowed_off` SHALL play when the boat goes on its way with a player aboard, and `sea_shut` when the call is what ends a sea left open; during the scene of a capture that call plays nothing. The first state a peer sees of a boat plays nothing. The cutter of a crossing keeps `loudhailer`.

#### Scenario: Solo alert
- **GIVEN** a solo player, offline, spotted by a patrol boat's searchlight
- **WHEN** the boat calls out its alert
- **THEN** `patrol_alert` plays once
