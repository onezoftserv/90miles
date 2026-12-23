## ADDED Requirements

### Requirement: Animals move like animals
Every creature's look, the look of a companion and of a soldier, and the small wildlife SHALL draw how they move from the state each peer already has. The drawing SHALL move by whole pixels, show at most 12 pictures a second and at most 4 different ones an animation, and never write the creature, roll a shared die or send anything. What belongs to one animal (its stride, its warning, its reach, its death) SHALL be data in its art entry, and a sheet that has pictures named `windup`, `bite` or `die` SHALL have them shown without any script changing. A look with none of this data draws as before. One offline player sees all of it.

#### Scenario: Solo, nothing in the rules moves
- **GIVEN** one offline player and a land crab that warns, pinches and is struck
- **WHEN** its look draws every frame of it
- **THEN** the crab's own place, facing, windup and health are what they are with nothing drawn

#### Scenario: A sheet with more pictures
- **GIVEN** an animal whose sheet gains a two-picture `bite`
- **WHEN** it bites
- **THEN** those two pictures show, the first as the jaws shut and the second on the way back

### Requirement: Feet push the ground
An animation that is a gait SHALL show its next picture each time the drawn body has gone its entry's `stride_px`, and at most 12 a second, on the host and on a client alike. A body that stands SHALL not step.

#### Scenario: Solo, a dog trots and then runs
- **GIVEN** one offline player and a dog that goes 40 px at a trot and 40 px at a run
- **WHEN** both are drawn
- **THEN** its legs make the same number of steps in both, twice as fast in the second

### Requirement: Bodies glide on a client's screen
A client SHALL draw a creature, a companion, a soldier and their dinghy on the way between the places it is sent, so that the drawing neither hops nor stops between them: the first three where their nodes are, which walk by the host's clock (coop-networking "What the host moves is drawn by the host's clock"), and the dinghy at a pace that takes a little longer than the time between two places. The first place seen and a jump longer than 48 px SHALL be drawn at once. What stands over a body (its warning, its mood, its health bar, its net, its drops, the spark of a blow) SHALL follow the drawn body. The host, and one offline player, draw each body where it is.

#### Scenario: Two players watch a crab
- **GIVEN** a host and a client, and a crab that walks at 80 px a second
- **WHEN** both draw it for a second and a half
- **THEN** on the client the crab is never drawn more than a pixel ahead of its pace in one frame, never stands still between two places and is less than 16 px behind

#### Scenario: Solo there is no glide
- **GIVEN** one offline player and a walking crab
- **WHEN** it is drawn
- **THEN** its drawing is where the crab is

### Requirement: Each animal in its own time
A loop that is not a gait SHALL start at a point and run at a rate, within a tenth of its sheet's, that come from the creature's name, the same on every peer. A creature whose entry has `idle_rest_s` SHALL hold the first picture of its rest for uneven times between two looks round.

#### Scenario: Solo, three crabs at rest
- **GIVEN** one offline player and three land crabs that stand
- **WHEN** they are drawn for ten seconds
- **THEN** they do not change picture together, and each holds still most of the time

### Requirement: A bite reaches the one bitten
When a windup of 0.6 or more is let go, or a creature enters a state its entry names as a bite, the drawing SHALL go toward the nearest player until its mouth is on them, at most the entry's `bite_px`, on the frame the peer sees it, with its jaws open, and SHALL be back on its place within 0.3 s. A creature that hides after its bite SHALL then go down behind its water line, or into the ground, and be drawn as its hiding place, slower and paler while it cannot strike again.

#### Scenario: Solo, a moray
- **GIVEN** one offline player beside a moray's hole
- **WHEN** it comes out and bites
- **THEN** its head comes out in steps with the warning, its open jaws reach the player as the damage lands, it slides under, and a second later only its bubbles show, pale until it can strike again

#### Scenario: A bite that was called off
- **GIVEN** a crab whose windup goes from 0.4 to 0
- **WHEN** it is drawn
- **THEN** it lowers its claws and does not go forward

### Requirement: Birds take off, land and dive
A creature that flies SHALL be drawn at a height over its shadow that changes in steps: it crouches and climbs when its state takes it into the air, comes down and settles when it lands, and beats its wings on the way. Cruising, it SHALL hold its wings out in between when its sheet has that picture, and while its place does not change it SHALL go round slowly over it. As its windup fills it SHALL come lower. In its dive it SHALL fold, plunge, splash if it is over water, and come out. A bird on the ground or on its perch stands on it.

#### Scenario: Solo, a pelican after the catch
- **GIVEN** one offline player on the shore with fish in the bag and a pelican standing
- **WHEN** it goes up, watches, warns, dives and flees
- **THEN** it is seen to climb, go round, come lower, plunge to the water with a splash and fly off, with its shadow below it all the time

### Requirement: An animal starts, stops and lies down
A creature that enters a state its entry names as a fright SHALL be drawn held where it was for 0.12 s, with a hop, and then catch up with its body. A run of more than a quarter of a second that stops SHALL leave dust and settle by a pixel. A creature that falls asleep SHALL go down standing before it is drawn asleep, and one that wakes SHALL come up from the ground.

#### Scenario: Solo, a hutía takes fright
- **GIVEN** one offline player who comes near a hutía
- **WHEN** it runs
- **THEN** it hops where it stood first, and its drawing is on its body again within a third of a second

### Requirement: A death is seen
A killed creature, the very one the host killed and no neighbour of its kind, SHALL leave its picture on every peer: white for 0.05 s, knocked away from the nearest player with a hop, on its back on the ground, and gone in three steps within a second. A creature of the sea SHALL turn or float up and go under behind its water line, unless it dies on dry ground, where nothing splashes or floats; a boss SHALL take a second and a half to go down, with three bursts of dust or water; a nest, a swarm and a creature with no frames leave only the puff. The picture SHALL be nothing the rules can find, the loot SHALL lie where it always does, and at most eight SHALL lie at once. One killed by a swing stands as it was until the stroke is seen to land (las-manos-en-la-obra), and falls then.

#### Scenario: Two crabs side by side on a client
- **GIVEN** a client whose picture of two crabs is a tenth of a second old
- **WHEN** the host kills one of them where the client still has the other
- **THEN** the client sees that one fall and the living one stays in sight

#### Scenario: Solo, a crab is killed
- **GIVEN** one offline player with a machete beside a land crab
- **WHEN** the crab's last health goes
- **THEN** the crab is seen knocked over away from the player with dust as it lands, its meat lies where it died, and nothing of the picture is left a second later

#### Scenario: Solo, the stroke and then the fall
- **GIVEN** one offline player beside a crab with its last health
- **WHEN** they swing at it
- **THEN** it is dead at once, and what is seen of it stands until the stroke crosses, and then falls

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on and one player
- **WHEN** they kill a crab
- **THEN** it falls the same and is never drawn white

#### Scenario: Everybody sees it
- **GIVEN** a host and a client beside a crab
- **WHEN** the host kills it
- **THEN** the client sees it fall and fade too

### Requirement: Shore animals leave and come back
A flyer of the ambient wildlife that gets away SHALL crouch and fly on until it is out of the picture, in place of fading in it, and SHALL come back by flying in from the picture's edge and landing on its spot. A burrower SHALL go into the ground, and come up, one picture after another. Each has a shadow and its own time. When it leaves, how long it stays away and what frightens it do not change ("Ambient wildlife scatters before a threat").

#### Scenario: Solo, the gull and the raid crab
- **GIVEN** one offline player who sees a shore gull as a raid crab comes near it
- **WHEN** the gull goes and the crab later leaves
- **THEN** the gull flies out of the picture, never vanishing inside it, and later flies in and lands on its spot

## MODIFIED Requirements

### Requirement: A creature anticipates and recoils
A creature whose body gives the warning SHALL turn to the one it will bite, and crouch or draw back as its windup grows, by whole pixels in thirds, its picture's size unchanged, and hold still but for a one pixel tremble in the last part. A creature that is struck SHALL be drawn pushed 3, 2 and 1 px away from the nearest player and back on its place within a quarter of a second; a heavy one is pushed one pixel. All of it is drawn on every peer from the synced windup and hit count.

#### Scenario: A crab's bite
- **WHEN** a raid crab's windup reaches 0.9 and then the bite goes
- **THEN** it is drawn low with its claws open, then at the player with its claws shut, then on its own place, at its own size all the time

#### Scenario: Solo, a blow
- **GIVEN** one offline player who strikes a rat that lives
- **WHEN** the blow lands
- **THEN** the rat's drawing jumps back from the player and steps home, and the rat itself has not moved

### Requirement: Drawn creature tells
Every creature SHALL have a `Tell` look in `art_view` that draws, on every peer, from the creature's synced `windup` and state and nothing else. While `windup` is above 0, a creature whose art entry says its body gives the warning shows it with its body: the land crabs raise their claws and open them, an ambusher comes out picture by picture, others crouch, draw back or rise out of the water. From the entry's `mark_from` on, a small mark also stands over its drawn head, going from yellow to red and blinking in the last part, so that a warning a body cannot say alone is still read at once. For any other creature, one that walks on land shows two claws rising over it, going from yellow to red and blinking in the last part, and one that lives in the water shows a fin that rises and then dips; a creature of the air shows no fin. When a warning starts, how long it lasts and what it means are the creature's, never the drawing's. While the creature's state is `GIVE_UP` it shows three dots, one after the other across the data's `give_up_s`, its sprite is paled, and its `give_up_sound_id` plays once if the creature is within half a screen of this peer's player (always, with no session). The tell SHALL never write the creature. One offline player sees all of it.

#### Scenario: Claws before a bite
- **GIVEN** a raid crab whose `windup` is 0.2, then 0.5, then 0.9, then 0
- **WHEN** it is drawn
- **THEN** it stands low, then with its claws up, then with its claws open and lit red now and then, then bites, with nothing floating over it, and the creature's position and `windup` are unchanged

#### Scenario: Solo, a rat that will bite
- **GIVEN** one offline player and a rat whose `windup` starts
- **WHEN** it is drawn
- **THEN** it crouches and a small mark stands over its head from the first frame of the warning, yellow and later red

#### Scenario: Give-up dots and sound
- **GIVEN** a land crab in `GIVE_UP` with a 1 s tell and the sound `compass_rattle`
- **WHEN** 0.05 s, 0.45 s and 0.85 s of it are drawn
- **THEN** one, two and three dots show, and the sound was played once
