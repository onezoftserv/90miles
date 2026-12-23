## MODIFIED Requirements

### Requirement: A long thing answers along its length
A thing drawn along several cells SHALL be within reach from the nearest of the cells its picture covers, not from one point: the raft's building site, and the finished raft's work (its list, or the job laid on it), from anywhere on the raft as she is drawn, six tiles long and three deep, on whichever side of her cell and however many rows south of it she lies (art-pass "Raft site and raft"), and from a hand past any side of her; her work also from its work point's own spot. The launch stays at the raft's own cell. Where the raft's work comes before the launch (escape-routes "Raft work comes before the launch") the raft's own cell counts as the work's spot too. The prompt, the hold, the materials laid down and the work all use the same measure. Which of two things within reach is the nearer ("Interaction") SHALL be told from each thing's own spot, so what stands beside a long thing or under its far end gets the press of whoever stands at it. Exactly 1 player, offline, the same.

#### Scenario: Solo, at the raft's far end
- **GIVEN** one offline player carrying the first stage's materials, beside the end of the raft away from the water
- **WHEN** they hold interact
- **THEN** the prompt names the raft, the materials are laid down and the work goes on

#### Scenario: Solo, on the raft's deck
- **GIVEN** one offline player and a beached raft that will not sail, on a shore where she leans west on her own row, and on one where she leans east two rows south of her cell
- **WHEN** they stand anywhere on her picture, the deck's far side included, or half a tile past its edge
- **THEN** the raft's list has the button, and before she was built her site had it

#### Scenario: Solo, the raft's list from the bow
- **GIVEN** one offline player at the end of a beached raft away from its cell, on the side its work point is not on
- **WHEN** they press interact and walk one step along the raft
- **THEN** the raft's list opens and stays open

#### Scenario: Solo, at a palm under the raft
- **GIVEN** one offline player at the foot of a palm that stands two tiles along the raft's site
- **WHEN** they look at the prompt, and again a step nearer the site's cell with the palm behind them
- **THEN** the first names the palm and the second the raft

### Requirement: A heavy find already at the site
When a player presses at an unfinished build site or raft job to put in what they have, or chooses a job in the raft's list, every heavy find it still needs that lies within a hold's reach of it (of any spot along the raft, for the raft's site and jobs), in nobody's hands or in the presser's, SHALL go in too, the nearest first, as that player's deposit. It SHALL wait for that press or choice, and a find in another player's hands SHALL stay there. One offline player needs nobody else for it.

#### Scenario: Solo, the motor was there first
- **GIVEN** one offline player with two ropes who dragged an outboard up to the built raft
- **WHEN** they choose *Motor en la popa* in the raft's list
- **THEN** the ropes and the motor are in, and one press starts the work; a second motor out of reach and a drum beside the first stay where they lie

#### Scenario: Solo, a launch lays it back
- **GIVEN** a job that took a motor with a press
- **WHEN** the job ends unfinished
- **THEN** the motor lies by the raft again

#### Scenario: Somebody else's hands
- **GIVEN** two players at the job, one of them holding the motor it needs
- **WHEN** the other presses
- **THEN** the motor stays in its carrier's hands

#### Scenario: A client's press
- **GIVEN** a host and a client, and an outboard lying by the raft
- **WHEN** the client, with the ropes, chooses *Motor en la popa*
- **THEN** the job has all it needs on both peers and the motor is gone from both
