## ADDED Requirements

### Requirement: The raft's ropes and the tow are heard
- While hands are on a rope of the raft, each peer aboard SHALL hear `rope_haul` from that rope, one pull each `haul_every_s`, or each `haul_together_s` with a second pair of hands; softer when the listener's own hands are not on it. Letting go and taking hold again SHALL NOT make the pulls come any sooner.
- A rope that comes tight SHALL be heard once (`rope_tight`), and again only after it has been at least half slack. A hit that the tight ropes took part of SHALL be heard with `ropes_held` as well as with its own sound, unless it breaks the raft.
- While a boat has the party's raft astern and is whole, `tow_creak` SHALL be heard `tow_after_s` after the start and then after a gap within `tow_gap_s`, drawn by each peer's own dice.
- The first sight of a crossing SHALL make none of these sounds. They write nothing to the session, add no synced property or RPC, and are the same solo and offline.

#### Scenario: Solo, one pair of hands
- **GIVEN** one offline player on a raft whose ropes are slack
- **WHEN** they pull one until it is tight, and then a squall hits
- **THEN** `rope_haul` is heard 6 or 7 times, `rope_tight` once, and `ropes_held` once with the squall's own blow

#### Scenario: Solo, the raft behind
- **GIVEN** one offline player who left in a boat with their raft in tow
- **WHEN** a minute passes, and then the boat breaks
- **THEN** `tow_creak` is heard 4 to 9 times, and not again

#### Scenario: Two on one rope
- **GIVEN** two riders
- **WHEN** both pull the same rope
- **THEN** its pulls come sooner than with one

### Requirement: What friends do together is heard
- When the host lets a player throw something to another, each peer SHALL hear the throw (`throw_id`) from the giver, and then `toss_caught` from whoever caught it when it has flown there, or `toss_missed` from whoever was busy, `missed_after_s` after the throw. Whoever was hit SHALL have nothing to say before that. The pick-up sound SHALL NOT be heard for what was caught, nor a tool breaking for one thrown on its last use.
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
