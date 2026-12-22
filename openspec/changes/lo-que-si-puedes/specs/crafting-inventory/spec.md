## MODIFIED Requirements

### Requirement: A full bag says so
Over a thing that would put an item in the player's bag, the prompt SHALL add a row while the bag has no room for it: "No te cabe: suelta algo." for the slots, "Pesa mucho: suelta algo." for the weight. Clean water drawn in cups (a well, the quarry's pit, a rain catcher, a still) is then drunk on the spot by a thirsty player, with the cup's effect and one cup spent, and the row says "No te cabe: lo bebes aquí."; the pool's never is. A thing the bag has no room for gives up the button to anything else within reach that the player can use, whatever the priority or the distance of either; alone, it keeps its prompt and its row. One offline player is the same.

#### Scenario: Solo with every slot taken
- **GIVEN** one offline player with no free slot beside a rope on the ground
- **WHEN** the prompt is drawn, then they press
- **THEN** it reads "No te cabe: suelta algo." under the rope's name, and the rope stays where it lies

#### Scenario: Solo dying of thirst at the well
- **GIVEN** one offline player with no free slot and thirst 40 at the lighthouse well
- **WHEN** they hold interact
- **THEN** their thirst is 70, no cup is in the bag and the bucket has gone down

#### Scenario: The pool is not for that
- **GIVEN** one offline player with no free slot and thirst 10 at the hotel's pool
- **WHEN** they hold interact
- **THEN** nothing is drawn and nothing is drunk

#### Scenario: Solo, a log in the raft's site
- **GIVEN** one offline player with a full bag, standing nearer to a log on the ground than to the raft's site it lies in
- **WHEN** they look at the prompt and hold interact
- **THEN** it names the raft's site, and the raft gets built
