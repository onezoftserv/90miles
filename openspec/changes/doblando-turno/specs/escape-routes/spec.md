## MODIFIED Requirements

### Requirement: Number seven
The raft a party lands with at the hotel SHALL lie seventh in the row of pedal boats, with a number on it and its mooring rope on a hook. While it is hooked the host refuses to launch it, by any of the raft's routes, with nothing spent, and its launch point offers instead to unhook it: a hold of 6 s (data) by one player, with nothing in hand needed and no noise. The prompt says that it is number seven and hooked, and "Whom he means" and "The man of the pedal boats" say who may be looking. Everything else about the raft is as ever: it is mended, fitted, and its box and its stove are used. A hold let go of, or stopped by the man of the boats, begins again. By day there is a second way: while he sits there, a player who wears a wristband that is good ("The day passes" of `npcs-dialogue`) signs the raft out instead, whatever shows, a hold of 3 s (data) in front of him, which shows nothing itself. What the hold is for is settled as it begins, and the prompt says it: counting, while he sits there and talks to nobody and the hotel's cap is on, whatever is on the wrist; signing, while he does and the wristband is good; unhooking, while he is away or talking to somebody. A signing or a count ends, with nothing done, if he goes, somebody talks to him, or the wristband or the cap comes off, and a signing also when it strikes six. As a signing completes he gives them a life vest (`life_vest`, 1, once a stay; at their feet if it does not fit) and asks for the raft back before six. And a third: a player with the hotel's cap on counts the boats for him, a hold of 3 s (data) at the raft or at the board, says that there are six, because number seven does not pedal, and he strikes it off his list (flag `hotel:contada`, kept with a run that is put down). Either leaves the raft as free as the hook does, and signing marks besides that it was signed for (flag `hotel:firmada`, kept with a run that is put down). When it completes the raft is free for the rest of the run (flag `hotel:balsa`), on this island and on this island begun again, and a press that was held is over: a new one launches it. A raft that is built there, or that comes there after the flag, was never hooked. It is no turn of "Somebody has your raft": it sets none of that requirement's flags, and one run may have both. A raft left hooked when the party goes on by another way stays behind as any raft does ("A raft left behind is for sale on the next island"). With exactly 1 player, offline, the host is that player, and there is always an hour when nobody looks.

#### Scenario: Solo, at night
- **GIVEN** one offline player who lands at the hotel at half past three in the morning with a raft at 70 of 100
- **WHEN** they walk to it while the guard is at the other end of his round, hold for 6 s, and then hold the launch
- **THEN** the raft is free, it sails as any raft does, and nobody spoke to them

#### Scenario: Solo, still hooked
- **GIVEN** the same player before they unhook it
- **WHEN** they mend it, put a sail on it and press where a raft is launched
- **THEN** it is mended and has a sail, and the hold that begins is the hook's

#### Scenario: Solo, a raft of one's own making
- **GIVEN** one offline player who reached the hotel with the dolphins
- **WHEN** they build a raft at number 7's place
- **THEN** it can be launched as soon as it is done

#### Scenario: Solo, put down and taken up
- **GIVEN** one offline player who freed the raft and put the run down
- **WHEN** they go on with it
- **THEN** the raft lies in its place, free, and the hotel's things lie where they were laid

#### Scenario: Two hands on one hook
- **GIVEN** a host and a client who both hold at the raft
- **WHEN** the host's 6 s are up
- **THEN** the raft is free once, the client's hold ends, and neither is sailing

#### Scenario: Solo, signed out
- **GIVEN** one offline player with a wristband at eleven in the morning, beside the hooked raft and the man of the boats
- **WHEN** they hold for 3 s and then hold the launch
- **THEN** the raft is free, they have a life vest, and it sails as any raft does

#### Scenario: Solo, no wristband
- **GIVEN** the same player without one
- **WHEN** they hold at the raft
- **THEN** nothing is signed, he asks whether they lost their wristband and says who has more, and the next time that number seven is on his list

#### Scenario: Solo, off the list
- **GIVEN** one offline player with the cap on at three in the afternoon, beside the raft and the man of the boats
- **WHEN** they hold for 3 s and then hold the launch
- **THEN** the raft is free, there was no life vest, and it sails as any raft does

#### Scenario: Solo, working late
- **GIVEN** one offline player with the cap on at three in the morning, in the guard's light
- **WHEN** they hold for 6 s to unhook the raft
- **THEN** it is free, and he has called nobody: he asked whether they started today and, 6 s after it, for an errand of his

#### Scenario: Solo, a cap over a wristband, at the boats
- **GIVEN** one offline player with a wristband and the cap both on at ten in the morning, beside the raft
- **WHEN** they look at the prompt
- **THEN** it says to count the boats and not to sign
