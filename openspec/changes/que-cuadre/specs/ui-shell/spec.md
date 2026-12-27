## ADDED Requirements

### Requirement: One lookout and one fire
Of the jobs for free hands ashore, watching the patrol boat SHALL be told only to the last hand of the party who is on their feet, by their place in it, and never while a squall holds the boat in port; the fire that draws the guard only to the first who is. The others are told the rest of the jobs. With exactly 1 player, offline, neither is told, as before.

#### Scenario: Two friends wait for the dark
- **GIVEN** two friends by day beside a ready raft, with a patrol boat out
- **WHEN** they stand with free hands
- **THEN** one of them is told to watch the boat and the other to light the fire, and no job of the two is told to both

#### Scenario: One of them lies down until dark
- **GIVEN** the same two, and Papo lying down
- **THEN** Yuni is told of the boat and of the fire

#### Scenario: A squall
- **THEN** nobody is told to watch the boat

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline
- **THEN** they are told of drinks, spares and food

### Requirement: One sentence on every screen
A sentence a player says of their own body SHALL be the same over their head on every screen: what the host counts as said by a player is taken by the others once that player has nothing left to say on their screen, where a sentence may wait for another to end or for a window to close. A player who joins a run that has been going on SHALL begin each set of sentences where the friend who has said most of it is, or the next place that is no friend's last sentence, and not at its start, except for hints that are said a given number of times a run; the friends who were there count them from the same place at once. A player who comes back goes on with their own count. With exactly 1 player, offline, nothing changes.

#### Scenario: The host's word comes while Yuni speaks
- **GIVEN** Yuni saying that she is thirsty, on her screen and on Papo's
- **WHEN** the host's counts arrive at Papo's
- **THEN** the sentence over her head stays the one she is saying

#### Scenario: Papo has a window open
- **GIVEN** Papo looking in his bag as Yuni complains of thirst on her screen
- **WHEN** he closes it and reads her sentence
- **THEN** it is the same one

#### Scenario: Papo joins on the third cay
- **GIVEN** a run in which Yuni has complained of thirst three times
- **WHEN** Papo joins and is thirsty too
- **THEN** he does not say what she has just said
