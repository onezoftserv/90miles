## ADDED Requirements

### Requirement: Whoever lies over water lies in it
A player downed, dragged or dead over water, on an island or off a vessel, SHALL be drawn in it on every peer: the water line crosses the lying figure so that the legs and the lower rows are covered and the face is not, the shadow goes as soon as they lie in water, and once it is deep enough to float them a ring of foam goes round it and it rises and sinks one pixel as a swimmer does. Who was up when they went down there SHALL go in with one splash; a body first seen lying in the water SHALL not. On sand the tide comes over, the figure SHALL go under step by step as the water rises, and come out as it falls. Which water it is SHALL be read under the figure as it is drawn, also when it lies off its body's place, behind whoever dragged it. At sea there is no shore between the water and a deck: who is hauled aboard while down SHALL be drawn dry on the planks in the frame this peer first hears of it, by their place or by their state, whichever comes first. Getting up in the water is a swimmer's coming up from the first frame, wherever they last stood dry: nobody stands on the water, dives in again or makes another splash, also while the body's own state has not yet said that it swims. What the body does and where it is do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, downed off the beach
- **GIVEN** one offline player swimming off the beach
- **WHEN** they go down there
- **THEN** one splash is thrown up, and they lie with the water over their legs, foam round them and no shadow, their face clear

#### Scenario: The tide comes in
- **GIVEN** a solo player who lies on wet sand at low tide
- **WHEN** the water rises over the sand
- **THEN** the line comes up over the figure a pixel at a time, with no splash

#### Scenario: Seen by the other
- **GIVEN** a host and a client, the client's player swimming
- **WHEN** the client's player goes down
- **THEN** both peers draw them in the water, with a splash on each

#### Scenario: One who joins late
- **GIVEN** a host lying in the shallows
- **WHEN** a client joins
- **THEN** the client draws them in the water with no splash

#### Scenario: Solo, raised in deep water
- **GIVEN** one offline player who lies in deep water
- **WHEN** they are raised, and their next step comes some frames later
- **THEN** their head comes up where they lay and they swim, with no jump, no dive and no splash

#### Scenario: Hauled aboard while down
- **GIVEN** two riders on a raft, one of them down in the water
- **WHEN** the other pulls them out
- **THEN** every peer draws them dry on the planks at once, with their shadow, and with no water line or foam

#### Scenario: Left at the edge of the beach
- **GIVEN** a host who drags the client's downed player out of the sea and lets go as soon as their body is on the sand
- **WHEN** both peers draw them, their figure still over the water
- **THEN** both show it lying in the water, and dry once it has been dragged onto the sand

### Requirement: The wind is not a walk
A body on its feet that presses nothing SHALL keep its pose and the side it faces while the wind carries it: it stands, crouches or works as it did. One who stands still, seen from the side, with free hands and no gesture running, has the feet apart and planted, and on loose ground (not on rock, coral or a deck) every few pixels a few grains run off under them, down the wind. One that walks SHALL be drawn walking the way it presses, against the wind or with it. Each peer SHALL tell the two apart from what it has: the motion it draws and the wind of the hour; nothing is sent. A roof, a wall or a lee that stops the wind stops this too. "Reducir destellos" changes nothing here. The same with exactly 1 player, offline.

#### Scenario: Solo, standing in the hurricane
- **GIVEN** one offline player on open sand in the hurricane, facing the sea, who presses nothing
- **WHEN** the wind carries them four tiles
- **THEN** they are drawn standing, facing the sea, and grains run off at their feet, and no step is drawn

#### Scenario: Into the wind
- **GIVEN** the same player
- **WHEN** they press against the wind
- **THEN** they are drawn walking against it, though they gain little ground

#### Scenario: A client sees the host carried
- **GIVEN** a host and a client in the hurricane, both standing
- **WHEN** the wind carries both
- **THEN** each peer draws both standing

### Requirement: Giving is seen
While a player holds the use of something on somebody else, or holds on to hand it over, every peer SHALL draw them turned to who it is for with the thing held out in their hand: on their feet with the arm out to one who stands, on a knee beside one who lies. The arm SHALL go out and back on a beat, and the thing SHALL be drawn over whoever takes it, from the start of the hold until it ends or is let go. The giver's own peer SHALL draw it at once and tell the host in one short message; the host SHALL check that the thing and the person are there and within reach and tell the others, and it SHALL be over by itself when no hold can still last. Whoever walks off holds nothing out. What is handed to a companion or an animal goes at a press and not by a hold: every peer SHALL draw it held out to them for about half a second, on a knee beside an animal. It SHALL be seen on every island of the run. It gives nothing and changes no time. With exactly 1 player there is no other player to give to, and what they hand to a companion or an animal is seen the same way, offline.

#### Scenario: Water for a friend
- **GIVEN** a host and a client standing together, the client thirsty
- **WHEN** the host holds the use of a coconut on them
- **THEN** both peers draw the host turned to the client with the arm out, the coconut in hand, until it is drunk or let go

#### Scenario: A friend on the ground
- **GIVEN** a host and a client, the client's player down with their head towards the host
- **WHEN** the host holds the use of a home-made serum on them
- **THEN** both peers draw the host on a knee, turned to them, with the bottle in sight over them, until they get up

#### Scenario: Let go
- **GIVEN** the same hold, half way
- **WHEN** the host lets go
- **THEN** both peers draw the host standing again, with empty hands

#### Scenario: Solo, food for a companion and for a dog
- **GIVEN** one offline player with a hungry companion and a stray dog beside them
- **WHEN** they hand food to one and then to the other
- **THEN** each time the player is drawn turned to them with the food held out for about half a second, on a knee for the dog

#### Scenario: On the next island
- **GIVEN** a host and a client who have landed on an island
- **WHEN** one of them gives the other something
- **THEN** it is seen on both peers as before

## MODIFIED Requirements

### Requirement: Player facing
A player SHALL face down, up or sideways (the side frames mirrored for left), chosen on each peer, the host included, from the change of the drawn position over a short window: the larger of the horizontal and vertical motion wins, a tie faces sideways, and a body slower than a small dead zone keeps its last facing. What carries a body is not its step: the wind's push is taken out of the motion first ("The wind is not a walk"), and a body that lies SHALL keep the side it had when it went down until it gets up, whatever pulls it. Facing is never sent over the network. A solo player faces where they move.

#### Scenario: Mostly up
- **GIVEN** a solo player moving 1 tile/s right and 3 tiles/s up
- **WHEN** their body is drawn
- **THEN** they face up

#### Scenario: A teammate stops
- **GIVEN** a client drawing a teammate who walked left and then stopped
- **WHEN** the teammate stands still
- **THEN** the client keeps drawing them facing left, with the side frames mirrored

#### Scenario: A client's intents arrive in bursts
- **GIVEN** a host drawing a client's player whose intents arrive in bursts with gaps of up to 100 ms
- **WHEN** the player walks steadily right
- **THEN** the host draws them facing right throughout, without turning during the gaps

#### Scenario: Pulled by the arm
- **GIVEN** a solo test of a downed body that fell to the right
- **WHEN** it is pulled to the left, up and down
- **THEN** it lies to the right throughout, and turns with its own first step once it is up

### Requirement: Player poses
A player SHALL be drawn in the pose for the state every peer already receives: idle, walk (6 frames), run (6 frames of its own, leaning into the way they go), crouch (also used while crawling), swim (4 frames, an arm forward and then the other) and float (treading water when they hold still), dive, sitting, asleep, downed, dragged (the downed frames, on the side they fell to) and dead. The steps of a walk SHALL keep pace with the body: slower when it moves slower. Every peer picks the same pose from the host's movement, stealth, rest and downed states, and the owning client from its predicted state. A solo player sees their own poses.

#### Scenario: Poses follow the replicated state
- **GIVEN** a host and one client, the client's player swimming
- **WHEN** the client's player dives, surfaces, crouches on the beach and is then downed
- **THEN** both peers draw it in the dive, swim, crouch and downed poses in that order

#### Scenario: Dead is not downed
- **GIVEN** a solo player whose last stand ends in death
- **WHEN** their body is drawn
- **THEN** it shows the dead pose, which has no breathing frame, not the downed pose

#### Scenario: A slow walk steps slowly
- **GIVEN** a solo player dragging a drum at half their walking speed
- **WHEN** they walk
- **THEN** their legs step at half the rate of a free walk

### Requirement: Lying pose
A downed, dragged or dead player SHALL be drawn lying along the ground with the face upright, the eyes side by side, made by a pose rule from the walk frame so every look part follows with no hand-drawn lying cell, the head joined to the shoulders with no empty column between them for any body, hair, hat and clothes, and with a lying shadow about 22–24×5 px in place of the standing one. The downed pose keeps its breath frame and its eyes open; dead keeps no breath frame and shuts its eyes. A peer that first sees them already lying draws them to the right. A solo player sees their own lying pose.

#### Scenario: A solo player is downed
- **GIVEN** a sandbar built for one offline player
- **WHEN** the player is downed
- **THEN** their body plays the lying downed frames, wider than tall, and the shadow under it is the lying size, not the 12×7 standing size

#### Scenario: Every look part lies the same way
- **GIVEN** every look part sheet
- **WHEN** the lying rule is applied per layer and the layers are composited
- **THEN** the result equals the rule applied to the composite

#### Scenario: Head and shoulders are one figure
- **GIVEN** every body, with every outfit, hair and hat it is worn with
- **WHEN** their lying cells are drawn over one another
- **THEN** no column between the feet and the crown is empty

### Requirement: The fall
A player drawn on their feet who goes down or dies SHALL fall: for the tuning's fall time their standing frame turns over the feet toward the side they last faced, sliding so that its head comes down where the lying frame has it, at most 2 px off, then the lying frame is drawn and holds still for the tuning's hold. A body first seen lying (by the first word the peer has that it is down, its own or its meters'), one that goes down in the water and one being dragged do not fall, and a downed body that dies does not fall again. Drawing only. Solo, the one player's death falls the same way.

#### Scenario: A solo death falls
- **GIVEN** a solo run, offline, with exactly 1 player on their feet
- **WHEN** they die
- **THEN** the figure turns for the fall time, then the dead frame shows with no turn and lies still for the hold

#### Scenario: A late view does not replay it
- **GIVEN** a teammate already downed
- **WHEN** a peer first draws them
- **THEN** they are drawn lying at once

#### Scenario: Joining while a friend is down
- **GIVEN** a host who lies downed, on the sand or in deep water
- **WHEN** a client joins
- **THEN** the client draws them lying from the first frame, with no fall and no splash

#### Scenario: Solo, the head stays where it fell
- **GIVEN** a solo player, offline, who falls to either side
- **WHEN** the last frame of the fall and the first of the lying figure are compared
- **THEN** the head is at the same place, at most 2 px off

### Requirement: Body gestures
Every composed figure SHALL have gestures made from its own frames, in its own skin and clothing colours: blink, look round, work, swing, eat or drink, hurt, talk, cheer, row (from the side, with an oar), sit, nap and carry. While a player stands, walks or runs, their body SHALL show what it does on every peer: a blow that lands on them, a swing, an item taken, eating or drinking, rowing, timed work (a hold, a build, the bench) and a line they say, in that order when two happen at once, but for a swing begun after the blow, which takes the body, so that no blade swings by itself; a player who does nothing blinks every few seconds and now and then looks round. A body SHALL be drawn turned to what it works on, takes or swings at, and to the way it faces when a swing hits nothing. A throw SHALL always turn the thrower to who catches, and who catches SHALL turn to where the thing comes from before they take it. A player at a drum's or a teammate's weight has full hands, standing, walking or running, and keeps them so while the rope is taut, whatever they say; only a blow that lands on them and a swing of their own take the hands from it, for as long as they last. A gesture the feet hide SHALL end in its own time and not be shown at the next stop. With two crossings under way, each rider SHALL be seen to row on the one they ride. A rider tied to the raft and a player at the dominoes SHALL sit; a player who naps or sleeps outside a bed SHALL sit with their eyes shut. Gestures are drawing only and never move the body. All of it is the same with exactly 1 player, offline.

#### Scenario: A solo player takes a rain catcher down
- **GIVEN** a 1-player run, offline, whose player stands to the right of a rain catcher, facing away from it
- **WHEN** they hold interact on it
- **THEN** their body turns left and shows both hands at work until they let go, and their position does not change

#### Scenario: A swing at nothing
- **GIVEN** a solo player facing left with nothing in reach
- **WHEN** they swing
- **THEN** the arm and what they hold sweep to the left

#### Scenario: A sip on the way
- **GIVEN** a solo player who drinks as they set off
- **WHEN** they walk for a second and a half and stop
- **THEN** they stand still, and do not drink again

#### Scenario: Asleep in a bed
- **GIVEN** a solo player, parched, who sleeps in the family's bed
- **WHEN** their body is drawn
- **THEN** no mark of thirst or hunger shows over the bed, and it is back when they get up

#### Scenario: A client sees the host work
- **GIVEN** a host and a client, the host beside a rain catcher
- **WHEN** the host holds interact on it
- **THEN** the client draws the host with both hands at work, turned to the catcher, and stops when the host lets go

#### Scenario: A player left alone
- **GIVEN** a solo player who presses nothing for a minute
- **WHEN** their body is drawn
- **THEN** it blinks several times, looks round at least once and otherwise stands still, breathing

#### Scenario: A solo player naps
- **GIVEN** a solo player who starts a siesta away from any bed
- **WHEN** their body is drawn
- **THEN** it sits with its eyes shut, and the name tag is over the lowered head

#### Scenario: Every look has every gesture
- **GIVEN** a man, a woman, a boy, a woman with a belly and a uniformed soldier
- **WHEN** their looks are composed
- **THEN** each has every gesture in every facing it is drawn in, with no colour outside the palette, no half-seen pixel, and hands of its own skin

#### Scenario: A line said while hauling
- **GIVEN** a host who drags the client's downed player
- **WHEN** they say a line on the way
- **THEN** both peers draw them hauling, not talking, until they let go

#### Scenario: Solo, a blow struck with full hands
- **GIVEN** one offline player who carries a heavy find
- **WHEN** they swing a machete
- **THEN** the arm goes with the blade through the three steps of the swing, and then both hands are on the load again

#### Scenario: Running with a friend on the rope
- **GIVEN** a host who runs while they drag the client's downed player
- **WHEN** both peers draw them
- **THEN** both show their hands on the rope, at the pace of a run

#### Scenario: A throw to any side
- **GIVEN** a player who throws a ball or a gift to a teammate at any angle
- **WHEN** it leaves the hand
- **THEN** the thrower is drawn turned to the teammate

### Requirement: A swing, then its blow
The swing of a player on their feet SHALL be drawn on every peer in three steps, in time with the body's own swing gesture: what they hold goes back, the stroke crosses at once with the tool at its far end, and a thin trail hangs while the arm comes down. The tool and its trail SHALL be seen only while the body that swings is: when a blow, a fall or anything else takes the body out of the swing, both end in that frame. A blade cuts, a spear thrusts and a bare hand jabs, the way the swinger faces or towards what is struck; the tool SHALL be its own icon drawn in quarter turns, with no blurred pixel. The hit itself SHALL be dealt on the host at the press, or, for a swing that found nobody then, as its stroke crosses (player-movement "The attack button"); such a stroke SHALL be turned toward what it struck on every peer whose drawing of that swing is still in its stroke; an arm already on its way down stays as it is. What is seen of it on the creature (its flash, its spark, its squash, the loot flying out, the puff of its death) SHALL wait until the stroke is seen to land, about a tenth of a second; a creature killed by a swing keeps its last frame there until then. A harm that comes from no swing SHALL show at once. A weapon thrown to land SHALL leave the hand once and be drawn flying to where it lies. The same with exactly 1 player, offline.

#### Scenario: Solo, a knife on a shark
- **GIVEN** a 1-player run, offline, with a reef shark in reach
- **WHEN** the player swings and hits
- **THEN** the shark loses its health on that tick, the arm is seen going back, then the stroke, and only then does the spark show over the shark

#### Scenario: No swing under way
- **GIVEN** a solo player who is not swinging
- **WHEN** a trap harms a creature
- **THEN** its flash and spark show at once

#### Scenario: A miss
- **GIVEN** a solo player facing up with nothing in reach
- **WHEN** they swing a machete
- **THEN** the sweep is drawn over their head, going up, and nothing waits for it

#### Scenario: Solo, a stroke that finds its dog late
- **GIVEN** a 1-player run, offline, and a dog that leaps into the player's reach just after they swung to the right, from the left
- **WHEN** the blade crosses
- **THEN** the stroke is drawn to the left, over the dog, with the spark on it

#### Scenario: Solo, struck as they strike
- **GIVEN** a solo player in the middle of a swing
- **WHEN** a dog's bite bends their body
- **THEN** the blade and its trail are gone in the same frame, and the swing's own hit still counts

### Requirement: What is won flies to the hands
What a player wins SHALL be drawn flying to their hands on every peer from where it came: a coconut from the crown of its palm, a catch out of the water, what a thing gives when it is used from that thing, what is made from the bench, and an item handed over from the giver's hands to the taker's, who both reach for it. At sea the same holds for what is grabbed from the deck, what a swimmer touches, a fish landed at the stern, the fish of a mat of sargassum, the bale, the bottle and what an encounter gives: each SHALL come from where it is drawn floating, off the hull it goes by, off the hook or out of the weed, and SHALL NOT lie on the head of the one who takes it. What is thrown to somebody SHALL find them already turned to it, unless they are on the move: they turn as it leaves the other's hand and reach for it as it comes. The ball caught for an out comes with no side. Each kind of thing SHALL be drawn once however many come, and the bag SHALL have it at once as before. A use that gives nothing SHALL show no flight, what had no room in the bag does not fly but floats, and what goes into no bag, as a plank lashed onto the vessel, does not fly. Solo alternative: nobody hands anything over; the rest is the same with exactly 1 player, offline.

#### Scenario: Solo, a coconut
- **GIVEN** a 1-player run, offline, under a palm with coconuts
- **WHEN** the player climbs it
- **THEN** the coconut is in the bag at once and is drawn coming down from the crown into their hands

#### Scenario: A gift
- **GIVEN** a host and a client standing together
- **WHEN** the host's player hands the client's a coconut
- **THEN** on both peers it flies from hand to hand and the taker reaches for it

#### Scenario: Taken once
- **GIVEN** a solo player beside a coconut on the ground
- **WHEN** they take it
- **THEN** one flight is drawn, not two

#### Scenario: A toss
- **GIVEN** a host and a client three tiles apart, the client looking away
- **WHEN** the host throws them a coconut
- **THEN** on both peers the client's player turns to the host as it leaves the hand, and takes it from that side

#### Scenario: Solo, a coconut out of the sea
- **GIVEN** a solo player, offline, on a raft with a coconut going by past its side
- **WHEN** they grab it from the deck, or swim and touch it
- **THEN** in the frame it is taken it is still where it floated, and flies from there to their hands

#### Scenario: Solo, a fish at the stern
- **GIVEN** a solo player who brings a fish all the way in on the stern line
- **WHEN** it is landed
- **THEN** it comes out of the water at the stern with a splash and flies to their hands, on the tick the bag has it

#### Scenario: The third one watches
- **GIVEN** a host, a client and another client on one raft
- **WHEN** the first client grabs a jug
- **THEN** all three see it fly from the water to that client's hands

### Requirement: Food and drink are seen in the hand
While a player holds the use of something they eat or drink, their own peer SHALL draw it in their body's hand, lifted to the mouth and down again; food SHALL lose a bite twice on the way and drop crumbs, and a drink SHALL tip and drip. Letting go SHALL put it away. When it is finished its last bite SHALL be seen for half a second. A teammate's peer, which is told of the use only when it is done, SHALL draw that last bite. What is given to somebody else is seen in "Giving is seen". The use, its time and what it gives do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, a mango
- **GIVEN** a 1-player run, offline, with a mango
- **WHEN** the player holds the use until it is eaten
- **THEN** the mango goes to their mouth and back, smaller after each bite, and is gone at the end

#### Scenario: Let go half way
- **GIVEN** the same player half way through
- **WHEN** they let go
- **THEN** the mango is no longer drawn and is still whole in the bag

### Requirement: Cover over a crouched body
A player on a scrub cell SHALL be drawn with that cell's bush in front of their body: the brush layer's exact tile at their cell, variant included, drawn over the body sprite at the cell's place and showing only the bush's front rows. On a ground whose tile is opaque (the thicket) the cover SHALL come from that ground's front sheet, the same tile with tall grass below and clear above, so the ground is never drawn over a body. Anything sorted in front of the player still draws over it; off scrub nothing is drawn, nor over a body that stands on a floor or under a roof, where no bush grows. Every peer draws it, and the hidden state and its mark are unchanged. A solo player sees it on themself.

#### Scenario: A solo player crouches in scrub
- **GIVEN** a sandbar built for one offline player, the player crouched on a scrub cell
- **WHEN** they are drawn
- **THEN** the bush front is shown with the same tile, atlas coordinates and alternative as the brush layer at that cell, it is drawn after the body sprite, and a palm one cell south is drawn after both

#### Scenario: Off scrub
- **GIVEN** the same solo player
- **WHEN** they walk onto sand and then swim
- **THEN** no bush front is drawn

#### Scenario: A teammate in scrub
- **GIVEN** a host and a client, the client's player standing on a scrub cell
- **WHEN** both peers draw it
- **THEN** both show the bush front with the same tile at the same place

#### Scenario: A solo player in the undergrowth
- **GIVEN** the lighthouse key built for one offline player, the player standing on a thicket cell
- **WHEN** they are drawn
- **THEN** the cover is the front sheet's tile for that cell, with grass from side to side at the feet and nothing over the head unless a bush stands on that corner

#### Scenario: Solo, on the porch
- **GIVEN** one offline player who walks along the edge of a hut's floor, with tufts of the island beside it
- **WHEN** they are drawn
- **THEN** no bush front is drawn over them

### Requirement: What is dragged has weight
A downed teammate who is dragged SHALL be drawn with a rope to whoever drags them, coming along in tugs, leaving a furrow and dust in dry sand. The dragged figure SHALL be drawn behind the one who drags, clear of their feet, and the one who drags in front of it; it is eased there and back in whole pixels, and only the drawing is. The rope SHALL stay between the same two for as long as the drag lasts, on every peer, however far ahead the one who drags has gone and whoever else stands by the way. What is said, written, marked or offered over the dragged one SHALL stand over their figure, not over their body's place. A heavy find carried by one SHALL be drawn low on the ground on such a rope, with the same tugs and furrow; carried by two it hangs between them and bobs with their steps; let go, it drops and the sand jumps. The furrow fades. Their real places and speeds do not change.

#### Scenario: Solo, a drum
- **GIVEN** one offline player hauling a drum over the beach
- **WHEN** they stop and let go
- **THEN** a rope and a furrow showed while they hauled, and the drum lies on the ground as before

#### Scenario: A host drags the client's player
- **GIVEN** a host dragging the client's downed player
- **WHEN** both peers draw them
- **THEN** both show the rope between the two, though only the host is told who drags

#### Scenario: The one who drags does not wait
- **GIVEN** a host and two clients, the host dragging one of them past the other
- **WHEN** the host walks on until they are more than eight tiles ahead
- **THEN** all three peers still show the rope from the host's hands to the one they drag, and it is gone when they let go

#### Scenario: The dragged one speaks
- **GIVEN** a host who dragged the client's downed player and let go
- **WHEN** the downed player says a quick phrase, and a wound of theirs is healed
- **THEN** on both peers the bubble's tail comes down on the lying figure, and "Sin sangrado" rises over it

#### Scenario: Solo, nobody to drag
- **GIVEN** one offline player who goes down
- **WHEN** they lie there
- **THEN** their figure lies on its body, with no rope and no shift
