## ADDED Requirements

### Requirement: Everybody's body lives
Every standing person who is no player SHALL be drawn alive on every peer: breathing and blinking in a time of their own, so two of them never move together, with legs that keep the pace of the way they go, in whole pixels. One SHALL turn to a player who comes within 3 tiles in plain sight and turn back to how they stood when that player has gone past 4 tiles, and SHALL never turn to a player who hides. A person who waits hidden, crouched where they are to be found, turns to nobody, and nor does one whose hurt is drawn on them (Dayana and her splinted ankle), so that it stays in sight. All of it is drawing, never moves the person, and is the same with exactly 1 player, offline.

#### Scenario: A solo player walks up to Ramón
- **GIVEN** one offline player ten tiles from Ramón, who stands facing the sea
- **WHEN** they walk up to him from his left, wait, and walk away again
- **THEN** he breathes and blinks all along, turns to his left when they are 3 tiles away, and faces the sea again a second after they have gone

#### Scenario: One who hides is not given away
- **GIVEN** a solo player hidden in a bush two tiles from a neighbour
- **WHEN** the neighbour is drawn
- **THEN** they do not turn to the bush

### Requirement: Whoever talks moves their hands
While a person's talk window is open, or a line they call out shows over them, their hands SHALL move on every peer that sees it: for as long as the window is open, or for a time that goes with the letters of the line, between 0.8 and 2.6 seconds. In a talk between several people only the one whose line shows moves theirs.

#### Scenario: A solo player hears a call
- **GIVEN** one offline player beside a companion
- **WHEN** the companion calls out a line
- **THEN** its hands move while the line can be read, and then rest

### Requirement: Companions walk with their legs
A companion on an island SHALL be drawn on every peer with the frames of the way it goes: walking, running with dust behind it when it hurries, wading on its feet in the shallows as deep as a player beside it, swimming with its arms in deep water, cut at the water line, and treading water where it stops. One whose walk a status slows (a broken ankle) limps: it goes down a pixel at every other step until it is cured. At rest it breathes, looks at the player who moved or spoke near it, and otherwise at nothing for long. Its status overlays, its shadow and its marks go with the figure. The drawing SHALL never move the companion's body, and with the art stripped the companion works the same.

#### Scenario: Solo, Papo comes after you
- **GIVEN** one offline player with Papo in the party
- **WHEN** they walk off to the right and he follows
- **THEN** he is drawn from the side with all the frames of a walk, and stands breathing when he arrives

#### Scenario: Dayana's ankle
- **GIVEN** a solo player with Dayana in the party, her ankle not yet cured
- **WHEN** she follows them
- **THEN** she limps, and walks like anybody once it is cured

#### Scenario: Into deep water
- **GIVEN** a companion that follows its player off the beach
- **WHEN** the water is over its head
- **THEN** it is drawn swimming, cut at the water line, with no shadow on the water

### Requirement: The party keeps apart
Companions whose places are within a few pixels of each other SHALL be drawn beside each other, each in a slot that depends on its order in the party, so none hides another, on dry ground only, and at most 14 pixels from its place. They go to the slot and back a pixel at a time. The place itself, the talk point, the aura and every reach stay where the host has them.

#### Scenario: Three companions, one player
- **GIVEN** one offline player who stands still with Papo, Dayana and Yusnavy in the party
- **WHEN** the three have come as near as they come
- **THEN** each of the three faces can be seen, and the prompt for each is at its own place

### Requirement: Companions work beside you
While a build moves on near a companion whose skill makes that build faster, the companion SHALL be drawn stepped up to it, at most 20 pixels, with its hands at work, on every peer. It stops within a second of the build stopping. A companion whose skill does nothing for the build SHALL not be drawn working.

#### Scenario: Solo, Papo at the raft
- **GIVEN** one offline player with Papo and Dayana beside the raft site, its materials in
- **WHEN** the player holds the work
- **THEN** Papo steps up and works with his hands, Dayana does not, and Papo steps back when the player lets go

### Requirement: What a companion needs and fears shows on its body
A standing companion that has meters SHALL show thirst and hunger with the same gestures ("Meter idles") and from the same points as a player's body does. A companion that is frightened SHALL be drawn with its back to the nearest lit fire, trembling a pixel in short bursts. Neither shows while it walks or swims.

#### Scenario: Solo, El Chino by the fire
- **GIVEN** one offline player with El Chino, who fears a fire in view of a patrol
- **WHEN** the player lights one beside him at night
- **THEN** he turns his back to it and trembles

### Requirement: A companion's arm is seen
When a companion throws its stone or its rope, every peer SHALL draw the arm going out and the stone on its way to the animal it hits, in at most 0.2 seconds, or the rope to the swimmer it brings in and the swimmer coming along it to the beach. What the throw does, and when, does not change.

#### Scenario: Solo, Yusnavy's rope
- **GIVEN** one offline player swimming within reach of Yusnavy's rope
- **WHEN** he throws it
- **THEN** a rope goes from his hands to the player, and the player's figure comes in along it to where the body already is

### Requirement: A companion's death is seen
A companion that dies before a player's eyes SHALL fall over its feet toward the side it faced, as a player does, lie there, and turn grey half a second later. One first seen dead lies there from the start, and one the water took was not on its feet: it does not stand up to fall.

#### Scenario: Solo, he falls
- **GIVEN** one offline player who sees a companion die
- **WHEN** it is drawn
- **THEN** it turns to the ground over about a third of a second, on a lying shadow, and only then loses its colour

### Requirement: Companions aboard live
A companion seated on a crossing's deck SHALL breathe, look out to sea now and then, turn to a swell that is coming, tremble in the last moments before it lands (not with "Reducir destellos"), slide 4 pixels along the planks when it lands and come back, stand and reach out to a rider in the water, and throw its arms up when the rider is back, and only then: nobody cheers one the sea kept. When the deck breaks it SHALL swim from its seat to its place in the water. Every peer draws the same from the crossing's own clock and plan. A companion is drawn at no work aboard that it does not do.

#### Scenario: Solo, a swell with Papo aboard
- **GIVEN** one offline player on a raft with Papo
- **WHEN** a swell comes from the west and throws the player into the sea
- **THEN** Papo turned west before it landed, slides with it, gets up, reaches out to the player, and cheers when they are back on deck

### Requirement: What a companion gives is seen
On every peer, a thing a companion found SHALL leave its hands with its arm's swing and fly from there to before the player's feet. A companion that tends SHALL, once every 5 s while a hurt player who is up stands within its skill's range, put its hands to them for 1.5 s when they are 2 tiles away or less, and a small green cross SHALL go up beside that player. A companion aboard that plugs leaks SHALL get up from its seat while the shared deck has a leak, walk along the planks to the oldest one, work at it with its hands and go back to its seat once it is plugged. None of it SHALL give, heal or plug anything: the host's own rules do.

#### Scenario: Solo, a coconut
- **GIVEN** one offline player with Yusnavy two tiles away
- **WHEN** he tosses a coconut
- **THEN** his arm swings and the coconut goes from his hands to the sand before the player

#### Scenario: Solo, Dayana's hands
- **GIVEN** one offline player with 60 health and Dayana beside them
- **WHEN** 5 s pass
- **THEN** her hands were on them for a second and a half and a green cross went up

#### Scenario: Solo, Papo at the leak
- **GIVEN** one offline player at sea with Papo seated aboard
- **WHEN** a leak opens and is then plugged
- **THEN** he walks to it, works at it and is seated again

### Requirement: Soldiers show what they are doing
Every peer SHALL draw a shore soldier turned the way it really looks while it stands. When it starts a chase it SHALL hop and show a mark over its cap for 0.7 seconds, and run with the frames of a run and dust at its heels. While it searches a place it SHALL bend over it and rise again. When it catches a player its arm goes out. A peer that first sees a soldier already chasing SHALL see it run, with no hop and no mark. All of it is read from the soldier's synced place, state and facing.

#### Scenario: A solo player is seen
- **GIVEN** one offline player who steps out of a bush in a soldier's cone
- **WHEN** the soldier starts after them
- **THEN** it hops, a mark shows over its cap, and it runs

#### Scenario: A client sees the same
- **GIVEN** a host and a client, a squad ashore
- **WHEN** a soldier sees the host's player
- **THEN** the client also sees the hop, the mark and the run

### Requirement: The squad comes ashore in its boat
While a squad's dinghy is on its way, every peer SHALL draw the squad in it, a figure a soldier, in the looks the soldiers will have: seated and pulling with the oars over water, out of it and hauling it over dry sand, with sand flying at the stern. The soldiers who come ashore SHALL be drawn stepping from the boat's side to their own places. When the boat leaves they haul it to the water, get in and row. A dinghy players stole is still drawn nowhere.

#### Scenario: A solo player watches them land
- **GIVEN** one offline player whose spot brings a squad
- **WHEN** the dinghy comes in, reaches the sand and lands
- **THEN** three soldiers row it, then haul it up the beach, then walk away from its side, and at no moment is the boat empty or does a soldier appear from nowhere

### Requirement: Captives are led on their feet
A captive who is not downed SHALL be drawn on every peer standing and walking with their hands before them, never as a body dragged on its back, with a rope from their hands to the soldier who leads them, and sitting in the squad's boat while they are held in it. The rope goes when they are freed or sit in the boat, and stays while a squad that leaves takes them there.

#### Scenario: A solo player is caught
- **GIVEN** one offline player in good health whom a soldier catches
- **WHEN** the soldier leads them to the boat
- **THEN** they walk behind it on a rope with their hands tied, and sit down in the boat

#### Scenario: A client sees the captive
- **GIVEN** a host and a client, the client's player caught
- **WHEN** both draw them
- **THEN** both show them on their feet with their hands tied, until they are freed

### Requirement: What is dragged has weight
A downed teammate who is dragged SHALL be drawn with a rope to whoever drags them, coming along in tugs, leaving a furrow and dust in dry sand. A heavy find carried by one SHALL be drawn low on the ground on such a rope, with the same tugs and furrow; carried by two it hangs between them and bobs with their steps; let go, it drops and the sand jumps. The furrow fades. Their real places and speeds do not change.

#### Scenario: Solo, a drum
- **GIVEN** one offline player hauling a drum over the beach
- **WHEN** they stop and let go
- **THEN** a rope and a furrow showed while they hauled, and the drum lies on the ground as before

#### Scenario: A host drags the client's player
- **GIVEN** a host dragging the client's downed player
- **WHEN** both peers draw them
- **THEN** both show the rope between the two, though only the host is told who drags

### Requirement: Getting up takes a moment
A player who is on their feet again SHALL be drawn sitting, then kneeling, then standing, over about a third of a second, and the nearest teammate standing beside them reaches out a hand. A step cuts it short, so nobody waits for it.

#### Scenario: Solo, up again
- **GIVEN** one offline player whose last stand ends well
- **WHEN** they get up and press nothing
- **THEN** they are drawn sitting, kneeling and standing in that order

#### Scenario: Walking at once
- **GIVEN** a player who has just been raised
- **WHEN** they walk at once
- **THEN** they are drawn walking from the first step

### Requirement: The body says it too
A quick-chat phrase SHALL move the body of the player who says it, on every peer, with the bubble: a hop for *¡Dale!* and *¡Vámonos!*, both arms up for *¡Ven pa'cá!* and the same with a jump for help, a hand to the mouth for water, a no with the whole body for *¡Espérate!*, a start with an arm out for *¡Cuidao!*, a nod for thanks. It never holds the player, and a player who is down, in the water or crouched makes none.

#### Scenario: A client calls for help
- **GIVEN** a host and a client, both standing
- **WHEN** the client says *¡Ayuda!*
- **THEN** both peers draw the client's player with both arms up

#### Scenario: Solo, a phrase to nobody
- **GIVEN** one offline player
- **WHEN** they say *¡Dale!*
- **THEN** their body hops once, as it would with others there

### Requirement: Friends at play are seen playing
Two players at rock, paper, scissors SHALL be drawn face to face on every peer, each beating time with its fist while the hands are chosen and holding its hand out as both show, with the stone, the sheet or the scissors over it, the one that wins held higher than the one it beats; that one shakes and goes under, the loser's shoulders fall and the winner jumps. A draw begins again, and it ends at once when the game does. A thing thrown to somebody whose hands are busy SHALL make them start as it comes down on them. It is drawing only: nobody is held, moved or hurt, nothing more is sent, and it settles nothing. With one player there is nobody to play with and nothing is drawn.

#### Scenario: Paper against stone
- **GIVEN** a host and a client at rock, paper, scissors
- **WHEN** the host shows paper and the client stone
- **THEN** both peers draw the sheet over one hand and the stone over the other, the stone goes under, the client's shoulders fall and the host jumps

#### Scenario: A coconut nobody could catch
- **GIVEN** a player at a timed job
- **WHEN** a friend throws them a coconut
- **THEN** they start as it reaches them, their Salud is unchanged, and it lies at their feet

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they stand on the beach
- **THEN** none of this is drawn

### Requirement: A pitch is played with the body
From the moment a pitch is thrown (`al-bate`) until it is swung at or is in their hands, every peer SHALL draw its batter standing turned to whoever threw it, the stick back over the shoulder and never still. The ball SHALL spin in quarter turns on its way and stay at the batter's hands for as long as a late swing may still reach it; it is gone the instant the host says what became of it. A batted ball SHALL leave a short trail, longer for a long one, and raise sand or water where it comes down unless somebody stands there to catch it. The batter jumps after a long one and their shoulders fall after three strikes. It is drawing only: when a swing meets the ball is as before, nobody is held, and nothing more is sent. A peer that does not know which stick the batter holds draws a plain one. With one player nobody throws and nothing is drawn.

#### Scenario: A long one
- **GIVEN** a host with a stick and a client who throws them a coconut
- **WHEN** the host swings as it arrives
- **THEN** both peers see the stick held back until then, the ball fly off with its trail and raise sand where it falls, and the host jump

#### Scenario: Nobody swings
- **GIVEN** a pitch on its way to a player
- **WHEN** they do not swing
- **THEN** it ends in their hands, their arms come down to it, and they stand as before

#### Scenario: Solo
- **GIVEN** one offline player with a stick in hand
- **WHEN** they stand on the beach
- **THEN** there is no stance and no ball

### Requirement: The guard rows a friend back
A player the coast guard sets down on the landing beach (`sin-gasolina`) SHALL be seen to come from its dinghy on every peer that sees the beach: the boat lies at the nearest water within 7 tiles with two of the guard in it, the player is put over its side and lands with a puff of sand, and the boat rows out to sea and is gone within 4 seconds. The player stands where the host says and is free to walk from the first instant. With no such water near no boat is drawn. It is drawing only.

#### Scenario: Set down on the beach
- **GIVEN** a client the patrol took from an island the host is still on
- **WHEN** the guard brings them back
- **THEN** both peers see the dinghy at the water's edge, the client land on the sand, and the boat row away

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** a patrol catches them
- **THEN** no dinghy brings them back, as nobody is left ashore to bring them to

### Requirement: The crab has a life of its own
A dead player's crab (`de-cangrejo`) SHALL be drawn on every peer digging its way out of the sand, eyes first, and going down into it when its player stops, comes back or drops; one that is brought beside a friend goes down where it was and comes up there. What it carries rides at its whole size behind its eyes and is lifted from the ground and lowered to it. It lifts a claw now and then while it stands, both with a warning, and dances from side to side to its own joke. In the shallows its legs are under the water and it leaves rings. It is drawing only: the host moves it, its player walks it from the first instant, and the view leaves it the instant they stop.

#### Scenario: Going down and coming up
- **GIVEN** a dead client who watches the host
- **WHEN** they become the crab, and later stop
- **THEN** both peers see it dig out beside the host, and dig in where it stood, and the client's view is on the host again at once

#### Scenario: A joke
- **GIVEN** a client who walks as a crab
- **WHEN** it jokes
- **THEN** every peer reads the joke and sees it dance

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they die
- **THEN** there is no crab, as the run is over

### Requirement: The dominoes have a table
While players sit at the dominoes, every peer SHALL draw a table between them, each player sitting round it and facing it, at most 14 pixels from their own place. With one player the table stands beside them and the nearest companion who may take the seat is drawn sitting across from them. Tiles are laid one after another with a lean and a slap, and washed when the hand is out, at a hand's own pace however fast the night runs meanwhile. The table is set down when the game starts and fades when it ends. It is drawing only: nothing is sent, and the rules of the game do not know of it.

#### Scenario: Solo, a game with Papo
- **GIVEN** one offline player with Papo and the dominoes, by a fire at night
- **WHEN** they deal
- **THEN** a table stands between them, both sit at it face to face, tiles come down in turn, and the table is gone when the player gets up

#### Scenario: Two peers, one table
- **GIVEN** a host and a client at the dominoes
- **WHEN** each draws it
- **THEN** both have the table in the same place with both players sitting at it

### Requirement: The smugglers come and go in their boat
When the smugglers' boat comes ashore while a peer is on the island, that peer SHALL see it run up from the water with the smuggler in it, who hops off onto the sand; when they shove off, the smuggler gets in and the boat slides back, out to sea and out of sight. With the tide out it is pushed the last of the way over the sand. The figure and the boat at rest are as before. They can be talked to, or are gone, from the moment the host says so, whatever is still being drawn. A peer who arrives with them already there sees no trip.

#### Scenario: Solo, dusk on the far island
- **GIVEN** one offline player on the island where the smugglers will stand
- **WHEN** night falls
- **THEN** the boat comes up the beach with white water at its stern, the smuggler hops off, and at dawn both leave the same way

## MODIFIED Requirements

### Requirement: Shore soldier look
Every peer SHALL draw each shore soldier as a person of the people pack recoloured into an olive uniform, boots and a patrol cap, outlined in black. Three looks tell soldiers apart by skin and build, and each soldier keeps one look, the same on every peer. Soldiers walk and run with the player's own frames, and face the way they move, or the way they look while they stand. Drawing reads the soldier's synced state only. A solo player sees the same soldiers.

#### Scenario: A solo player meets the squad
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the three soldiers walk up the beach
- **THEN** each is drawn as an olive-uniformed figure with a cap, about as tall as the player, in a walk facing its motion, and no two of the three share a look

#### Scenario: A client sees the same soldier
- **GIVEN** a host and a client on the sandbar with a squad ashore
- **WHEN** both peers draw the island
- **THEN** each soldier shows the same look on both peers, and the client draws it from the synced position and state alone

#### Scenario: Outlined like an actor
- **GIVEN** the composed frames of every soldier look
- **WHEN** their edge pixels are read
- **THEN** every edge pixel is the palette's black

### Requirement: Patrol boat and dinghy look
Every peer SHALL draw the patrol boat, while it is in sight, as a launch whose opaque bounds, from the side, are wider and taller than the raft's 64×32 deck, seen from the side and mirrored by its heading, or from an end as "The patrol's boats are seen from the side they show" says, with its searchlight starting at the lamp on a post amidships, so the place its light is measured from is over the middle of its hull. Its dinghy, while out, SHALL show with oars: rowed over the water between the boat and the landing by the squad's three soldiers, in the looks they will have ashore, who sit in it, lying on its keel as it is hauled over dry sand, and lying empty on the landing beach while the squad is ashore, sorted by its own place on the beach. Both are outlined in black.

#### Scenario: The boat is bigger than the raft's deck
- **GIVEN** the boat's side frames and the crossing's 4×2-tile deck
- **WHEN** their opaque bounds are measured
- **THEN** the boat's are wider and taller than the deck in every one of them

#### Scenario: A solo player sees the dinghy land
- **GIVEN** a solo player on the sandbar whose spot brings a squad
- **WHEN** the dinghy reaches the landing and the squad steps ashore
- **THEN** the dinghy shows three soldiers rowing on the way in, then is hauled over the sand with its oars in, then lies empty on the landing beach, and a player walking past it sorts in front of or behind it by foot position

#### Scenario: A client sees the dinghy beached
- **GIVEN** a host and a client on the sandbar with a squad ashore
- **WHEN** both peers draw the island
- **THEN** both show the dinghy lying at the same landing cell and the boat docked offshore, and drawing them changes no synced value

### Requirement: The other balseros' look
The talker and every mate SHALL be composed from the tracked character parts with clothes no player slot, soldier or companion wears. A mate walking SHALL be drawn with the walk frames of the way it goes, and one carrying something back SHALL be drawn with both hands up and the item's icon in them, behind the body when it walks away from the camera, and SHALL set it down on the pile. While they wait they breathe, look at who comes near and move their hands when they talk. The pile SHALL be drawn from the icons of the goods in it. All of it is client-side drawing and works the same for one offline player.

#### Scenario: Solo watches a mate walk
- **GIVEN** one offline player near the camp
- **WHEN** a mate walks to a palm and back
- **THEN** it is drawn walking, and with a coconut in both hands on the way back

### Requirement: The people of a set piece
A set piece whose look is people SHALL draw balsero figures at places round its site, each in its own stance, sorted with the players, alive while they are there: a queue shuffles forward and leans out to see how long it still is, and a radio they brought gives off notes. After the choices its look names they SHALL leave one after another: each takes what is theirs, walks off over dry ground and goes out in three steps. A peer who first sees the piece already over sees nobody. They are drawing only, on every peer and for one offline player alike.

#### Scenario: The queue goes
- **GIVEN** one offline player at the queue of three
- **WHEN** the piece closes
- **THEN** the three figures walk off one after another with their things and are then no longer drawn

#### Scenario: Back at the well, solo
- **GIVEN** one offline player who comes back to an island whose queue went
- **WHEN** the island is drawn
- **THEN** nobody is at the well, and nobody is seen leaving

### Requirement: The wedding party
The wedding SHALL be drawn as five balsero figures on every peer: the couple facing each other and dancing round each other to a slow beat, the bride in white, the one who marries them behind and a guest on each side who claps in turn, nods to the beat and looks at who comes near. They SHALL stay when the piece closes.

#### Scenario: Solo after the wedding
- **GIVEN** one offline player who attended
- **WHEN** the piece has closed
- **THEN** the five figures are still on the beach

### Requirement: The smugglers' boat beached beside them
Every peer SHALL draw the smugglers' go-fast boat beached on the sand beside their figure, side-on with its bow toward them and its stern toward the nearer water along their row (east when both are as near or there is none), from frames of its own sheet in the master palette, outlined in black. It SHALL lie there only while their figure shows and go when they leave ("The smugglers come and go in their boat"). Drawing it never changes any state, and the same holds with exactly 1 player, offline.

#### Scenario: It lies toward the water
- **GIVEN** a crew standing on a beach with shallows 2 tiles to their west and none nearer to the east
- **WHEN** their boat is drawn
- **THEN** it lies west of them, its bow toward them

#### Scenario: A solo player sees it only by night
- **GIVEN** a single offline player on the far island where the smugglers stand
- **WHEN** the night comes, then the day, then the night again
- **THEN** the boat shows by night beside them and not by day, and it goes when they shove off
