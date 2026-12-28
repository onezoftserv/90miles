# player-movement

## Purpose
Top-down movement, swimming and basic interaction for 1–4 players.

## Requirements

### Requirement: Walk, run, crouch
The player SHALL move on land with WASD/left stick at 4 tiles/s walking, 6 running, 2 crouching. Running drains 0.5 energy/s. Crouching sets the player's stealth state to hidden while on brush tiles; on mangrove tiles and on roofed cells (a hut or post the island marks) the stealth state is hidden in any posture (guardacostas-stealth "Hidden states"). At energy 0 on land the player can only crawl, at 1 tile/s, and cannot run.

#### Scenario: Running on sand
- GIVEN a player with energy 50 on a beach tile
- WHEN the player holds run for 10 s
- THEN energy is 45 and the player moved 60 tiles

#### Scenario: Crouching in brush
- **GIVEN** a player standing on a brush tile
- **WHEN** the player holds crouch
- **THEN** the player moves at 2 tiles/s and their stealth state is hidden

#### Scenario: Crawling at zero energy
- **GIVEN** a player on land with energy 0
- **WHEN** the player holds run and moves for 4 s
- **THEN** the player moved 4 tiles and energy is still 0

#### Scenario: Standing under a roof
- **GIVEN** a solo player walking into the sandbar's hut
- **WHEN** they stand upright on a roofed cell
- **THEN** their stealth state is hidden, and visible again once they step out onto sand

#### Scenario: Walking through mangrove
- **GIVEN** a player walking upright on a mangrove tile
- **WHEN** they keep walking
- **THEN** their stealth state is hidden

#### Scenario: Standing on brush
- **GIVEN** a player standing upright on a brush tile
- **WHEN** they do not crouch
- **THEN** their stealth state is visible

### Requirement: Swimming
The player SHALL swim in shallow and deep water at 3 tiles/s, draining 3 energy/s. At energy 0 the player can only float: in deep or brackish water they drift with the current; in the shallows they stand on the bottom, no current carries them, and they wade the way they hold at the crawl's 1 tile/s. On an island a player who runs out of energy where they cannot stand SHALL be winded: they float with their strokes ignored until they have their breath back ("A float keeps its breather"), then swim again; reaching land or the shallows ends it at once. A rider on a crossing is never winded (the crossing runs its own swim). Diving (hold crouch in water) hides the player from searchlights for 5 s and costs 10 energy.

#### Scenario: Exhausted swimmer
- GIVEN a player swimming with energy 3
- WHEN 1 s passes
- THEN the player is floating, speed 0, and drifts 1 tile/s in the current direction

#### Scenario: Solo, holding the arrows while winded
- GIVEN one offline player in deep water with energy 0, holding a move direction
- WHEN 1 s passes
- THEN they float and only the current moves them
- AND about 22 s later they have 25 energy and swim the way they hold

#### Scenario: Solo, spent at the water's edge
- GIVEN one offline player standing in the shallows, holding interact on the raft they are building, with energy 0
- WHEN 10 s pass
- THEN they are where they were
- AND holding a direction moves them 1 tile/s

### Requirement: Interaction
The player SHALL interact with one interactable within reach (1.5 tiles, "The interact reach") via a single button: pick up, talk, use, climb, shoo. Among the enabled interactables within reach that the player may use, the one with the highest interact priority wins, and among equal priorities the nearest, but for a person to talk to: they SHALL be chosen before a fixed thing of the same priority (a palm, the bench, a post, a sign, a site) unless that thing is nearer by more than 10 px, so the thing still answers from its other side. A creature, a pick-up, a heavy find, a teammate and a way off the island give way to nobody. Things (pick-ups, palms, structures, signs) have the base priority; a creature that can be shooed has a higher one, so a perched gull is shooed before its palm is climbed. Dragging a downed player starts on press and lasts while the button is held. Timed interactions (pull a trap, cut a net) SHALL complete only while the player stays within reach and while the button is held for that interactable's hold time, 2 s unless the interactable sets another. Exactly 1 player, offline, chooses the same way.

#### Scenario: Drag a downed teammate
- GIVEN a downed teammate adjacent to the player
- WHEN the player holds interact
- THEN the teammate follows the player at 2 tiles/s until released

#### Scenario: Nearest interactable wins
- **GIVEN** a coconut 0.5 tiles away and a crate 0.9 tiles away
- **WHEN** the player presses interact
- **THEN** the coconut is used and the crate is not

#### Scenario: Releasing early cancels a timed interaction
- **GIVEN** a net that takes 2 s to cut
- **WHEN** the player holds interact for 1.5 s and releases
- **THEN** the net is not cut and holding again starts from 0 s

#### Scenario: A solo player shoos the gull perched over a palm
- **GIVEN** one offline player at the foot of a nest palm whose gull is perched there, both within reach
- **WHEN** the player presses interact
- **THEN** the gull flees and the palm's climb does not start

#### Scenario: With the gull gone, the palm is climbed
- **GIVEN** the same player after the gull has fled out of reach
- **WHEN** the player holds interact for the palm's hold time
- **THEN** the player climbs the palm and gets a coconut

#### Scenario: Solo, the person before the palm
- **GIVEN** one offline player between a person and a palm that stand a tile apart
- **WHEN** they press interact halfway between the two, and again at the palm's foot with the person behind it
- **THEN** the first talks to the person and the second climbs the palm

#### Scenario: Solo, a find at your feet
- **GIVEN** one offline player with a coconut lying nearer than the person beside it
- **WHEN** they press interact
- **THEN** the coconut is picked up

#### Scenario: Solo, a drum set down beside somebody
- **GIVEN** one offline player who let go of a heavy find that lies nearer than the person beside it
- **WHEN** they press interact
- **THEN** they lift it again

### Requirement: Camera and viewport
The game SHALL render the world at 640×360 with integer scaling. The enlarged picture uses nearest filtering by default; the optional pixel filter setting (ui-shell "Pixel filter") smooths it instead, keeping the 640×360 base and the integer scale. In co-op each client follows its own player; the host sees the same.

#### Scenario: Two players apart
- **GIVEN** two players in a co-op session
- **WHEN** they move apart
- **THEN** each client's camera follows its own player, rendered at 640×360 with integer scaling and nearest filtering by default

#### Scenario: Smooth filter keeps the base
- **GIVEN** a player whose pixel filter is Suave
- **WHEN** their camera follows them at 2×
- **THEN** the world is still rendered at 640×360 and enlarged by exactly 2, with the smoothing applied only to the enlarged picture

### Requirement: Movement follows intents
The player's movement SHALL be driven by an intent (move direction, run, crouch, interact) produced by that player's input, so the same body behaves identically whether the intent comes from local input or from another peer.

#### Scenario: Same intent, same result
- **GIVEN** two players on the same terrain with the same energy
- **WHEN** both receive the intent "move east, running" for 2 s
- **THEN** both moved 12 tiles east and spent 1 energy

### Requirement: Named input actions
The game SHALL define named input actions, each with a keyboard or mouse default and, where one exists, a gamepad default: moving up, down, left and right (WASD; left stick), run (Shift; a shoulder button), crouch (Ctrl or C; a face button), interact (E; another face button), use the selected item (F; a third face button, X), slots 1 to 12 (the number row 1-9, 0, - and =; none on a gamepad, where D-pad cycling reaches them), next and previous slot (mouse wheel down and up; D-pad right and left) and list up and down (arrow keys up and down; D-pad up and down).

#### Scenario: Gamepad movement
- **WHEN** a player pushes the left stick fully right
- **THEN** the move intent points east with full strength and the player walks at 4 tiles/s

#### Scenario: Use on a gamepad
- **GIVEN** a solo player on a gamepad with a rain cup selected
- **WHEN** they hold X for 1 s
- **THEN** the cup is drunk, exactly as holding F would

### Requirement: The tool in hand
The item in the slot a player has selected on their strip SHALL be the item in that player's hand, and it SHALL decide the verb of an interaction. Tool verbs are data rows (`game/resources/tool_verbs.tres`): a kind of target, a capability the item in hand must have, the prompt's verb, the hold (a time of its own, or a share of the target's own hold) and the uses the tool loses. An interactable names its kind; where two rows fit, the first wins. When the hold completes with a row, the hold took the row's time, the listeners are told a tool was used, and the tool loses the row's uses on the host. With nothing in hand, with an item that has no row for that kind, or with a row that only scales a hold the target does not have, the target's own verb, hold and costs SHALL be exactly what they are with no tool. An item that is carried but not selected gives no verb. The host decides: each peer tells the host which of its own slots is in hand, the host keeps it only when that slot exists, and a body no strip has ever set has nothing in hand. Solo: every tool verb is a one-player action and no target needs a tool a lone player cannot have, because each keeps its bare-hands verb.

#### Scenario: Solo, the machete knocks a coconut down
- **GIVEN** one offline player with 80 energy and a machete in the selected slot, beside a palm with 2 coconuts whose climb takes 2 s and costs 5 energy
- **WHEN** they hold interact for 1 s
- **THEN** they carry 1 coconut, the palm has 1, their energy is still 80 and the machete has one use fewer

#### Scenario: Solo, a carried machete that is not selected
- **GIVEN** the same player with the machete carried and a coconut selected
- **WHEN** they hold interact on the palm
- **THEN** the hold takes 2 s and costs 5 energy, as with no machete

#### Scenario: Solo, a blade pries a harvest out
- **GIVEN** one offline player with a knife selected beside a rope with a 4 s harvest hold
- **WHEN** they hold interact for 2 s
- **THEN** they carry the rope and the knife has lost no use

#### Scenario: Solo, a plain pick-up ignores the tool
- **GIVEN** one offline player with a knife selected beside a rope with no harvest hold
- **WHEN** they press interact
- **THEN** they carry the rope at once and the knife has lost no use

#### Scenario: The host keeps a client's hand
- **GIVEN** a host and a client
- **WHEN** the client selects its slot 5, and then names a slot that does not exist
- **THEN** the host's body for that client has slot 5 in hand after the first, and still slot 5 after the second; the host's own player's hand never changes

### Requirement: Heavy loads
A heavy find (the 55-gallon drum, the truck battery, the outboard motor; the rows of `heavy_loads.tres`) SHALL never be in an inventory: it lies in the world and is carried in both hands. A standing player with free hands who presses interact on it takes hold and carries it for as long as interact stays held; letting go leaves it where it is. A lone carrier moves at the find's solo share of their own speed (drum 0.45, battery 0.35, motor 0.3) with the find trailing half a tile behind; when a second player takes hold, both move at the pair's share (1.0) of walking speed with the find between them; at most two carry one find, and a player carries one find at a time. A player carrying never runs and uses no item. A carrier who goes down, is captured, dies, leaves the island, steps into water or is more than 2 tiles from the find lets go, and the find never moves onto water. The host decides who carries and where the find is and tells every client; a client's own player is slowed on the client too, and a client's own change to its copy reaches no one. Solo alternative: one offline player moves every find alone at its solo share; nothing about a heavy find needs a second player.

#### Scenario: Solo rolls a drum
- **GIVEN** one offline player beside a drum, holding interact and run and walking east
- **WHEN** 2 s pass
- **THEN** they have moved 2 s of walking speed times 0.45, the drum is half a tile behind them, and using an item is refused; when they let go the drum stays and their hands and speed are free

#### Scenario: Two carry at walking speed
- **GIVEN** two players either side of a motor, both holding interact and walking east
- **WHEN** 2 s pass
- **THEN** both have moved 2 s of full walking speed with the motor between them; when one lets go, the other moves at 0.3

#### Scenario: Water drops it
- **GIVEN** one offline player rolling a drum toward the shallows
- **WHEN** they step into the water
- **THEN** they no longer carry it and the drum lies on land

### Requirement: Delivering a heavy find
A carried heavy find that comes within reach of an unfinished build site or raft job whose recipe still needs that item SHALL go into it as one unit, counted as its carrier's deposit, and be gone from the world on every peer. A raft job ended by a launch lays a heavy deposit back beside the raft instead of returning it to an inventory. The drum is the input of the raft fitting *Tanque de flote* (1 drum, 1 rope, 15 s), which adds 30 to the raft's maximum and integrity and rides with the raft. A heavy find left within 2 tiles of any part of the built raft when that raft is launched rides with it, at most one per crossing, the nearest one, and the raft's launch prompt SHALL name it on every peer; it lies beside the raft site of whatever island the raft comes ashore on, the secret cay included, also when the landing takes the raft apart; a find a launch-ended job lays back beside the raft counts. There it SHALL lie on a dry cell with nothing standing on it, within 2 tiles of the raft's length, off the raft's own berth and off the arrow post's cell, near enough to the spot the raft is worked from that a job on the raft takes it without its being dragged; never on that spot, so that interact held there is the raft's. A raft that does not come ashore (lost at sea, or taken by the cutter with its party, sound or not) takes the find with it. When a split party's rafts leave one island on two crossings, each find is kept, and all of them come ashore with the raft that does. A route that leaves the raft on the beach (a swim, the dolphins, a boat) takes none. Other systems ask the island's keeper for the finds near a point and use one up. One offline player does all of it alone.

#### Scenario: Solo lashes the drum under the raft
- **GIVEN** one offline player who opened the float drum's job on a built raft and put in the rope
- **WHEN** they roll a drum to the job and then work the job for 15 s
- **THEN** the drum went in when it came within reach, never through their inventory, and the raft's maximum is 130 with the fitting on it

#### Scenario: A launch lays it back
- **GIVEN** a float drum job holding a drum
- **WHEN** the job ends unfinished
- **THEN** a drum lies by the raft and nobody carries one in their inventory

#### Scenario: Cargo
- **GIVEN** a battery within 2 tiles of the built raft, a motor beside it and a drum far away, on island 3
- **WHEN** the raft is launched and the party lands on island 4
- **THEN** the nearer of the two alone is gone from island 3 and lies within 2 tiles of the raft on island 4

#### Scenario: A swimmer takes no cargo
- **GIVEN** one offline player with a battery beside their built raft
- **WHEN** they leave by the swim
- **THEN** the battery still lies by the raft

#### Scenario: Solo, to the secret cay
- **GIVEN** a solo player whose raft carries a motor
- **WHEN** the needle takes them to the secret cay with the raft whole
- **THEN** the motor lies by the cay's raft site

#### Scenario: Solo, the raft is lost
- **GIVEN** a solo player whose raft carries a motor
- **WHEN** the raft breaks up at sea and they reach the next island
- **THEN** no motor lies there, then or after a later crossing

#### Scenario: Solo mends the raft with the motor lying there
- **GIVEN** one offline player whose worn raft brought a motor to a reef
- **WHEN** they stand where the raft is mended from and hold interact
- **THEN** the press is the raft's, and the motor lies beside her untouched

#### Scenario: Solo, at the raft's far end
- **GIVEN** one offline player who left a drum by the raft's land end and a motor three tiles further
- **WHEN** they look at the launch and then sail
- **THEN** the prompt said the drum goes, and it is the drum that lies by the raft on the next island

#### Scenario: Solo, rammed with the raft sound
- **GIVEN** a solo player whose raft carries a motor
- **WHEN** the cutter takes them and the raft was still sound
- **THEN** no motor lies on the island they are set down on, and no raft either

### Requirement: Walking through mangrove
On a mangrove cell the player SHALL move at half their land speed in every posture (walking 2 tiles/s, running 3, crouching 1, crawling 0.5), with the same energy per second as on sand, and stay hidden in any posture. A sunstroke's speed factor applies on top. The host and every client compute it from the same terrain, so a client's prediction agrees with the host. Hardwood hammock is walked at full speed. With exactly 1 player, offline, nothing differs.

#### Scenario: Solo walks the roots
- **GIVEN** a 1-player run, offline, a player with energy 50 walking upright on mangrove
- **WHEN** they walk for 4 s
- **THEN** they moved 8 tiles, their stealth state is hidden and energy is still 50

#### Scenario: Running in the roots
- **GIVEN** a player with energy 50 on mangrove
- **WHEN** they hold run for 10 s
- **THEN** energy is 45 and they moved 30 tiles

### Requirement: Falling off a cliff
A player whose step takes them from a cliff cell onto a water cell SHALL fall: the host takes `cliff_fall_health` (10) of their health once, with the cause `fall`, and the player is in the water, swimming. Every peer moves the body the same way; only the host harms it and counts the fall, and it tells every other peer, so the falling player's screen shows one line on the notice row and a splash, once a fall, however often a client replays its own steps; every peer sees the health it shows. A body that is down, captive, dragged or riding takes no step and never falls. With exactly 1 player, offline, nothing differs.

#### Scenario: Solo walks off a cliff
- **GIVEN** a 1-player run, offline, a player with health 100 on a cliff cell beside deep water
- **WHEN** they walk off the cliff into the water
- **THEN** their health is 90, the cause recorded is `fall`, they are swimming, and walking along the cliff top harmed them nothing

#### Scenario: A client falls
- **GIVEN** a host and a client on the rocky key, the client's player on a cliff cell beside deep water
- **WHEN** the client's player walks off the cliff
- **THEN** the host takes 10 health from that player once, the client's screen shows the same health, and the client's notice row shows the fall line once

### Requirement: The hurricane's wind
While the hurricane blows (weather-daynight "Hurricane boss"), every player who is exposed SHALL be pushed downwind by the hurricane's wind (1 tile a second, from the east toward the west), added to the velocity of their own movement on land and in the water, in every posture and whether or not they move; a player is exposed unless they stand on a roofed cell or in a pit that is not under water, or are downed, a captive, dead, aboard a vessel or riding a crossing. The push does not move a player into anything their own movement could not step into. The host applies it in its simulation of every player, and each client applies the same push to its own predicted player from the synced weather, the island's ground and the synced pits, so the owner's prediction agrees with the host. With exactly 1 player, offline, the lone player is pushed by the same rule.

#### Scenario: Solo leans into the wind
- **GIVEN** one offline player standing still on open scrub when the hurricane is blowing
- **WHEN** a second passes
- **THEN** they have moved about one tile west; walking east they make about three tiles in a second, walking west about five

#### Scenario: A pit holds them
- **GIVEN** one offline player standing in a pit on dry dune while the hurricane blows
- **WHEN** a second passes
- **THEN** they have not moved

#### Scenario: The client's prediction agrees
- **GIVEN** a host and a client on the storm key while the hurricane blows, the client standing still on open sand
- **WHEN** two seconds pass
- **THEN** the client's predicted position and the host's position for that player differ by no more than the movement sync's usual tolerance

### Requirement: The attack button
A press of `attack` (Space, the right trigger) SHALL ask the host to swing what the player holds. The host picks the nearest creature that can be struck within the weapon's reach, from where the player stands. When it finds none at the press it SHALL look once more, by the same rule, as the stroke is drawn across (a third of the swing's time, 0.08 s), with the same weapon still in hand and the player still able to swing: one that came into reach meanwhile is struck by that swing, and every peer is told so and draws the stroke toward it, where its drawing of that swing is still in the stroke; an arm already on its way down stays as it is, and the blow counts all the same. A swing that struck at the press does not look again, so no swing strikes twice; the energy, the noise of the swing and the wait for the next one are the press's, once. The hit SHALL do the weapon's damage (a bare hand's without a weapon) times the background's melee factor, times the sneak multiplier when the creature is asleep, tangled or after nobody. A swing SHALL cost energy and make noise, and the noise of a swing and of a landed hit SHALL carry its tuning radius times the background's noise factor (the Ex-militar's 0.5; 1 for anyone else). A landed hit SHALL spend a use of the weapon, and no swing SHALL be possible again until the weapon's period has passed. A downed, captive, resting or diving player SHALL not swing, and the press that gets a sleeper up is no swing (inventory-hud "No prompt for who rests"); one held by a boa or a crocodile still can (creatures-ai "A creature that is gone holds nobody": alone, it is a way out). Solo: works with exactly one offline player.

#### Scenario: Too soon
- **GIVEN** a player who just swung a spear
- **WHEN** they press attack 0.3 s later
- **THEN** nothing happens

#### Scenario: A sneak hit
- **GIVEN** a crab that is after nobody
- **WHEN** a player hits it with a machete
- **THEN** it takes three times the machete's damage

#### Scenario: The Ex-militar fights quietly
- **GIVEN** one offline Ex-militar who swings at nothing
- **WHEN** the swing's noise is made
- **THEN** it carries half the tuning's swing radius

#### Scenario: A creature in mid-attack
- **GIVEN** one offline player with a knife beside a barracuda darting at them
- **WHEN** they hit it
- **THEN** the blow does the knife's damage with no sneak multiplier

#### Scenario: Solo, a dog in the air
- **GIVEN** one offline player with a machete, and a feral dog a tile and a half past its reach that leaps at them at 8 tiles a second
- **WHEN** they press attack and the dog is in reach as the blade crosses
- **THEN** the dog loses the machete's damage once, on that step, and the machete one use

#### Scenario: Solo, once a swing
- **GIVEN** one offline player whose press struck a crab, and a second crab that runs into reach before the blade crosses
- **WHEN** the blade crosses
- **THEN** neither crab loses anything more

#### Scenario: Solo, nobody comes
- **GIVEN** one offline player who swings at the air
- **WHEN** the blade crosses and nothing is in reach
- **THEN** it is a miss, and a crab that comes into reach one step later is not struck by it

#### Scenario: A guest's early swing
- **GIVEN** a host and a client, and a crab that comes into the client's reach just after their swing reaches the host
- **WHEN** 0.1 s pass on the host
- **THEN** the crab is struck once by the client's swing, and both peers see its flash

#### Scenario: Solo, woken with the attack button
- **GIVEN** one offline player asleep with a machete selected, a crab in reach
- **WHEN** they press attack
- **THEN** they get up, the crab loses nothing and the machete no use

### Requirement: The camera shakes on a big hit
The local player's camera SHALL shake when their health drops by 12 or more at once, harder the bigger the hit, and settle within half a second at full shake. "Temblor de pantalla" sets how much of it shows: all, 0.4 of it, or none.

#### Scenario: A shark's strike
- **WHEN** the local player loses 25 health at once
- **THEN** the camera shakes and settles

#### Scenario: A small hit
- **WHEN** the local player loses 4 health
- **THEN** the camera does not shake

#### Scenario: Solo
- **WHEN** one player offline is struck by a shark
- **THEN** their camera shakes

#### Scenario: No shake
- **GIVEN** "Temblor de pantalla" on "Nada"
- **WHEN** the local player loses 25 health at once
- **THEN** the camera stays still

### Requirement: Bulkheads stop a step
A player's own step, a drag and a current SHALL stop at a bulkhead cell: the body's feet, a box 10 px wide and 6 px deep, never enter one. A step into a wall at a slant SHALL slide along it. A body that somehow stands in a wall SHALL walk out freely. Every other ground SHALL be walked as before. Every peer SHALL compute the same step from the same ground, so a client's prediction holds at a wall. Nothing thrown, dropped or laid SHALL come to rest in a bulkhead.

#### Scenario: Solo walks into a wall
- **GIVEN** a 1-player run, offline, with the player in the galley
- **WHEN** they hold up against the hull's north side for 2 s
- **THEN** they stand still beside the wall, still in the galley

#### Scenario: Sliding along a wall
- **GIVEN** a player beside a bulkhead
- **WHEN** they walk at a slant into it for 1 s
- **THEN** they move along the wall at that direction's share of their speed and never enter it

### Requirement: Rotten deck plates
A rotten plate SHALL hold a player who crouches or crawls for as long as they like. The host SHALL count the time a player spends upright on rotten plates, in a row, whichever plates they are; the count empties when they crouch or step onto anything else. At `hold_s` (0.6 s) the plate underfoot SHALL give: it becomes a hole into the flooded hold (shallows) for the rest of the stay, the player loses `fall_health` (10) with the cause `fall` and starts bleeding, and they read that the deck gave. So one or two plates can be walked over, and three cannot. A player who is downed, dead, captive or gone SHALL break nothing, nor SHALL a companion or a creature. From the moment they stand upright on a rotten plate the player SHALL hear it creak and see it shake. Bulkheads and sound decks never give.

#### Scenario: Solo falls through the passage
- **GIVEN** a 1-player run, offline, at the passage's sound end, with full health
- **WHEN** they walk straight down it, upright
- **THEN** the third rotten plate gives under them, they have lost 10 health with the cause `fall`, they bleed, and that cell is shallows

#### Scenario: Solo goes on all fours
- **GIVEN** a 1-player run, offline, at the same place
- **WHEN** they cross the passage crouching
- **THEN** they reach the far side with no health lost and every plate whole

#### Scenario: A hole is no dead end
- **GIVEN** every rotten plate of the ship broken
- **WHEN** the cells one player can reach are listed
- **THEN** they are the same as before, the holes included

#### Scenario: A step or two holds
- **GIVEN** a player walking upright over two rotten plates in a row onto sound deck
- **WHEN** they have crossed
- **THEN** both plates are whole

### Requirement: A heavy find already at the site
When a player presses at an unfinished build site or raft job to put in what they have, or chooses a job in the raft's list, every heavy find it still needs that lies within a hold's reach of it (of any spot along the raft, for the raft's site and jobs), in nobody's hands or in the presser's, SHALL go in too, the nearest first, as that player's deposit. It SHALL wait for that press or choice, and a find in another player's hands SHALL stay there. One offline player needs nobody else for it.

#### Scenario: Solo, the motor was there first
- **GIVEN** one offline player with two ropes who dragged an outboard up to the built raft
- **WHEN** they choose *Motor en la popa* in the raft's list
- **THEN** the ropes and the motor are in, and one press starts the work; a second motor out of reach and a drum beside the first stay where they lie

#### Scenario: Solo, a launch lays it back
- **GIVEN** a job that took a motor with a press
- **WHEN** the job ends unfinished
- **THEN** the motor lies by the raft again

#### Scenario: Somebody else's hands
- **GIVEN** two players at the job, one of them holding the motor it needs
- **WHEN** the other presses
- **THEN** the motor stays in its carrier's hands

#### Scenario: A client's press
- **GIVEN** a host and a client, and an outboard lying by the raft
- **WHEN** the client, with the ropes, chooses *Motor en la popa*
- **THEN** the job has all it needs on both peers and the motor is gone from both

### Requirement: One press instead of a hold
With "Un toque en vez de mantener la tecla" a press of interact SHALL stay held after the key comes up for as long as what it began goes on: a timed hold still filling (except the one that ends one's own wait on the ground, survival-meters "Nothing left to wait for"), a staged site with work left, a paddle, the hold-on point before a swell, a fish on the line, a downed teammate dragged or a heavy find carried. It lets go with the next press, which does nothing else; when the player walks after standing still at the work, except while dragging or carrying; and when the work ends, a line parts, a window opens or the player falls. When work that lasts as long as the button (a stage, a paddle, a drag, a carry, a fish) ends by itself with the player standing, a press in the next 0.3 s SHALL begin nothing: it was on its way to let go. While something grips the player one press gets loose as steady tapping does. It shapes only this peer's own intents, so the host's rules, times and costs are the same. Keeping the key down works as without it. The keys that use an item, hand one over, show its card and open the quick chat take one press as well. With 1 player it works offline.

#### Scenario: The raft by one press
- **GIVEN** exactly 1 player with the option on at the raft's site, the stage's inputs in
- **WHEN** they press interact once and let go
- **THEN** the work goes on until they press again, walk away or the stage is done

#### Scenario: A quick press stays a quick press
- **GIVEN** the option on and two things to pick up
- **WHEN** the player taps interact twice
- **THEN** both are picked up

#### Scenario: Option off
- **GIVEN** the option off
- **WHEN** the player lets go of interact
- **THEN** the work stops at once

#### Scenario: A press that came late
- **GIVEN** exactly 1 player with the option on, reeling a fish by one press
- **WHEN** the fish comes aboard and they press interact 0.1 s later, and again a second later
- **THEN** the first press starts nothing and the second begins what the prompt says

#### Scenario: The line parts
- **GIVEN** exactly 1 player with the option on, reeling a fish by one press
- **WHEN** the line parts
- **THEN** the press is over and the line is not cast again by itself

### Requirement: Crouch and run by one press
With "Agacharse y correr con un toque" a press of crouch SHALL duck the player until the next press, and a press of run SHALL make them run until the next press or until they have stood still for 0.5 s. A dive begun by one press lasts until the next press or the end of the air, and the next dive takes a press of its own. Walking into the water while ducked does not dive. With the option on or off, the press that closes the run menu, or a page opened from play, SHALL begin no crouch, no run and no hold; a crouch held down since before the menu opened goes on after it.

#### Scenario: Past the guard
- **GIVEN** exactly 1 player with the option on
- **WHEN** they press crouch once and walk
- **THEN** they walk crouched until they press it again

#### Scenario: Out of air
- **GIVEN** a player diving by one press
- **WHEN** the air runs out
- **THEN** they come up, and one press dives again

#### Scenario: B puts the map away
- **GIVEN** exactly 1 player, offline, with a gamepad, the option on and the map open
- **WHEN** they close it with B
- **THEN** the run goes on with the player standing, and the next B ducks them

### Requirement: A trail cut through the mangrove
A player who stands on mangrove ground with an item in hand that can cut a path (the trail's data names the capability: CUT_PATH, the machete's) SHALL cut the cell they stand on, once: the host decides it each physics frame for every player on the island who is alive, on their feet, nobody's captive and not taken. A cut cell lasts the stay. On a cut mangrove cell any player wades at the trail's share of their speed (0.8) instead of the mangrove's half, and with a cutting tool in hand a player wades uncut mangrove at the trail's share too. The tool in hand loses one use for every 10 new cells that player cut; a cell already cut costs nothing. A cut cell is still mangrove for everything else: it still hides a player, still shades, keeps no rain off and floods with the tide (flooded, it is water). Bare hands and tools without the capability cut nothing. Each peer draws the cut cells as trampled mud and stumps, under the players; drawing never changes the simulation. Solo: the one offline player cuts and wades the trail alone.

#### Scenario: Solo, the machete opens the roots
- **GIVEN** one offline player on the mangrove key, walking east through the roots for half a second
- **WHEN** they walk bare-handed, then again with the machete in hand, then again with nothing in hand
- **THEN** they cover half a walk the first time, 0.8 of a walk the second, and 0.8 of a walk the third on the trail the machete left, and they are hidden in the roots each time

#### Scenario: The machete wears every ten cells
- **GIVEN** a player with a fresh machete in hand
- **WHEN** they cut nine new mangrove cells, then a tenth, then walk the same ten again
- **THEN** the machete loses no use after nine, one use at the tenth, and none for the cells already cut

#### Scenario: Nothing is cut without the tool
- **GIVEN** a player on mangrove ground with nothing in hand, or with pliers
- **WHEN** the host steps the trail
- **THEN** no cell is cut and the player wades at the mangrove's half

### Requirement: The interact reach
A player's hands SHALL reach 1.5 tiles, from the player's position to the thing's, so a thing answers from each of the eight cells around it. Wherever a requirement says that a player acts on something, or on a teammate, within 1 tile (pick-ups, palms, benches, build sites, signs, the raft's locker, handing over, a cure or a revive), it is this reach. A press being held keeps its target for 2 px more. Exactly 1 player, offline, has the same reach.

#### Scenario: The corner cell reaches, solo
- **GIVEN** one offline player standing in the cell diagonal to a coconut palm
- **WHEN** they look at the prompt and hold interact for the climb's time
- **THEN** the prompt names the palm and the player gets a coconut

#### Scenario: Two cells away does not
- **GIVEN** one offline player two cells from a palm with nothing nearer
- **WHEN** they press interact
- **THEN** no prompt shows and nothing happens

### Requirement: A long thing answers along its length
A thing drawn along several cells SHALL be within reach from the nearest of the cells its picture covers, not from one point: the raft's building site, and the finished raft's work (its list, or the job laid on it), from anywhere on the raft as she is drawn, six tiles long and three deep, on whichever side of her cell and however many rows south of it she lies (art-pass "Raft site and raft"), and from a hand past any side of her; her work also from its work point's own spot. The launch stays at the raft's own cell. Where the raft's work comes before the launch (escape-routes "Raft work comes before the launch") the raft's own cell counts as the work's spot too. The prompt, the hold, the materials laid down and the work all use the same measure. Which of two things within reach is the nearer ("Interaction") SHALL be told from each thing's own spot, so what stands beside a long thing or under its far end gets the press of whoever stands at it. Exactly 1 player, offline, the same.

#### Scenario: Solo, at the raft's far end
- **GIVEN** one offline player carrying the first stage's materials, beside the end of the raft away from the water
- **WHEN** they hold interact
- **THEN** the prompt names the raft, the materials are laid down and the work goes on

#### Scenario: Solo, on the raft's deck
- **GIVEN** one offline player and a beached raft that will not sail, on a shore where she leans west on her own row, and on one where she leans east two rows south of her cell
- **WHEN** they stand anywhere on her picture, the deck's far side included, or half a tile past its edge
- **THEN** the raft's list has the button, and before she was built her site had it

#### Scenario: Solo, the raft's list from the bow
- **GIVEN** one offline player at the end of a beached raft away from its cell, on the side its work point is not on
- **WHEN** they press interact and walk one step along the raft
- **THEN** the raft's list opens and stays open

#### Scenario: Solo, at a palm under the raft
- **GIVEN** one offline player at the foot of a palm that stands two tiles along the raft's site
- **WHEN** they look at the prompt, and again a step nearer the site's cell with the palm behind them
- **THEN** the first names the palm and the second the raft

### Requirement: A nest is a thing
The crab nest SHALL have the base interact priority, a thing's: among it and the pick-ups, caches and structures within reach the nearest wins ("Interaction"). A creature that can be shooed keeps the higher one. The same with exactly 1 player, offline.

#### Scenario: Solo picks up the rope beside the nest
- **GIVEN** one offline player standing on a rope a tile from a quiet crab nest
- **WHEN** they press interact once
- **THEN** the rope is in their bag and the nest is as it was

#### Scenario: Solo at the nest
- **GIVEN** the same player standing at the nest, with the rope still a tile away
- **WHEN** they hold interact
- **THEN** the nest is kicked in

### Requirement: Going down lets go
A player who goes down, or whose client drops, SHALL let go at once of whatever their press held: the hold is cancelled on the host and a teammate they were dragging can be taken by the next player. With exactly 1 player nobody is dragged, and a last stand cancels the hold the same way.

#### Scenario: Whoever drags drops
- **GIVEN** three players, Dayana dragging Papo by one press
- **WHEN** Dayana's client disconnects
- **THEN** Papo lies where he was, and the host can drag him at once

#### Scenario: Solo
- **GIVEN** exactly 1 player halfway through a hold
- **WHEN** they fall into their last stand
- **THEN** the hold is over and gives nothing

### Requirement: The edge of the map
A player's own movement (steps, strokes, dives, the current's drift and the hurricane's push) SHALL NOT take them nearer than half a tile to the edge of the ground their camera is kept inside: the island's map, or the sea of the crossing they ride. The host applies it to every player and a client to its own predicted player, from the same ground, so both stop at the same place. A captive carried by the soldiers is not held. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, swimming out to sea
- **GIVEN** one offline player with energy, swimming west beside the west side of the island's map
- **WHEN** they keep swimming west for 6 s
- **THEN** they are half a tile from the edge, in the picture, and can swim back east

#### Scenario: The hurricane blows them out
- **GIVEN** one offline player in the water on the storm's lee side while the hurricane pushes them west
- **WHEN** the wind takes them to the edge of the map
- **THEN** they stop there, still in the picture

#### Scenario: A friend at the edge
- **GIVEN** a host and a client whose player swims at the edge of the map
- **WHEN** they keep swimming at it
- **THEN** the host and the client show them at the same place, half a tile from the edge

#### Scenario: Hauled off by the boat
- **GIVEN** a captive sitting in the soldiers' dinghy
- **WHEN** it leaves past the edge of the map
- **THEN** the captive goes with it

### Requirement: One's own swing shows at once
A client SHALL see and hear its own player's swing on the frame of the press, by the same rules the host has for who may swing, with what and how soon ("The attack button"), and only once, however late the host's word of it comes. A thrown weapon SHALL be drawn when the host says so, and so SHALL a swing at a ball pitched to the player ("Batting"), once and with the stick, and any swing while the player's steps do not reach the host. The harm, and the mark of it on the creature, SHALL be the host's. The host SHALL take a client's swing up to 0.15 s before the weapon's period has passed, and the next period SHALL end no sooner for it. The host's own player, and one player alone offline, SHALL swing as always: on the frame of the press and with no slack.

#### Scenario: A blow from another house
- **GIVEN** a client whose line takes 0.25 s there and back
- **WHEN** its player swings at a crab
- **THEN** their arm swings on that frame, the crab flashes 0.25 s later, and no second swing is drawn

#### Scenario: Two blows an uneven line brings together
- **GIVEN** a client who swings twice, a weapon's period apart, on a line that brings the second one 0.1 s sooner than the first
- **WHEN** both reach the host
- **THEN** both are swung, and a third one 0.1 s too soon is not

#### Scenario: The host stops for a moment
- **GIVEN** a client who presses attack as the host stops for 1.7 s
- **WHEN** the host goes on and its word of the swing comes
- **THEN** no second swing is drawn

#### Scenario: A ball thrown from another house
- **GIVEN** a client with the baseball in hand and a crab in its reach
- **WHEN** they press attack
- **THEN** the arm throws once, when the host's word comes, with the ball leaving the hand

#### Scenario: At bat from another house
- **GIVEN** a client with a stick in hand and a coconut a friend has pitched to them
- **WHEN** they press attack before it arrives
- **THEN** nothing is drawn at the press, and as the host tells how it went their stick is seen and heard once

#### Scenario: Aboard the raft
- **GIVEN** a client on a crossing, where the host refuses every swing
- **WHEN** they press attack
- **THEN** nothing is drawn, as for the host's own player

#### Scenario: Still recovering
- **GIVEN** a client who has just swung
- **WHEN** they press again 0.3 s later
- **THEN** nothing is drawn and nothing is asked of the host

#### Scenario: One player alone
- **GIVEN** a run with exactly one player
- **WHEN** they press attack
- **THEN** the swing is drawn once, on that frame

### Requirement: A sign yields to what is used
While something wide (a bench) is in reach too, a sign SHALL count as 12 px farther than it is in telling which of two things is the nearer, so the bench gets the press unless the player is plainly at the sign. Anywhere else a sign counts as near as it is, so a find beside it does not take the press of whoever reads it. The rule reads only where things stand, so the host and the prompt agree. Exactly 1 player, offline, the same.

#### Scenario: Solo, between a bench and its sign
- **GIVEN** one offline player halfway between a workbench and a sign two tiles below it
- **WHEN** they press interact
- **THEN** the bench's list opens; at the sign's foot, the sign is read

### Requirement: What a site waits for comes first
While a building site has no work to do because it waits for materials and the player has none of them, nor lies a heavy find it needs beside it, a find it waits for that lies within the player's reach and fits their bag SHALL get their press before the site. With one of them in the bag, or work to do, the site SHALL get it as before. Exactly 1 player, offline, the same.

#### Scenario: Solo, a rope on the raft's site
- **GIVEN** one offline player with an empty bag, standing at an empty raft site with a rope lying on it a step away
- **WHEN** they look at the prompt
- **THEN** it offers to pick up the rope, and once it is in the bag it offers to build

#### Scenario: Something it does not ask for
- **GIVEN** the same player, with salt lying there instead
- **THEN** the prompt offers to build

#### Scenario: Work to do
- **GIVEN** a site with all its stage needs, and a plank lying on it
- **THEN** the prompt offers to build

### Requirement: Beside the raft is beside her as she is drawn
Where "Delivering a heavy find" says within 2 tiles of any part of the built raft, the raft SHALL be the six tiles by three that she is drawn on: a find on her deck or within 2 tiles of any of its cells rides with her, and the launch prompt names it. Of several, the nearest to her deck rides; of those on it, the nearest to the cell she sails from. Exactly 1 player, offline, the same.

#### Scenario: Solo, at the far end
- **GIVEN** one offline player whose raft lies on the beach and who rolled a battery to the cell just past her far end
- **WHEN** they stand at her launch and set off
- **THEN** the prompt named the battery, and it lies beside the raft on the next island

### Requirement: A site goes before its bench
With a workbench's press due by "Interaction", a site ordered at a bench that lies within reach and that the player can put something in or build SHALL get the press instead, the nearest of several, so that the press after an order is the site's wherever within reach it was laid. One laid two cells off (ordered from right behind a bench under a roof) has to be walked to first, and until then the bench answers. With nothing the player can do there, and once it is built, the bench answers. The host and every client pick alike. The same with exactly 1 player, offline.

#### Scenario: Solo right against the first bench
- **GIVEN** one offline player with the fire's wood, right against the south side of the first cay's bench, who has just ordered a fire that was laid beside them
- **WHEN** they press interact again
- **THEN** the wood goes into the site and the crafting list stays shut

#### Scenario: Solo with nothing for the site
- **GIVEN** the same player with empty hands
- **WHEN** they press interact
- **THEN** the crafting list opens

### Requirement: What is taken away under a hold
When the thing a player holds interact on is taken out of the world (a raft the hurricane breaks, a person who leaves), the hold SHALL end in that same tick and SHALL use nothing, also when it was about to be complete. The button still held, a new hold MAY start from 0 s on whatever is in reach then.

#### Scenario: Solo, the hurricane takes the raft from their hands
- **GIVEN** one offline player on the storm key with an untied raft, one hundredth of a second from the end of the launch hold
- **WHEN** the hurricane comes in and breaks the raft
- **THEN** no crossing starts, no error is written and the hold is over
