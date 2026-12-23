## ADDED Requirements

### Requirement: The raft's ropes
A shared vessel SHALL have four ropes, one near each corner of its deck, slack when it leaves. A rider aboard and not tied down pulls one by standing at it and holding interact: it comes tight in 8 s of one rider's pulling, or 3 s while two or more pull it, and what was pulled stays pulled. Each tight rope takes a tenth off the next hit on the vessel by a rock, debris, a shark or a squall, and that hit leaves every tight rope slack. Leaks and swells pass them by. A broken vessel's ropes are slack; a board has none. The host decides; every peer, and one who joins at sea, sees each rope as it is, and reads a line when the ropes took part of a hit. With exactly 1 player, offline, the same.

#### Scenario: Solo pulls one before the squall
- **GIVEN** a 1-player raft crossing at integrity 100 with a squall hitting at 12 s
- **WHEN** the player pulls a rope for 8 s and ties down
- **THEN** the raft is at 73 after the hit, the row says the rope held, and the rope is slack

#### Scenario: Two on one rope
- **GIVEN** two riders on a raft
- **WHEN** both pull the same slack rope for 3 s
- **THEN** it is tight

#### Scenario: Four tight ropes
- **GIVEN** four riders on a raft at 100 with its four ropes tight
- **WHEN** a hit of 20 lands
- **THEN** the raft is at 88 and the four ropes are slack

#### Scenario: Solo leaves them alone
- **GIVEN** a 1-player raft crossing at 100 whose player never pulls a rope
- **WHEN** the squall hits
- **THEN** the raft is at 70, as ever

## MODIFIED Requirements

### Requirement: Free hands are told a job
A rider who has stood aboard, untied, on their feet, holding nothing down and not on watch, with nothing on their line row for `job_quiet_s` (8 s), SHALL read on that row one job nobody is at, for `job_show_s` (5 s): the paddle, if they have a vessel afloat to paddle, the watch at the bow, the hand line at the stern if they carry something that line-fishes and the line is aboard, or the ropes while one is slack. Each job is named at most once a crossing, and no more in that sitting of the game once the reader has done it. Riders in even places of the crew are told of the paddle first, then the bow, then the line; those in odd places the other way round. The first two hear of the ropes last, the third and the fourth first. Every other line comes before it, and it leaves when the job is taken. While it names the bow, a ring opens round the bow's mark on that rider's screen. Each peer does this for itself; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a quiet sea
- **GIVEN** one offline rider with a fishing line on a raft crossing with no beats
- **WHEN** 80 s pass and they do nothing
- **THEN** the row has named the paddle, the watch, the line and the ropes, once each

#### Scenario: Solo, a fin interrupts
- **GIVEN** one offline rider reading of the paddle
- **WHEN** a fin is called
- **THEN** the fin's line has the row

#### Scenario: Solo, already a lookout
- **GIVEN** one offline rider who has stood watch on an earlier crossing of this sitting
- **WHEN** the next crossing is quiet
- **THEN** the watch is not named again

#### Scenario: Two idle friends
- **GIVEN** four riders with fishing lines and a quiet sea
- **WHEN** the first two have been idle for 8 s
- **THEN** the first reads of the paddle and the second of the line

#### Scenario: The third and the fourth
- **GIVEN** the same four riders
- **WHEN** the last two have been idle for 8 s
- **THEN** both read of the ropes
