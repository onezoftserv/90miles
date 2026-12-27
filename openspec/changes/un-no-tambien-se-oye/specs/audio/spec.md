## ADDED Requirements

### Requirement: A press that gets a no is heard
- When the notice row answers a press of this peer's own player with a refusal (the ground or the water will not have what they would set up, or they are too tired to dive), `no_id` SHALL be heard with it. A press that is told nothing SHALL make no sound.
- `no_id` SHALL be heard too for a press on what does nothing now: a prompt listed in `idle_prompts`, a structure that shows only what it waits for, and an animal that takes no notice of that player. A bucket that comes up before the hold on it is over SHALL be no such thing.
- However many of these presses are refused, and by whichever of the two (the row or the thing), `no_id` SHALL be heard at most once every `no_gap_s`.
- What a dead player, or one who waits alive on the next shore, asks for (to point, to warn, to nudge, and a warning with a crab's claws) and does not get shown within `asked_wait_s` SHALL be heard by that player as `no_id`, `asked_no_db` softer, and by nobody else. What else a crab does SHALL NOT be.
- A press on a choice of a set piece that asks for what the player has not got, and one that asks a trader with nothing in hand, SHALL be heard as `refuse` and not as a press, once for each press.
- This and the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, on the tide's sand
- **GIVEN** one offline player with a jug in hand and a sheet of nylon, on sand that the tide covers
- **WHEN** they press three times within a second
- **THEN** the row says that the tide comes up here, and `refuse` is heard once
- **AND** a press that sets something up makes no such sound

#### Scenario: Solo, an empty drying line
- **GIVEN** one offline player with empty hands beside a drying line with nothing on it
- **WHEN** they press
- **THEN** `refuse` is heard, and with a raw fish in hand it is not

#### Scenario: Solo, two noes at once
- **GIVEN** one offline player worn out over the deep, with a sheet of nylon in hand and a jug
- **WHEN** they press, and crouch to dive within the same second
- **THEN** the row says that a still goes on dry land and then that they are too tired to go under, and `refuse` is heard once

#### Scenario: Solo, no dead to ask
- **GIVEN** one offline player
- **WHEN** they play a run and die
- **THEN** nothing is asked for from beyond, and no `refuse` is heard for it

#### Scenario: A guest asks too soon
- **GIVEN** a dead guest whose mark everybody has just seen
- **WHEN** they point again at once
- **THEN** half a second later the guest hears `refuse`, softer than a living player's, and the host hears nothing

#### Scenario: A crab snaps at nothing
- **GIVEN** a dead player who walks as a crab, with no threat near
- **WHEN** they put up their claws to warn
- **THEN** they hear `refuse` half a second later, and with a threat there they do not

### Requirement: The last strength in the water is heard
- While its own player is in the water of a crossing, a peer SHALL hear `winded_id` once as the strength they have left falls to `drown_lead_s` seconds, the same number the row on the screen goes by, and once more each time they are in the water again. It SHALL NOT come within `splash_s` of their falling in. It SHALL go before every warning that waits its turn, and SHALL NOT be heard any more once they are out, down or afloat without strength.
- In the water of a crossing, and for `splash_s` after it, `tired_id` SHALL NOT be heard. Whoever is still worn out after that SHALL hear it by its own rules, and not over the dark screen of a landing.
- Whoever joins a run, or comes back to one, in the water with less than `drown_lead_s` left SHALL hear `winded_id` as soon as `settle_s` is over. How tired they were before they came SHALL make no sound.
- Whoever floats without strength (a life vest), or is down or dead, SHALL hear neither. No friend SHALL hear another's.

#### Scenario: Solo, down to the last drop
- **GIVEN** one offline player who falls off the raft with all their strength
- **WHEN** they swim until it is gone
- **THEN** `out_of_breath` is heard once, eight seconds before the end, and no `tired_low`

#### Scenario: Solo, in again
- **GIVEN** that player back aboard and rested
- **WHEN** they fall in once more and run out of strength
- **THEN** `out_of_breath` is heard again

#### Scenario: Solo, a shark and then the last strength
- **GIVEN** one offline player in the water who has just been bitten, with two warnings waiting their turn
- **WHEN** they get down to eight seconds of strength
- **THEN** `out_of_breath` is the next warning heard
- **AND** if they climb out before its turn, it is not heard at all

#### Scenario: Solo, ashore and worn out
- **GIVEN** one offline player with little strength left in the water
- **WHEN** the crossing ends and the screen goes dark
- **THEN** `tired_low` is not heard until the screen is clear, and then once

#### Scenario: Solo, with a vest
- **GIVEN** one offline player who wears a life vest
- **WHEN** they swim with no strength left
- **THEN** neither sound is heard

#### Scenario: A guest in the water
- **GIVEN** a host on the deck and a guest in the water
- **WHEN** the guest has under eight seconds left
- **THEN** the guest hears `out_of_breath` once, and the host does not

#### Scenario: Back in the water
- **GIVEN** a guest whose line dropped while they were in the water
- **WHEN** they come back to the run with seven seconds of strength left
- **THEN** they hear `out_of_breath` once, two seconds after

### Requirement: A friend's drink is a swallow
- When one player drinks what another holds out to them, each peer near SHALL hear `sip_id` from the one who drinks, once, as the cup reaches their hands, and `mate_db` softer if its own player is neither of the two. It SHALL NOT be heard as a thing handed over, nor with the drinker's own meters' cue.
- When the two are further apart than a hand reaches, `thrown_id` SHALL be heard first, from whoever threw it.
- What is taken into the bag and not drunk SHALL be heard as handed over, as ever.

#### Scenario: Solo, one's own cup
- **GIVEN** one offline player with a cup of water
- **WHEN** they drink it
- **THEN** `drink_gulp` is heard once, and no `hand_over`

#### Scenario: Three round one cup
- **GIVEN** three players together, one of them thirsty and with a full bag
- **WHEN** another holds out a cup to them
- **THEN** each hears `drink_gulp` once, and the third hears it softer, and no second one for a friend who drinks beside them

#### Scenario: From four tiles off
- **GIVEN** a host with a full bag, and a guest with a cup four tiles away
- **WHEN** the guest throws it to them
- **THEN** both hear `throw_out` and then `drink_gulp`

### Requirement: A house that does not answer is told
As the invite window writes that nobody answers, because the house it called last has not for as long as it rings (`HostCalls.OFTEN_FOR_S`), it SHALL say so with `no_answer`, once for that call, whether it is in sight or not. A house called before that one, and one of which the window says something else (it has this house's own address), SHALL make no sound. The call as it starts and a friend who comes in SHALL make no sound of the window's own.

#### Scenario: Nobody home
- **GIVEN** a host who pasted a friend's message and went to look at something else
- **WHEN** three minutes go by with no answer
- **THEN** `no_answer` is heard once, and not again while the house is still called

#### Scenario: Two friends called
- **GIVEN** a host who pasted one friend's message and, a minute later, another's
- **WHEN** neither of them answers
- **THEN** `no_answer` is heard once, as the window says it of the second

#### Scenario: Solo, nobody to call
- **GIVEN** one offline player
- **WHEN** they play a run
- **THEN** there is no such window and no such sound

## MODIFIED Requirements

### Requirement: Low-thirst cue
`thirst_low` SHALL play when the player's thirst falls to 25 or less, the step at which the Sed bar starts to pulse. It SHALL play again only after thirst has risen above 30 and fallen to 25 again. A player first seen at 25 or less is not warned until thirst has been above 30. It SHALL be one of the warnings of "Trouble is heard before it is read" and wait its turn with them, after the sun's and before hunger's. It SHALL be written as "Boca seca" ("Dry mouth") for whoever reads the sounds.

#### Scenario: Solo low thirst warns once
- **GIVEN** a solo player, offline, whose thirst is 26
- **WHEN** thirst falls to 25, then to 10
- **THEN** `thirst_low` plays once, with its words
- **AND** after a coconut raises thirst to 40, a later fall to 25 plays it again

#### Scenario: Solo, thirsty and hungry at once
- **GIVEN** one offline player
- **WHEN** their thirst and their hunger fall under 25 in the same moment
- **THEN** `thirst_low` is heard, and `hunger_low` `gap_s` later

### Requirement: Trouble is heard before it is read
- This peer SHALL hear its own player's thirst fall to `thirst_low_at` and their hunger, health and energy to `low_at`, once each until that meter has been over `rearm_above` (for thirst `thirst_rearm_above`); the start of a sunstroke; the breath running out in the water ("The last strength in the water is heard" has the crossing's); the start of the statuses listed in `alarm_sounds.tres` and the end of those it can cure; and a theft from their bag.
- Two of these warnings SHALL be at least `gap_s` apart, the worst first: health, breath, the sun, thirst, hunger, tiredness. The last strength in the water of a crossing SHALL go before them all.
- Every peer SHALL hear a player fall, die and get up: its own at full level, a teammate's from their side and at no loss for distance. While its own player is on their last stand the loop `last_stand` SHALL be held, and stop as they are up or dead.
- Every peer SHALL hear `night_near` once as dusk begins.
- What was so when the run was joined or gone on with SHALL make no sound, a death or an arrest of the last sitting among it.
- The death that ends a run SHALL be heard too, solo and on the host, and nothing of the summary SHALL be heard over its bells ("A run's end is told in order").

#### Scenario: Solo, hungry
- **GIVEN** one offline player
- **WHEN** their hunger falls to 24, rises to 30 and falls to 20
- **THEN** `hunger_low` is heard once

#### Scenario: Solo last stand
- **GIVEN** one offline player who goes down
- **WHEN** the last stand begins and they get up in time
- **THEN** `self_down` is heard, the loop beats while it lasts, and `back_up` is heard at its end

### Requirement: Sounds are data
Every sound the game plays SHALL be listed by id in one sound bank content file, with its audio file, bus (Efectos, Ambiente or Música), level, loop flag, random pitch spread and shortest repeat interval. The cue thresholds of the motor's swell and the thunder's interval SHALL live in the same file, and those of the body's warnings in `alarm_sounds.tres`. Every id SHALL resolve to a tracked audio file, and every loop's file SHALL loop. Adding, replacing or retuning a sound SHALL edit only content data and the credits, never a script.

#### Scenario: Every id resolves
- **WHEN** the verification checks run
- **THEN** each of the fifteen ids resolves to a tracked audio file that loads:
  - `sea`, `wind`, `night` and `patrol_motor` (loops);
  - `pickup`, `hurt_hit`, `hurt_big`, `hurt_drain` and `use_done`;
  - `thirst_low`, `raft_hit`, `loudhailer`, `thunder`, `arrival` and `compass_rattle`.
- **AND** the four loops load as looping streams and the rest do not

#### Scenario: Swapping a sound is a data change
- **WHEN** a designer replaces the `raft_hit` file with a CC0 recording
- **THEN** only the sound bank entry, the new file and the credits change, and no script is edited

#### Scenario: A missing file fails the checks
- **GIVEN** a bank entry whose file does not exist
- **WHEN** the verification checks run
- **THEN** they fail and name the id

### Requirement: Bodies and heavy things are heard
Every peer near SHALL hear, from its place: a player going under and coming up; a player lying down to rest; a thing handed from one player to another, but for a drink that is drunk out of the hand ("A friend's drink is a swallow"); a heavy find lifted, scraping each stretch it is dragged, and dropped, but for one that leaves the hands because it went in a build or a boatman took it ("A heavy find goes in with its weight"); a branch cut in the mangrove, a flare thrown and a net falling on an animal. What a peer sees for the first time SHALL make no sound.

#### Scenario: Solo, under a drone
- **GIVEN** one offline player swimming
- **WHEN** they dive for half a second and come up
- **THEN** `dive_under` and then `come_up` are heard, once each

### Requirement: What friends do together is heard
- When the host lets a player throw something to another, each peer SHALL hear the throw (`throw_id`) from the giver, and then `toss_caught` from whoever caught it when it has flown there, or `toss_missed` from whoever was busy, `missed_after_s` after the throw. Whoever was hit SHALL have nothing to say before that. The pick-up sound SHALL NOT be heard for what was caught, nor a tool breaking for one thrown on its last use. A drink that is drunk as it gets there SHALL NOT be heard as caught ("A friend's drink is a swallow").
- Each peer SHALL hear a hand game from whoever it concerns: `hand_dare`, `hand_count` as each round begins, `hand_shown` when both hands are, and at the end `hand_lost` from the loser or `hand_draw`. That a player has chosen SHALL NOT be heard.
- What two others do SHALL be `others_db` softer than what the listener is part of.
- When somebody joins a run already going, everybody SHALL hear it, however far away: `stowaway` when they turn up aboard, else `tun_tun`.
- Nothing in the game hears these sounds. They write nothing to the session, and add no synced property or RPC.

#### Scenario: A coconut for somebody asleep
- **GIVEN** two players 5 tiles apart, one of them asleep
- **WHEN** the other throws them a coconut
- **THEN** the throw is heard at once, and `toss_missed` a third of a second later, from the side of the sleeper

#### Scenario: Whose turn it is
- **GIVEN** two players side by side
- **WHEN** one dares the other, they draw once and then one wins
- **THEN** `hand_dare`, `hand_count`, `hand_shown`, `hand_count`, `hand_shown` and `hand_lost` are heard, in that order

#### Scenario: Solo, nobody there
- **GIVEN** one offline player
- **WHEN** they try to throw something or to dare anybody
- **THEN** none of these sounds is heard

### Requirement: A screen answers
- A screen SHALL be able to say one of eleven things (`MenuSoundTuning.Said`: refused, no answer, kept, dropped, called, left, done, taken, back, aboard, knocked) and the one listener SHALL play its sound from `game/resources/menu_sounds.tres`, once, in place of the press that led to it. A knock is no answer to a press and takes the place of none ("Whoever cannot come in is heard to knock"). With no listener nothing SHALL happen.
- Refused SHALL be said for an address that is none, nothing to paste, a key the game keeps, an oficio still locked, a keepsake or a rank that cannot be had or given back, a raft's name that cannot be paid for, a choice of a place that asks for what the player has not got, an ask to a trader with nothing in hand, a run that cannot be kept, a router that does not open the port and a host that could not start. A join that fails SHALL be `no_answer`, or `line_dropped` when the host was reached and lost, or refused when what was typed is nobody's name or no address, and when the host has another version or another build of the game; a full party SHALL be `no_answer`, and so SHALL a friend's house that does not answer ("A house that does not answer is told"). A port that opens SHALL be `keepsake_pick`, a key taken `ui_toggle` and one left as it was `ui_back`. Aboard SHALL be said by a guest who goes to the boat from their summary, and is `seat_in`.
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

### Requirement: What another sound tells is not told again
What a peer's own player gains SHALL NOT be heard with the bag's `pickup`, nor with the meters' `use_done` or `morale_up`, when a sound of the moment itself tells it: something thrown that they caught, a drink from a friend's hand, a pitch they let by, an out, a hit they batted or pitched, a deal, and what the coast guard's station gave them. That SHALL hold for one gain of the bag and for `TOLD_S` after the word of it, so that a guest whom the word and the gain reach at two times hears one sound. What is picked up after that SHALL be heard as ever. It SHALL hold for the player's own gains while the screen still shows the friend they watch.

#### Scenario: A catch and then a find
- **GIVEN** a player who has let a pitch by and has the coconut
- **WHEN** they pick up a piece of cloth right after
- **THEN** `toss_caught` is heard for the first, and `pickup` for the second

#### Scenario: Set ashore while watching a friend
- **GIVEN** a guest who was rowed away with little to drink, and watches the host
- **WHEN** they are set ashore, and what they drank reaches them a moment after the word of it
- **THEN** they hear `out_of_gas` and `put_down`, and no `use_done`

#### Scenario: Solo, one's own cup
- **GIVEN** one offline player who drinks from their own bag
- **WHEN** their thirst rises
- **THEN** the meters are heard as ever: nobody's hand told of it

### Requirement: A deal is one sound
While something is in the player's hand, the press that asks a trader for a row SHALL NOT be heard: the answer is, `trade_done` or `refuse`. With nothing in hand nobody is asked, the window says so, and `refuse` SHALL be heard in place of the press. What a deal or a gift gives SHALL NOT be heard with `pickup` nor with the meters' cues. Only whoever made the deal SHALL hear it.

#### Scenario: Solo, a deal, a no and an empty hand
- **GIVEN** one offline player at a trader's panel
- **WHEN** they press for a row they can pay, then for one they cannot, and then with nothing in hand
- **THEN** `trade_done`, `refuse` and `refuse` are heard, one for each press

#### Scenario: A guest's deal
- **GIVEN** a guest at a trader's panel
- **WHEN** the host agrees to the deal
- **THEN** the guest hears `trade_done` alone, and the host hears nothing of it

### Requirement: A no to lying down is heard
A player whose press to rest or to deal the dominoes is answered with one of `no_rest_notes` SHALL hear `no_rest_id`, each time. The note that nobody sleeps at sea SHALL be one of them. A note that tells how a rest ended SHALL NOT be heard as a no, nor one told to a player who is still lying down, nor one that has no words for this player now (whoever is down or in the guard's hands).

#### Scenario: Solo, twice at the wrong hour
- **GIVEN** one offline player at an hour that is neither night nor siesta
- **WHEN** they ask to lie down, twice
- **THEN** `refuse` is heard twice

#### Scenario: Solo, what gets a sleeper up
- **GIVEN** one offline player asleep
- **WHEN** thirst or the hurricane wakes them, with the same line that would deny them a rest
- **THEN** `refuse` is not heard

#### Scenario: Solo, on a crossing
- **GIVEN** one offline player on the raft at sea
- **WHEN** they press the rest key
- **THEN** `refuse` is heard with the line that says why

#### Scenario: Solo, in the guard's hands
- **GIVEN** one offline player who is caught, by day
- **WHEN** they press the rest key
- **THEN** nothing is written and nothing is heard
