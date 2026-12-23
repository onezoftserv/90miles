# Spec Delta

## MODIFIED Requirements

### Requirement: The six yachts
Each yacht SHALL be drawn at the size of the people who dive to it, in a 112×96 frame in the master palette, at least 80 px long: a wreck settled on the bottom, lying its own way, with weed up its side and with what it holds showing on deck while it is shut (a surfboard as tall as a person, a crate of cans, a toolbox, a furled sail, a rack of tanks, a box of flares); the same hull with its hatch forced and its goods gone once open; and a mast and a rail out of a bank of sand once buried. It SHALL lie in the water as every boat does: sorted with the bodies by its water line, cut there with the ripple on it, and see-through round a player or a creature behind it. No two hulls look alike and none carries a brand or a real country's flag. A painter in the repository draws them with no outside pack. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: Solo, each state is drawn
- **GIVEN** one offline player who opens three yachts
- **WHEN** the six are drawn
- **THEN** three show their open frame and three the bank of sand

#### Scenario: A solo player behind a yacht
- **GIVEN** one offline player swimming on the far side of a yacht
- **WHEN** it is drawn over them
- **THEN** it is see-through round them, and whole again when they swim round to its near side
