## ADDED Requirements

### Requirement: Everyone in their own clothes
Every person who stands on an island with a name of their own SHALL wear a head no other person, player choice or soldier wears, and no two people SHALL share both head and clothes. What they wear says who they are: the president of the Comité in a housecoat and rollers, the inspector in a plate cap and tie, the fisherman in a sailor's cap and white beard, the mechanic in overalls, the nurse in scrubs, the pitcher in his uniform. The heads and clothes carry no real brand, club, party or uniform, and Tu pinta does not offer them. They are drawing only: the same person trades, talks and walks as before, for one offline player as for four.

#### Scenario: Two neighbours side by side
- **GIVEN** the look files of every person
- **WHEN** their standing frames are read
- **THEN** no two are the same picture, and each named person's head is worn by nobody else

#### Scenario: A solo player meets the lady of the cay
- **GIVEN** one offline player on the sandbar of a run where she lives
- **WHEN** she is drawn, and then talks
- **THEN** the figure by her palm and the one in the talk panel wear her blue headscarf and her long dress

### Requirement: Clothes cut from a tracked outfit
The tool that draws the companions' heads SHALL also cut outfits from a tracked one by a recipe of master palette colours: colours swapped above and below the belt, pixels taken away, and pieces laid on the cloth or over it, each drawn once a facing and raised by the walk's bob. The crouch, swim and lying cells SHALL come from the pose rules, and a second run SHALL write the same bytes. It SHALL refuse a piece off the palette, a colour never drawn, and an outfit that covers the four cells the arms of a gesture take their cloth from.

#### Scenario: The recipe rebuilds the clothes
- **WHEN** the tool runs twice from the recipe with no pack present
- **THEN** both runs write the tracked outfits byte for byte

#### Scenario: A print over the sleeve's shades
- **GIVEN** a recipe whose shirt prints a stripe over the sleeve's shades
- **WHEN** the tool runs
- **THEN** it is refused, naming the outfit and the cell, and nothing is written
