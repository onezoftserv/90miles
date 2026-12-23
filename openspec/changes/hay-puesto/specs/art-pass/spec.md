## ADDED Requirements

### Requirement: The passengers and the pig
The three passengers SHALL be drawn as the game's people are (`docs/ART_RULES.md`), as `docs/v2/art/hay-puesto.md` shows, each with a head nobody else has and an outfit that tells them apart at a glance: the man with the pig in a straw hat and an undershirt, with a rope over his shoulder; the man who knows, grey and with a short beard, in a captain's cap two sizes up that rests on his ears, an open blue jacket and his hands behind his back; and the groom, who is the man of the wedding on the beach in that same suit, with the tie undone, a flower and one shoe. Each SHALL sit on the ground in a way of his own (an arm over the pig; leaning back and then a finger up; his back to everybody, looking over one shoulder and the other), stand, sit aboard and swim, and the groom rows on his feet; the bride of that same wedding stands and laughs, her mouth open, both eyes shut and a hand on her side, and does neither when somebody is missing. By the arrow whoever waits SHALL hide neither its board, nor its paper, nor El amarillo, and at night the circle of El amarillo's lantern SHALL hold them too; it is drawing only, as the lantern is. The party box SHALL be a white cardboard box, open, with cake, a croquette and macaroni salad to be seen in it, and nothing written on it. The pig SHALL be own work, as `docs/v2/art/hay-puesto-puerco.md` shows, black and white, a tile and a half long and one high, in five poses of two frames each: lying down, standing, nervous (on his feet with his ears back, and in the air), scratched (one eye closed) and swimming with his snout up. Aboard he lies for as long as he is calm. He wears no price, no ribbon and no mark. At 640×360 the nervous pose SHALL be told from the others without its sound, by day, at night and in fog. The looks change nothing in the simulation and are the same with 1 player.

#### Scenario: Solo at the paddle
- **GIVEN** one offline player at the west paddle with the pig aboard, a companion seated and Felo's chair on the deck
- **WHEN** the screen is captured with the pig calm and with the pig nervous, by day and at night
- **THEN** both can be told apart, no face is covered by another figure, and the paddle's point can be seen

#### Scenario: Solo, by the arrow
- **GIVEN** one offline player who lands on 24 islands where a passenger waits
- **WHEN** the screen is captured from the raft
- **THEN** in each one it can be seen which way the arrow points, and that somebody is sitting by it

#### Scenario: Solo, at night, from the raft
- **GIVEN** one offline player at the raft at night with no light, on an island where a passenger waits
- **WHEN** the screen is captured
- **THEN** El amarillo, which way the arrow points and whoever waits are read in the lantern's circle, and nobody is seen, found or kept safe by it
