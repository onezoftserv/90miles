## ADDED Requirements

### Requirement: The aunt's box, drawn
In a run with El encargo the box SHALL look as `docs/v2/art/el-encargo.md` shows: an overfull carton held by string and by a turn of blue nylon, with writing on its lid that is no letter, and nothing red on it. All that is ever seen of what is inside SHALL be a white feather and an eye, through the same hole and never at once, and neither tells what it is: the eye is not a hen's. Left alone, it SHALL now and then take the feather in, and at times look out, one way and the other and then at the player of that screen, before the feather comes back; by night it looks out each time, and its eye SHALL shine in the dark beyond a player's own light. With each cluck it hops, and where it cannot, tied or in the hands of two, its feather shakes. Once it has got to an island by itself it SHALL be seen to have, for the rest of the run: wet at the foot, its ink washed, sargasso hanging off a corner.

Whoever drags it SHALL be seen to hold the loose end of its nylon in a hand, whichever way they go, and each of two who carry it one of their own unless the box itself is in front of their hands, a line that crosses nobody's face and never ends in the air; and the head of whoever drags it SHALL not hide the feather. At sea its lid SHALL show over the hair of four riders and two companions, and whether it is tied SHALL be told by its outline, at 640×360, by day, at night and in fog: its rope stands off it on both sides, and a loose one slides a little with each roll of the raft where a tied one does not. One the sea took SHALL be seen in the water, as Felo's things are ("Felo, his sign and his things"), looking back at the raft. All of it is drawing: each peer plays it by itself but for the cluck, which is one for all, and it changes no place, no speed and no dice. With exactly 1 player, offline, the same.

#### Scenario: Solo, somebody is home
- **GIVEN** one offline player who stands by the box by day and touches nothing
- **WHEN** a minute goes by
- **THEN** the feather has gone in and come out again more than once, an eye has looked out at least once and ended looking at them, and at no moment were feather and eye seen together

#### Scenario: Solo, four ways
- **GIVEN** one offline player who drags the box north, south, east and west over sand
- **WHEN** the screen is captured at 640×360 in each
- **THEN** a blue line goes from the box to a hand of theirs, with that hand on its end, and over no face, and the feather can be seen in the four

#### Scenario: Four aboard, at night
- **GIVEN** four riders at night, with the box on the deck, once tied and once loose
- **WHEN** both screens are captured at 640×360
- **THEN** whoever looks at the two can say which is which, with the prompt for the lashings up

#### Scenario: Solo, an eye in the dark
- **GIVEN** one offline player at night on island 4, with the box five tiles off, out of their light, there by itself
- **WHEN** it looks out
- **THEN** its eye shines in the dark, looks one way and the other and then at them, and is gone

#### Scenario: Solo, it came on foot
- **GIVEN** one offline player whose box a swell took on the way to island 3
- **WHEN** they find it there, and again when it lies beside the raft on island 5
- **THEN** both times it has the sargasso on and its foot wet
