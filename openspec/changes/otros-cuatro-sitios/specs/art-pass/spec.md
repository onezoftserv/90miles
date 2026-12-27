## MODIFIED Requirements

### Requirement: The places' pictures
Each place to land SHALL have a picture made as the endings' are ("Ending picture art") and as its page in `docs/v2/art/` shows (`donde-caimos-<place>.md`): ground rows, a tint, props, and where people stand, in the game's own art and master palette, at the size of the people beside them. All eight SHALL have one light, that of daybreak with the lamps still lit, which goes as well after the dark of the last crossing (*Solo*, *Los que llegamos*) as after a beach at dawn (*Todos*, *El Niño*), and no page of a place names an hour. The sand the party walked up from SHALL show in each. They SHALL draw no vessel, which stayed on the beach (the raft of the movie is a prop, new and with its lights on it), no empty chair and no lead spot: the living players and the companions who arrived stand in rows as "Who stands in the picture" says, and beside them whoever's place it is, drawn like nobody else in the game: who only stands or sits in a look of their own, who leans, bends, argues, swims, lies or dances painted in the place's own sheet. No sign SHALL have a word that is read, and nothing a brand, a flag or a real shop's face.

- The golf course: a lawn mown in quiet stripes, with its bunker, a flag in its hole on the lightest green, two sprinklers at work and the little cart with its man, who points at the green with his cap.
- The marina: a dock of planks with its lamps lit, yachts of the kinds the game has, moored and whole, and a man with a clipboard beside a price board that asks so much for a bare foot.
- The coffee window: a sidewalk, a shopfront with its window open and lit, a counter with small cups, the lady inside and three people arguing in front of it.
- The dog beach: sand and the water's edge, a parasol with a row of bowls and folded towels, a sign with a paw, three dogs of three kinds, one of them a dachshund, and a lady bending over hers.
- The hotel pool: a terrace of tiles with a clean pool full to its edge, sunbeds with their towels rolled, a trolley with a tower of towels and its man, and in the water two rows of ladies in flowered caps with their teacher on the edge.
- The line outside the store: a sidewalk, a store with its shutter down and a wide lit window with a single telephone in it, and along it two tents, a man in a sleeping bag, two people on crates at their dominoes and a lady in pyjamas with a list as long as she is.
- The movie shoot: the sand, higher up, with a raft that has never been in the water, two lights on stands, a camera, the director in a cap, a man with a bucket and the wardrobe woman by her rack of shirts, torn all alike.
- The fifteenth birthday: the golf course's lawn with no golf, a flowered arch, a table with its cake, paper lanterns, a canal wall behind, the girl in pink with her father, an aunt counting, two couples on a dance floor laid on the grass, and one with nobody to dance with.

Up to 4 players and 5 companions SHALL stand whole in each picture, clear of its people and props and of the caption written over it.

#### Scenario: Every place is whole
- **GIVEN** the places in the list
- **WHEN** their pictures and lines load
- **THEN** each has ground rows of one width whose glyphs all name a terrain, a tint, props with a texture, at least one host (in `hosts` with a look, or in a prop that names them in `host`), a name, a hint and a short name, a group of lights of its own, a first page and two scenes of two pages in both languages

#### Scenario: Solo on the dock
- **GIVEN** one offline player who lands at the marina
- **WHEN** its picture is drawn
- **THEN** exactly two people are on the dock: that player and the man with the clipboard
