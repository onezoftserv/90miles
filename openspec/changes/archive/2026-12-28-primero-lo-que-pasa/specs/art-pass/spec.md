## MODIFIED Requirements

### Requirement: Thoughts wait while something hunts
What a player thinks aloud in their turn (the weather, the island, the smell of the red tide, what a cave looks like) SHALL wait while something hunts them: an animal within 7 tiles that chases, circles, stalks, strikes, rises off its nest or stands at bay, the crabs of a raid that is out or guards who search or chase, wherever these are on their island, or a shark that was called at sea. Whoever has the news keeps it until the hunt is over: what is no longer so by then is not said, and which way a thing lies is worked out as it is said. What waited behind another line as the hunt began waits 15 s at most and is then not said; a talk opened meanwhile holds it back as well (ui-shell "Your own head waits its turn"). A line already up stays, but for one that does not warn as the hurricane comes in (ui-shell "Telling the hurricane"), and what is held back does not follow a player who leaves the island. What answers a deed or warns of a danger does not wait: the dangers of ui-shell "A danger does not wait for a talk" (the king tide, the way out of a flooding cave, the last tide, the hurricane's warning and its start, a hat that a squall takes within 15 s), that the hat is gone, and what a squall is good for while the guards are ashore. These are said in their turn, after the line that is up, but for the way out of a flooding cave, which is said at once, over it; and no hunt holds any of them back; that the hurricane has passed is a thought. With exactly 1 player, offline, the same.

#### Scenario: Solo, a dog in the way of a thought
- **GIVEN** a solo player, offline, chased by a wild dog
- **WHEN** they would remark on the island's sandbanks
- **THEN** nothing is said until the dog has let go, and then it is

#### Scenario: Solo, a squall that has come in meanwhile
- **GIVEN** a solo player, offline, with guards after them as the air turns heavy
- **WHEN** the guards give up once the squall is here
- **THEN** nobody says that it will rain

#### Scenario: Solo, the sea comes for the sand
- **GIVEN** a solo player, offline, on the sandbar of a king-tide run, a patrol searching the island
- **WHEN** it is 45 s to the king tide
- **THEN** they say so with the patrol there

#### Scenario: Solo, the hat
- **GIVEN** a solo player, offline, with a hat on, a squall warned and a wild dog after them
- **WHEN** the squall is 15 s away
- **THEN** they say that the wind will take it, dog or no dog

#### Scenario: Solo, a talk opened before the hunt is over
- **GIVEN** a solo player, offline, whose thought waits for the guards who search the island
- **WHEN** they open a talk with somebody and the guards give up
- **THEN** the thought is not said over the talk, and is said once the talk is closed, if it is still so

#### Scenario: Solo, the storm comes in on a hunt
- **GIVEN** a solo player, offline, on the hurricane's key with a wild dog after them
- **WHEN** the storm comes in
- **THEN** they say so with the dog there, at once if what they were saying warned of nothing, and once it has been read if it did
