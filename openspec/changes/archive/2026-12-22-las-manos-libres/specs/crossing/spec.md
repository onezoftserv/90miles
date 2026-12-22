## ADDED Requirements

### Requirement: Free hands are told a job
A rider who has stood aboard, untied, on their feet, holding nothing down and not on watch, with nothing on their line row for `job_quiet_s` (8 s), SHALL read on that row one job nobody is at, for `job_show_s` (5 s): the watch at the bow, or the hand line at the stern if they carry something that line-fishes and the line is aboard. Each job is named at most once a crossing, and no more in that sitting of the game once the reader has done it. Riders in even places of the crew are told of the bow first, those in odd places of the line. Every other line comes before it, and it leaves when the job is taken. While it names the bow, a ring opens round the bow's mark on that rider's screen. Each peer does this for itself; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a quiet sea
- **GIVEN** one offline rider with a fishing line on a raft crossing with no beats
- **WHEN** 80 s pass and they do nothing
- **THEN** the row has named the watch once and the line once

#### Scenario: Solo, a fin interrupts
- **GIVEN** one offline rider reading of the watch
- **WHEN** a fin is called
- **THEN** the fin's line has the row

#### Scenario: Solo, already a lookout
- **GIVEN** one offline rider who has stood watch on an earlier crossing of this sitting
- **WHEN** the next crossing is quiet
- **THEN** the watch is not named again

#### Scenario: Two idle friends
- **GIVEN** four riders with fishing lines and a quiet sea
- **WHEN** the first two have been idle for 8 s
- **THEN** the first reads of the bow and the second of the line
