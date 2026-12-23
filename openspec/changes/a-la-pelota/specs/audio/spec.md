## ADDED Requirements

### Requirement: A game of ball is heard
- As a ball is pitched to a player with a stick, each peer SHALL hear `throw_id` from the pitcher. When it is let by and is in the batter's bag, each peer SHALL hear `caught_id` from the batter.
- A strike SHALL be heard from the batter when the ball is seen to be down behind them: `ball_falls_id`, and for the one that sends them out `struck_out_id` in its place. The stick's own swing SHALL be heard once, as any swing is.
- A batted ball SHALL be heard from the batter as the stick is seen to meet it: `foul_id`, `hit_id` or `homer_id`, one of them alone.
- Whoever catches it SHALL be heard with `ball_out_id`, in place of `caught_id`. A ball that comes to lie on the ground with nobody under it SHALL be heard from there with `ball_falls_id`, once. Another thing of that kind that already lay there, or is laid there later, SHALL NOT be taken for it.
- While a player is on the ground or fights not to be, `struck_out_id`, `homer_id` and `ball_out_id` SHALL NOT be heard. `ball_falls_id`, `hit_id` and `caught_id` are heard in their place.
- What the listener has no part in SHALL be `others_db` softer. A dead player SHALL hear it as the friend they watch does.
- Like all the sounds of this change, these write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, a stick and no pitcher
- **GIVEN** one offline player with a coconut in the bag and a stick in hand
- **WHEN** they swing at nothing
- **THEN** the swing is heard as before, and nothing of a game of ball

#### Scenario: Let by
- **GIVEN** a host and a guest, one with a stick in hand
- **WHEN** the other throws them a coconut and they do not swing
- **THEN** both peers hear `throw_out` and then `toss_caught`, once each, whoever pitched

#### Scenario: Three strikes
- **GIVEN** a player at bat
- **WHEN** they swing far too early three times
- **THEN** `coco_thud` is heard after the first and the second, and `strike_call` after the third

#### Scenario: A homer that falls on the sand
- **GIVEN** a player at bat, and nobody where the ball comes down
- **WHEN** they hit it clean
- **THEN** `throw_out`, `bat_homer` and `coco_thud` are heard, in that order, and `bat_crack` is not

#### Scenario: Out
- **GIVEN** a host who pitched and stands where the ball comes down
- **WHEN** the guest hits it
- **THEN** both peers hear `ball_out` once, and neither `toss_caught` nor `coco_thud`

#### Scenario: A friend on the ground
- **GIVEN** three players, one of them down
- **WHEN** another hits a homer
- **THEN** `bat_crack` is heard, and `bat_homer` is not

### Requirement: What another sound tells is not told again
What a peer's own player gains SHALL NOT be heard with the bag's `pickup`, nor with the meters' `use_done` or `morale_up`, when a sound of the moment itself tells it: something thrown that they caught, a pitch they let by, an out, a hit they batted or pitched, a deal, and what the coast guard's station gave them. That SHALL hold for one gain of the bag and for `TOLD_S` after the word of it, so that a guest whom the word and the gain reach at two times hears one sound. What is picked up after that SHALL be heard as ever.

#### Scenario: A catch and then a find
- **GIVEN** a player who has let a pitch by and has the coconut
- **WHEN** they pick up a piece of cloth right after
- **THEN** `toss_caught` is heard for the first, and `pickup` for the second

### Requirement: The launch with no gas is heard
- When the coast guard sets a taken player ashore, every peer SHALL hear `launch_id` in place of `free_id`, wherever they are, from the side where that is: `launch_db` for a friend, and at full level for oneself. Two who are set ashore within `one_moment_s` SHALL be one launch. Whoever is given a bag of food SHALL hear `jabita_id` `jabita_after_s` later, and nobody else SHALL.
- When the station sends the whole party back, every peer SHALL hear `launch_id` once, `launch_after_s` after they land, and `jabita_id` after it.
- As a player is rowed away, nothing more than the boat's own `rowed_off_id` SHALL be heard.
- Whoever gets free in any other way SHALL be heard with `free_id` as before. Right after the scene of a capture that MAY be up to `one_moment_s` later.

#### Scenario: Solo, sent back from the station
- **GIVEN** one offline player who is caught on a cay
- **WHEN** the scene ends and they are back at the first cay with the cook's bag
- **THEN** `take_away`, `out_of_gas` and `put_down` are heard, in that order and once each, and neither `guard_free`, `pickup` nor `use_done`

#### Scenario: A friend set ashore
- **GIVEN** a host, and a guest who was rowed away
- **WHEN** the launch has no gas and leaves the guest on the beach with a bag of food
- **THEN** both hear `out_of_gas` once, the guest hears `put_down` after it, and nobody hears `guard_free`

#### Scenario: Twice on one island
- **GIVEN** a player who was set ashore on this island before
- **WHEN** they are set ashore again, with no bag of food
- **THEN** `out_of_gas` is heard, and `put_down` is not

### Requirement: A deal is one sound
While something is in the player's hand, the press that asks a trader for a row SHALL NOT be heard: the answer is, `trade_done` or `refuse`. With nothing in hand nobody is asked, and the press SHALL be heard. What a deal or a gift gives SHALL NOT be heard with `pickup` nor with the meters' cues. Only whoever made the deal SHALL hear it.

#### Scenario: Solo, a deal, a no and an empty hand
- **GIVEN** one offline player at a trader's panel
- **WHEN** they press for a row they can pay, then for one they cannot, and then with nothing in hand
- **THEN** `trade_done`, `refuse` and `ui_press` are heard, one for each press

#### Scenario: A guest's deal
- **GIVEN** a guest at a trader's panel
- **WHEN** the host agrees to the deal
- **THEN** the guest hears `trade_done` alone, and the host hears nothing of it

### Requirement: A finger's choice is heard as a key's
On a phone, a tap that does what is lit in a window of choices SHALL be heard as the interact key is: with the press, or with nothing where what it does has its own sound.

#### Scenario: Solo, a question and a locker
- **GIVEN** one offline player on a phone
- **WHEN** they tap the lit answer to a question, and then the lit row of a locker
- **THEN** `ui_press` is heard for the first, and `pickup` alone for the second
