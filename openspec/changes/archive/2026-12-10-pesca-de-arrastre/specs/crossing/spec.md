# Spec Delta

## ADDED Requirements

### Requirement: Stern line
A crossing on a shared deck SHALL have a hand line at its stern, aboard at the start. A rider aboard and untied who carries an item with the line-fishing capability pays it out with a held action (1 s); it then trails until the crossing ends or it parts. The host rolls 1 or 2 bites a crossing (the tuning's range), apart from each other and from the crossing's ends, without taking a draw from the crossing's own generator. A bite while the line trails is called on every rider's HUD and waits the bite window (6 s) for a rider to take the line; otherwise the fish is gone and the line still trails. A bite while the line is aboard passes unseen. With a fish on, a rider holding interact at the line reels and one who lets go eases; the fish rests and runs in turn, starting with a rest. Reeling during a rest brings the fish in; reeling during a run brings nothing in and loads the line; easing unloads it, and during a run the fish takes a little back. A line loaded to the top parts: the fish is lost, the line item loses the tuning's uses and the line is aboard again. A fish brought all the way in is landed: the tuning's catch (2 raw fish) goes to the rider who landed it and the line item loses 1 use. A fight longer than the tuning's limit is lost. Boards and swimmers have no line. The host owns the line's state and sends it with the play state; every number is data (`troll_tuning.tres`). Solo: one rider pays out, reels and eases alone; the trailing line needs no hand.

#### Scenario: Solo lands a fish
- **GIVEN** one offline rider on a raft with a fishing line, the line paid out, and a bite at 10 s
- **WHEN** they take the line, hold interact while the fish rests and let go while it runs
- **THEN** the fish is landed, 2 raw fish are in their inventory, the fishing line has 1 use less and the line still trails

#### Scenario: Solo reels through the runs
- **GIVEN** the same bite
- **WHEN** they hold interact without letting go
- **THEN** the line parts, no fish arrives, the fishing line has 3 uses less and the line is aboard

#### Scenario: Nobody answers
- **GIVEN** the line trailing and a bite
- **WHEN** 6 s pass with no rider at the line
- **THEN** the fish is gone and the line still trails

#### Scenario: No line, no fishing
- **GIVEN** a rider who carries nothing that line-fishes
- **WHEN** they stand at the stern
- **THEN** the line is not offered to them

### Requirement: Blood in the water
A landed fish SHALL draw a shark through the crossing's shark passes: the host adds a shark pass the tuning's delay (8 s, never less than the shark's warning lead) after the landing, and calls off any pass of the plan that was still to come and not yet warned. No pass is added while a fin already circles, when the tuning's count for the crossing (1) is spent, or when the crossing would end first. The added pass is warned, shooed and resolved exactly as a pass of the plan. It is appended after the plan's sorted beats on every peer, so the indexes that name fins, shooed passes and taken flotsam do not move; a joiner's snapshot keeps the same order.

#### Scenario: Solo draws a shark where none was coming
- **GIVEN** a plan with no shark pass and a fish landed at time T
- **WHEN** the crossing runs on
- **THEN** a fin is warned before T + 8 s and the pass strikes the raft at T + 8 s unless it is shooed

#### Scenario: The plan's shark comes sooner
- **GIVEN** a plan with a shark pass at 70 s and a fish landed near 15 s
- **WHEN** the crossing runs to 80 s with the new fin shooed
- **THEN** the pass at 70 s never showed a fin or struck, and the raft took no shark hit

#### Scenario: Host and client agree on the new pass
- **GIVEN** a host and a client on one raft
- **WHEN** the host draws a shark
- **THEN** the client's plan holds the same pass at the same index and shows its fin
