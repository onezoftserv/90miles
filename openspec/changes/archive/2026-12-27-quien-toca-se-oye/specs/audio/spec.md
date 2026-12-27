## ADDED Requirements

### Requirement: Whoever cannot come in is heard to knock
- As the host's lobby writes that somebody could not come in, whatever the reason, `knocked_id` SHALL be heard, no more than once every `knock_gap_s`, beside any press of that moment and in place of none.
- A guest's lobby, the title and a run SHALL make no such sound.
- This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: A friend with an older copy
- **GIVEN** a host in the lobby, and a friend with another version of the game
- **WHEN** the friend tries to join, and at once tries again
- **THEN** the host hears `tun_tun` once, and the friend hears `refuse` for each try

#### Scenario: Solo, nobody at the door
- **GIVEN** one offline player at the title, and later in a run
- **WHEN** they play
- **THEN** no knock is ever heard

### Requirement: What a friend puts in a build is heard
- As a build, or a job on the raft, holds more than a look ago and this peer's own player did not just put it in (`own_fed_s`), `set_down_id` SHALL be heard from it, `mate_db` softer than one's own, and no more than once every `fed_gap_s`. On a guest it SHALL wait `fed_after_s`, in which the host says whose it was.
- What one's own press puts in SHALL be heard once, at the press's answer.
- What a friend opens a job on the raft with SHALL be heard. What a build held when this peer first saw it, or first heard of it from the host, SHALL NOT, nor what a raft's job held for whoever came less than `settle_s` ago, nor a build whose share changes with the number of players.

#### Scenario: Three logs of a friend's
- **GIVEN** a player beside the raft's site
- **WHEN** a friend puts in three logs in one moment
- **THEN** `put_down` is heard once, softer than one's own

#### Scenario: A host and a guest
- **GIVEN** a host and a guest at the raft with a mend open
- **WHEN** the guest puts in the rope and then the host the log
- **THEN** each hears `put_down` twice, once as their own and once as a friend's

#### Scenario: Whoever comes later
- **GIVEN** a mend with a rope in it already
- **WHEN** a guest joins, and later the host puts in a log
- **THEN** the guest hears nothing for the rope and `put_down` once for the log

#### Scenario: Solo, one's own wood
- **GIVEN** one offline player with four logs beside the raft's site
- **WHEN** they press once
- **THEN** `put_down` is heard once, and nothing after it

### Requirement: A heavy find goes in with its weight
- As a heavy find goes in a build or a job on the raft, out of somebody's hands or off the ground, `drop_id` SHALL be heard once by each peer near it, whoever brought it. Neither `set_down_id` nor a second `drop_id` SHALL be heard for it, nor for what goes in with it. A heavy find that a raft takes aboard is heard by "The heavy find is heard going aboard".
- As a boatman takes a heavy find for his motor (npcs-dialogue "The boatman's dead motor"), out of somebody's hands or off the ground, `drop_id` SHALL be heard once from the find by each peer near it, unless his motor runs with it: then the motor's own catch is what is heard. What was his before this peer came SHALL make no sound.

#### Scenario: Solo, a motor off the ground
- **GIVEN** one offline player with two ropes, a motor by the raft and the motor's job open
- **WHEN** they press once
- **THEN** `heavy_drop` is heard once, and no `put_down`

#### Scenario: Solo, a motor in hands
- **GIVEN** one offline player who drags a motor up to its job
- **WHEN** it goes in
- **THEN** `heavy_drop` is heard once, and no `put_down`

#### Scenario: A guest brings it
- **GIVEN** a host and a guest at the raft, the motor in the guest's hands
- **WHEN** it goes in
- **THEN** each of the two hears `heavy_drop` once, and nothing else

#### Scenario: Solo, a motor for Yoyo
- **GIVEN** one offline player who has met Yoyo and left a wreck motor beside him
- **WHEN** they hold interact on him
- **THEN** the motor is gone and `heavy_drop` is heard once

#### Scenario: Out of a friend's hands
- **GIVEN** a host and a guest beside Yoyo, the motor in the guest's hands
- **WHEN** the host gives him the parts
- **THEN** each of the two hears `heavy_drop` once

## MODIFIED Requirements

### Requirement: A screen answers
- A screen SHALL be able to say one of eleven things (`MenuSoundTuning.Said`: refused, no answer, kept, dropped, called, left, done, taken, back, aboard, knocked) and the one listener SHALL play its sound from `game/resources/menu_sounds.tres`, once, in place of the press that led to it. A knock is no answer to a press and takes the place of none ("Whoever cannot come in is heard to knock"). With no listener nothing SHALL happen.
- Refused SHALL be said for an address that is none, nothing to paste, a key the game keeps, an oficio still locked, a keepsake or a rank that cannot be had or given back, a raft's name that cannot be paid for, a run that cannot be kept, a router that does not open the port and a host that could not start. A join that fails SHALL be `no_answer`, or `line_dropped` when the host was reached and lost, or refused when what was typed is nobody's name or no address, and when the host has another version or another build of the game; a full party SHALL be `no_answer`. A port that opens SHALL be `keepsake_pick`, a key taken `ui_toggle` and one left as it was `ui_back`. Aboard SHALL be said by a guest who goes to the boat from their summary, and is `seat_in`.
- While a direction is held the highlight SHALL tick no more often than `move_gap_s`, in a list that drops down too. A direction held since before a menu came up, with the player walking, SHALL not tick. Enter in a text field, a letter written with the gamepad and a thing sent to be made SHALL be heard as presses, a look tried on as `ui_toggle`, and the list of things to make as a window that opens and shuts.

#### Scenario: Solo, a key the game keeps
- **GIVEN** one player in "Cambiar teclas" with a row waiting for its key
- **WHEN** they press one the game keeps, and then a good one
- **THEN** `refuse` and then `ui_toggle` are heard, and nothing else

#### Scenario: Nobody at the other end
- **GIVEN** a player who pressed "Conectar" and looked away
- **WHEN** the join fails
- **THEN** `no_answer` is heard once

#### Scenario: Somebody answers and says no
- **GIVEN** a player whose game is of another version than the host's
- **WHEN** they press "Conectar"
- **THEN** `refuse` is heard once, and no `no_answer`

### Requirement: Bodies and heavy things are heard
Every peer near SHALL hear, from its place: a player going under and coming up; a player lying down to rest; a thing handed from one player to another; a heavy find lifted, scraping each stretch it is dragged, and dropped, but for one that leaves the hands because it went in a build or a boatman took it ("A heavy find goes in with its weight"); a branch cut in the mangrove, a flare thrown and a net falling on an animal. What a peer sees for the first time SHALL make no sound.

#### Scenario: Solo, under a drone
- **GIVEN** one offline player swimming
- **WHEN** they dive for half a second and come up
- **THEN** `dive_under` and then `come_up` are heard, once each

### Requirement: Whoever sleeps is heard
- Each player asleep (a nap, the night, a bed, or waiting for the others to wake) SHALL be heard to `snore`, from where they lie, `snore_after_s` after they lay down at the earliest (the listener's own in a party as the next point says) and then after a gap within `snore_gap_s` drawn by each peer's own dice, in the listener's own time however fast the world runs. The listener's own is lower by `own_snore_db`, and each look has a pitch of its own.
- While the listener's own player lies with one eye open, a friend being still up, their own snore SHALL NOT be heard, and the first SHALL come `eyes_shut_snore_s` after the last friend lies down. That SHALL be no less than the eyes take to close. Friends asleep near them are heard as ever.
- For `snore_after_s` after somebody of the party on the island dies or leaves, no snore SHALL be heard, not even as the listener's eyes close because nobody else is up. That SHALL be longer than the bells of a death.

#### Scenario: Solo, a night
- **GIVEN** one offline player who lies down to sleep
- **WHEN** 40 seconds of listening pass, and they get up
- **THEN** `snore` is heard 4 to 8 times, never in the first seconds, and not again once they are up

#### Scenario: A friend still up
- **GIVEN** a guest who lies down while the host goes on working near them
- **WHEN** a minute passes, and then the host lies down too
- **THEN** the guest hears no snore of their own in that minute and the first within two seconds of the host lying down, and the host heard the guest snore all along

#### Scenario: The friend who was up dies
- **GIVEN** a player who lies with one eye open, and the one friend who is up
- **WHEN** the friend dies across the island
- **THEN** the bells of `died` are heard to their end with no `snore` over them, and the player's first comes 4 seconds after the death or later

### Requirement: A volume is heard by what it turns
- In "Sonido", a step of the ambience SHALL play `sample_ambience`, one of the voices a syllable of the player's own instrument, and one of the music `sample_music` while the run is paused, each at the volume just set, by the buttons or by the bar. The rest SHALL be heard by the button's own press, and on the bar by one `ui_slide` for each cell that it is pressed on or dragged to, there and in Ajustes. A cell that is the level already SHALL make no sound.
- A bar that only shows a level SHALL let the mouse past it and make no sound.

#### Scenario: Solo, paused
- **GIVEN** one offline player with the run paused
- **WHEN** they turn the music down a step
- **THEN** `sample_music` is heard at the new volume

#### Scenario: Solo, the effects by hand
- **GIVEN** one offline player in "Sonido"
- **WHEN** they drag the effects' bar over three cells
- **THEN** `ui_slide` is heard three times, each at the volume just set
