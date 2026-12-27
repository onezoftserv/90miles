## ADDED Requirements

### Requirement: On the staff
At the hotel ("The hotel" of `island-generation`) a player who wears its cap ("The hotel's cap" of `crafting-inventory`) SHALL pass for one of the staff, at any hour, with a wristband on or without one, while neither of the two things below shows. The caps hang on a rack in the lobby, at (33,21): one for every two players who land and never less than one (1, 1, 2 and 2 for one to four; data). One press gives one to whoever has none on their head or in their bag. It is handed over as anything else is, and one that has lain about for 20 s (data), or whose wearer has left the game, is back on the rack. Nothing of what gives a guest away shows on them but two things ("What shows"): the crouch, and an errand whose time is up ("Errands"). They run, hold any tool, carry in both arms, and work at the raft, the workbench or a building site, and nobody minds, because that is what working looks like. The guard greets each cap once a day and once a night, and he, the lifeguard, the man of the pedal boats, the cook and the chambermaid speak to them as to one of their own (`lines.md`); the buffet gives them no plate. When a player with the cap is walked out, the cap goes back on the rack, and the first time in the run the black screen says that the shift is over. The first cap a player ever puts on brings a notice of what it is for. A run taken up again at the hotel begins the stay anew: every cap on the rack, no errand, four tips, a cup at the counter and a guard who has had none. With exactly 1 player, offline, the same: one person can be a guest in the morning and staff by night.

#### Scenario: Solo, somebody who works here
- **GIVEN** one offline player at three in the morning with the cap on, a machete in hand and three planks in the bag
- **WHEN** they run past the guard
- **THEN** he asks whether they started today, calls nobody, and goes on

#### Scenario: Solo, something on the ground
- **GIVEN** the same player
- **WHEN** they crouch 3 tiles from him for more than a second
- **THEN** he calls them by it, and when they stand up he tells them to carry on

#### Scenario: Solo, across the road for it
- **GIVEN** one offline player who has just landed at night
- **WHEN** they cross to the lobby while the guard is by the boats and press at the rack
- **THEN** they have a cap some 10 s after the landing if they walk, and nobody saw them under that roof

#### Scenario: Solo, the end of a shift
- **GIVEN** one offline player with the cap and a wristband on, walked out over an errand
- **WHEN** the picture comes back
- **THEN** they are at the stop with the wristband and without the cap, and the cap is on the rack again

#### Scenario: Three guests and one who works
- **GIVEN** four players, three with a wristband and one with the cap, by day
- **WHEN** the one with the cap carries four poles past the lifeguard and the guard, and the others walk by with nothing
- **THEN** nobody is called

### Requirement: Errands
A cap SHALL be asked for things. By day, from eight in the morning to six in the evening, the guests ask whoever wears one, is on their feet and is within 24 tiles of whoever asks (data: as far as the megaphone is heard): the nearer of the two on the rim of the pool, for ice or a towel, or Doreen, once a stay, for a picture. By night, from six in the evening to eight in the morning and not while he stands at the show, the guard asks whatever cap on its feet comes into his sight, but nothing of one he greeted less than 6 s ago (data), so that both can be read: to shut the tap, to turn off the buffet's light, which he asks only while the buffet is closed, or to hang a towel on the line. By day they come round in this order: ice, a towel, the picture; by night: the tap, the light, the towel; which one each stay begins with comes from the run's number, with dice of its own, and one that cannot be asked is passed over. A towel is asked for only while one lies on a chair or the line, or that player has one. A player has one errand at a time, two players never the same one, and 40 s (data) go by between the end of one and the next. It is said aloud, the row of the meters' window names it with the time that is left ("Guest, or what shows" of `ui-shell`), and a mark at the place to go to is seen by that player alone. They are done like this:

- **the ice**: a hold of 1 s at the buffet's counter puts a glass on a tray, and a press hands it over; it melts in 4.5 s (data), which is what is left of the quarter of an hour that the program in the lobby gives it.
- **a towel** for a guest: any hotel towel, from a chair, the line, the bag or the shoulder, handed over with a press; the guest keeps it. The mark is over the nearest one that lies on a chair or the line until the player has one, and then over the guest.
- **the picture**: Doreen has them stand still on four rings one after another, (15,28), (15,26), (15,24) and (15,22), farther back each time. On each of the first three she looks for 2 s (data) and says what is missing, and only then is the next ring there; the last is in the pool, where a hold of 1 s takes it.
- **the tap** at (23,15) and **the light** at the counter: a hold of 2 s.
- **the towel** by night: any hotel towel hung on the clothesline, a hold of 1 s; it stays there and can be taken as any other.

A tray fills both hands and is no heavy load ("Heavy loads" of `player-movement`): nothing is held down to carry it, and its holder walks and runs at their own speed, uses no item, takes nothing else in both arms and begins no other hold. Crouching keeps it, and so does swimming: it goes on the water before whoever swims. The key that puts a thing down puts it down; it is gone then, and when its holder dives, falls, is walked out, disappears on the stage or takes the cap off, and another glass can be had at the counter.

An errand has 40 s (data). When they are up whoever asked says so once, and from then on it shows on whoever has it, while they wear a cap, until it is done. At eight in the morning and at six in the evening, when who asks changes, every errand is over, late or not, with nothing paid and nothing showing; a glass that was for it is gone with it, and the 40 s of rest begin. An errand is the player's and not the cap's: with the cap off it shows on nobody, nobody asks for anything else and its seconds run on, and whoever puts a cap on again has what is left of it, or what shows. A guest tips the first four of a stay, for the whole party: a chavito, a beer, a chavito, a lighter (`cuc_coin`, `cerveza`, `lighter`), into the bag or at the player's feet, and after that they are thanked; what comes late or melted is taken with thanks and no tip. For each of the first three done for him in a stay the guard tells a story, the first of his three that the player's profile has not heard, and whoever did it gains 3 Ánimo; after that he only thanks them. All numbers are data. With exactly 1 player, offline, the same.

#### Scenario: Solo, ice at ten past ten
- **GIVEN** one offline player with the cap on, at the raft at ten past ten in the morning, whose stay begins with the ice
- **WHEN** they are asked for it, run to the counter, and are by the guest 4 s after the glass was filled
- **THEN** it has not melted, they have a chavito, and nobody asks them for anything for 40 s

#### Scenario: Solo, it used to be ice
- **GIVEN** the same player who stops on the way until it has melted
- **WHEN** they hand it over
- **THEN** the errand is done and there is no tip

#### Scenario: Solo, run with it
- **GIVEN** the same player with the tray in hand
- **WHEN** they run
- **THEN** they run as fast as with nothing in hand, with no button held for the tray, and nothing shows

#### Scenario: Solo, one step back
- **GIVEN** one offline player with the cap on whom Doreen has asked for a picture
- **WHEN** they stand on each ring until the next is there, and hold on the last
- **THEN** some 10 s after the first they stand in the pool, soaked, the picture is taken, and she says that everything is in it but her

#### Scenario: Solo, on second thoughts
- **GIVEN** one offline player who was asked for a towel 30 s ago
- **WHEN** they take the cap off with nobody looking and put it on again 5 s later
- **THEN** with it off nothing shows and nobody asks for anything, and with it on again the towel is still asked for, with 5 s left

#### Scenario: Solo, he never got his towel
- **GIVEN** one offline player with a guest's errand whose 40 s are up, in the guard's sight by day
- **WHEN** they hand the thing over within 6 s of his call
- **THEN** he tells them to carry on

#### Scenario: Solo, six o'clock
- **GIVEN** one offline player who was asked for ice at a quarter to six in the evening and has the glass in hand as it strikes six
- **WHEN** they walk past the guard
- **THEN** the glass is gone, nothing shows, and he asks for nothing of his own until 40 s later at the earliest

#### Scenario: Solo, a story a night
- **GIVEN** one offline player with the cap on who never heard any of his stories, and who has shut the tap for him
- **WHEN** they press nothing more
- **THEN** he tells of the warehouse, they have 3 Ánimo more, and in their next run at a hotel the first story is another

### Requirement: Coffee for the guard
Once a stay, by day, the buffet's counter SHALL give a cap without an errand one cup of coffee for Evelio. It is carried as a tray is ("Errands"), but whoever runs for more than half a second, swims, is hit or puts it down spills it, as being walked out, disappearing on the stage or taking the cap off does, and there is no other. While it is in hand nobody asks that player for anything, and the 40 s of rest begin when it is given or spilled. It is given to him with a press, anywhere on his road, also while he is calling somebody, and he drinks it as he walks: every call of his that is under way is over, and until six the next morning he calls nobody, asks for nothing, tells each player he would have called that there is no hurry, once, and does not come when the lifeguard calls him. He says why. The chambermaid tells of it to whoever wears the cap by day while the cup is still at the counter. With exactly 1 player, offline, the same.

#### Scenario: Solo, savoring
- **GIVEN** one offline player who gave him the coffee at eleven in the morning
- **WHEN** they cross his light at ten at night with no cap, no wristband and four planks in the bag
- **THEN** he tells them that there is no hurry, and the first time he calls anybody is after six the next morning

#### Scenario: Solo, a national tragedy
- **GIVEN** one offline player with the cup in hand
- **WHEN** they run for a second
- **THEN** it is spilled, they say so, and the counter gives no more coffee that stay

#### Scenario: Solo, not now
- **GIVEN** one offline player on the way from the counter with the cup, 5 tiles from a guest on the rim
- **WHEN** they walk by
- **THEN** nobody asks them for anything, and the mark they see is over the guard

#### Scenario: One works for four
- **GIVEN** a host with the cap on and three clients without wristbands, by day, one of whom he is calling
- **WHEN** the host gives him the coffee
- **THEN** that call is over, the clients carry what they like past him, and the lifeguard's whistle still blows, with nobody coming for it

### Requirement: The pool game
At eleven in the morning and at four in the afternoon Yusimí SHALL hold a game on the stage by the pool, (23..26,21..22), for some 20 s. She announces it 10 s before through a megaphone, heard to 24 tiles. As it starts she asks whoever passes for a guest, is on their feet on dry ground and in the open, with no talk and no hold under way, and is within 6 tiles of the stage, where they are visiting from, and the player answers over their head. Her first call comes 5 s later (data), and whoever of them is still within 6 tiles is in the game: whoever walked on was never in it. She calls six times. The first call is to be a statue, none is the same as the one before it, and the rest comes from the run's number and the hour; the first three hold for 3 s each and the last three for 2 s (data):

- **to walk** is to take steps without crouching, at any pace, the crawl of somebody with no energy left included;
- **to be a statue** is to take none, upright or crouched;
- **to get down** is to crouch, moving or not.

A player has 1 s (data) to be doing it, as the host has their body, and does it until the next call. Whoever does not, within 6 tiles of the stage, is out, with applause, and free to go. Farther than that nobody is put out and nobody wins, and whoever goes farther than 9 tiles before it is over, without having been put out, is a guest who left halfway: for 20 s that shows ("What shows"). Whoever is still in it at the end, within 6 tiles, has won: 6 Ánimo, and the party's first winner of a stay a bottle of rum (`rum`), the one with the lowest peer id if several win at once. Nothing else shows on whoever is in it, nor for 1 s after they are out of it. If nobody stayed for the first call, or it is over and nobody has won, she says that the pool has. A cap is not in the game. The first game a player is ever in brings a notice of how it goes. Everything is data. With exactly 1 player, offline, she plays with that one.

#### Scenario: Solo, a star
- **GIVEN** one offline player with a wristband on, 3 tiles from the stage at eleven in the morning
- **WHEN** they stay, and do each of the six things within a second and until the next
- **THEN** they have won, with 6 Ánimo more and a bottle of rum, 15 s after the first call

#### Scenario: Solo, only passing
- **GIVEN** one offline player with a wristband on who walks along the paving 5 tiles from the stage as it starts
- **WHEN** they answer her and walk on
- **THEN** they are more than 6 tiles away at her first call, were never in the game, and nothing shows

#### Scenario: Solo, somewhere to be
- **GIVEN** one offline player in the game, 5 tiles from the stage as she makes her second call
- **WHEN** they walk straight off to the paving, 10 tiles from the stage, in the guard's sight
- **THEN** nobody put them out, and he calls them because they are leaving before anybody has lost

#### Scenario: Solo, a polite way out
- **GIVEN** one offline player in the game, 2 tiles from the stage
- **WHEN** they do nothing of what the second call asks, are out with applause, and walk away
- **THEN** nothing shows

#### Scenario: Solo, not today
- **GIVEN** one offline player who hears the megaphone from the rack in the lobby, (33,21)
- **WHEN** they stay there until it is over
- **THEN** nobody asks them anything

#### Scenario: Two of four win
- **GIVEN** four guests in the game, of whom two miss a call
- **WHEN** it is over
- **THEN** the other two have 6 Ánimo more each, there is one bottle of rum, and the ones who were out could leave

### Requirement: The magician
At a hotel with the magician ("The show"), El Gran Pepín SHALL ask for somebody who wants to disappear at half past nine, half past ten and half past eleven at night, for 10 s (data) each. In those seconds the guard has eyes for the trick alone: he calls nobody, and whoever he had called is let be. One living player within 3 tiles of the stage can press to go up: on the others' screens they stand at his left hand behind the cloth, there is a puff of smoke, their own picture is black for 4 s (data) with a line, and they stand under the thatched umbrella by the pedal boats, (17,43), with a rope made of handkerchiefs (`rope`, 1, once a stay) and all they had, but for what was in both arms, which stays by the stage. When their picture is back he calls for them to reappear, in vain, and they, wherever they are, and every living player within 10 tiles of the stage gain 4 Ánimo, once a stay. If nobody goes up he does it himself. With exactly 1 player, offline, that player can be the one, and reads him calling from the beach.

#### Scenario: Solo, gone
- **GIVEN** one offline player who comes up to the stage as he asks, with the guard 5 tiles away
- **WHEN** they press to disappear
- **THEN** 4 s later they stand by the pedal boats with one rope and 4 Ánimo more, nobody called them, and he is heard asking them to reappear

#### Scenario: Solo, once is enough
- **GIVEN** the same player at half past eleven
- **WHEN** they go up again
- **THEN** they disappear again, and there is no second rope and no more Ánimo

#### Scenario: A friend in the front row
- **GIVEN** a host who goes up and a client who watches
- **WHEN** the smoke clears
- **THEN** the client sees an empty stage and hears the applause, and the host is by the boats on both peers

### Requirement: The conga
At a hotel with the conga ("The show") the singer, the trio and the guests who dance SHALL go behind the guard, two by two, along the last 8 tiles he has walked, each time he sets off from the corner by the pool toward the boats between nine at night and midnight, there and back to that corner. As he sets off those are the 8 tiles of paving before the stage, (20..27,24), whichever way he had come to the corner. He sets off as a party lands ("The guard's round"), and at ten and at eleven if he stands at that corner; if the hour finds him anywhere else there is no trip, and he does not jump. Whenever he is on no such trip they play and dance on the stage, but for the 3 s before he sets off and the 8 s after he is back at the corner, in which they walk between it and the road; and if he walks somebody out on the way the line dances back up the road to it without him. He leads it with his lantern, and says that he is not dancing. Whoever is on their feet within 1.5 tiles of those 8 tiles of road, whichever way he faces and whether the line walks or stands, is one of those who dance; and so is whoever is within 4 tiles of the end of his road (data), from the moment he stands there until the last of the line has left it. Nothing shows on them, he does not call them whatever they carry or do, whoever he had called is let be, and every 2 s in it give 1 Ánimo, 6 at most a night. Whoever else he sees he calls as ever. Everybody in the line is drawn by each peer from the clock and his round alone, can be walked through, and sees nobody. When he stands the line dances where it is, and at midnight, wherever it is, they say good night and are gone. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first thing one sees
- **GIVEN** one offline player who lands at half past ten at night at a hotel with the conga
- **WHEN** they look about for 25 s
- **THEN** a lantern comes down the paving with an old guard behind it and a conga behind him, all of them to the boats, where they dance for 8 s, and back

#### Scenario: Solo, eight poles
- **GIVEN** one offline player with eight poles in the bag, by the pool as he sets off at ten
- **WHEN** they fall in behind him and walk with the line to the boats
- **THEN** nobody called them, they are by the raft some 8 s later, and they have 4 Ánimo more

#### Scenario: Solo, in front of everybody
- **GIVEN** the same player with the raft still hooked, as the line dances by the boats
- **WHEN** they hold the hook for 6 of the 8 s that he stands there
- **THEN** the raft is free, and nobody called them

#### Scenario: Solo, ahead of it
- **GIVEN** one offline player on the paving halfway down to the boats, 3 tiles in front of him
- **WHEN** he comes on
- **THEN** he calls them, and the conga dances behind him until they are gone

#### Scenario: Solo, eleven strikes elsewhere
- **GIVEN** one offline player who landed at half past ten, with the guard by the boats as it strikes eleven
- **WHEN** he has come back to the corner
- **THEN** he stands there until midnight, and at no second was he in two places

## MODIFIED Requirements

### Requirement: What shows
At the hotel ("The hotel" of `island-generation`) a player SHALL pass for a guest while they wear a wristband between six in the morning and six in the evening and nothing shows. Whoever wears the hotel's cap passes for staff instead, at any hour, while nothing of a cap's shows ("On the staff"). What shows on anybody with no cap on is one of five things, asked in this order, of the player's body as the host has it and never of what a client says:

- **the rush**: they have run for 1 s, and until they have not run for half a second;
- **the crouch**: they have crouched for 1 s, in the open; the crawl of somebody with no energy left is not a crouch;
- **the hand**: the thing in their selected slot is a blade or a spear (a machete, a knife, a broken bottle, a spear); a big thing counts for the load and never for the hand, whichever slot is selected, and a ball is what a ball is on a beach;
- **the load**: something is in both their arms, or their bag holds more things of 2 or more each than fit under a towel, which is one with a towel on and none without; a tied sack or a closed cooler counts for every such thing that is in it, and for one if there is none;
- **the raft**: they are holding at the raft, at the workbench or at a building site, for anything but signing the raft out.

On a guest who has left the pool game halfway ("The pool game") that shows besides, for 20 s and before the five. On whoever wears the cap only the crouch shows, and an errand whose time is up ("Errands"). All of it is data. Nothing else ever shows: not the look, the clothes, the skin or the speech of anybody, not what the bag holds that is light, not blood, not hunger. Whoever is hidden, under water, fallen or held by an animal shows nothing, as nobody sees them, and neither does whoever lies down to rest, whoever is in the pool game or came out of it less than 1 s ago ("The pool game"), or whoever dances in the conga ("The conga"). Swimming never shows. With exactly 1 player, offline, the same.

#### Scenario: Solo, a guest on the paving
- **GIVEN** one offline player with a wristband and a towel on, one plank and 3 rope in the bag, at ten in the morning
- **WHEN** they walk past the guard, 2 tiles from him, with nothing in hand
- **THEN** he greets them and says nothing else

#### Scenario: Solo, one too many
- **GIVEN** the same player with a second plank
- **WHEN** he sees them
- **THEN** what shows is the load, and once they set the planks down (the whole stack, as ever) nothing shows

#### Scenario: Solo, a tired guest
- **GIVEN** one offline player with a wristband whose energy is empty
- **WHEN** they cross the paving before the lobby at a crawl, in the guard's sight
- **THEN** nothing shows and he does not call them

#### Scenario: Solo, a bump on the run button
- **GIVEN** one offline player with a wristband who runs for 0.6 s and then walks
- **WHEN** the lifeguard is looking
- **THEN** nothing shows

#### Scenario: Solo, one pole in the selected slot
- **GIVEN** one offline player with a wristband and a towel on, whose selected slot is the one a pole has just gone into
- **WHEN** they walk across the lifeguard's sight
- **THEN** nothing shows

#### Scenario: Solo, a sack of poles
- **GIVEN** one offline player with a towel on and a tied sack with 4 planks in it
- **WHEN** the lifeguard sees them
- **THEN** what shows is the load

#### Scenario: Six colours of skin, by day
- **GIVEN** six players of one build, each with another look and outfit, with a wristband each
- **WHEN** they do the same things in front of the guard and the lifeguard
- **THEN** the same shows on all six, at the same step

#### Scenario: Solo, a cap over a wristband
- **GIVEN** one offline player with a wristband on, running with two planks at noon
- **WHEN** they put the cap on
- **THEN** nothing shows any more

### Requirement: Called by the guard
The moment the guard sees a player who passes neither for a guest nor for staff ("What shows", "On the staff"), and who is not on the ground the lifeguard minds ("The lifeguard"), he SHALL stop, turn to them and call out, and that player has 6 s (data) to be out of his sight: hidden, under water, or farther than he sees. The call names no reason but the path and the place: nothing about how anybody looks. To a player with a wristband that is good, or with the cap on, he says instead which of the things shows, and the call ends the moment that player passes for a guest or for staff: he wishes them a good rest, or tells a cap to carry on, and goes on. If something else shows meanwhile, or the wristband comes off, is handed over or closes at six, the call goes on with the seconds it has left and is no second call; whoever puts a good wristband on in time is a guest, and whoever puts the cap on is staff. For the rush, the crouch and the hand there are never fewer than 3 s, however often. Whoever takes up one more big thing while they are called for their load has none left. Whoever passes for a guest he greets as he walks, once a day a player, and the first time after he has walked them out he welcomes them as somebody new. At six in the evening he tells whoever is in his sight with a wristband and no cap on that it is done for the day, and from then on they are called as anybody. Everybody on the island reads it, and a mark over the called player shows the seconds running out ("Whom he means" of `ui-shell`). It stops nothing the player is doing, but whoever is lying down to rest is got up. The seconds run on while they are out of his sight, and whoever he sees again before they are up has what is left of them. When the last of the seconds he gave are up and none of those he called is in his sight, he says so and goes on, held up by as long as he stood there. If the same player is called again within 60 s they have 3 s, and a third time within 60 s of the second, none: he walks them out at once. Several players in his sight are called at once, each with their own seconds. Whoever is still in sight when theirs run out is walked out ("Walked to the stop"), with everybody still in sight whose seconds end at that same moment; those who have seconds left are let be. A press on him while he is asking is an answer: the player tells him the truth, he walks that one out at once and lets the others be. Whoever holds his coffee has another press on him, at any time, also while he is asking: they give it to him, and every call of his that is under way is over ("Coffee for the guard"). To anybody else, at any other time, he has no prompt. A player who falls, dies, sails or drops from the game while called is no longer called. After his coffee he calls nobody until the next morning, and he calls nobody who dances with him ("The conga") nor while the magician is asking for somebody ("The magician"). The first time a player is ever called for being there, a notice says what to do; whoever is called for what shows reads the one of "Guest, or what shows" of `ui-shell` instead, never both at once, and with the hotel's cap on neither: the cap brought a notice of its own. With exactly 1 player, offline, the same.

#### Scenario: Solo, behind a bush
- **GIVEN** one offline player at the hedge under the lobby, (31..33,23), whom he has just called by night as he passes
- **WHEN** they crouch in the hedge within 6 s and stay there
- **THEN** he says that it must be the coffee, goes on with his round 6 s late, and nothing happened to them

#### Scenario: Solo, still unhooking
- **GIVEN** one offline player who is 2 s from freeing the raft when he calls
- **WHEN** they go on holding
- **THEN** the raft is free 2 s later, and they have 4 s left to be gone

#### Scenario: Solo, twice
- **GIVEN** one offline player who hid from him and came out in his light 20 s later
- **WHEN** he calls
- **THEN** he says that they know each other by now, and they have 3 s

#### Scenario: Six colours of skin
- **GIVEN** six players of one build who take the same steps past him, each with another look
- **WHEN** he sees them
- **THEN** each is called at the same step, with the same words

#### Scenario: One dances for the other
- **GIVEN** a host by the booth whom he calls, and a client at the raft
- **WHEN** the host steps out of his light, back in, out and in again within the minute
- **THEN** they had 6 s, then 3 s, and the third time he walks them out at once, and the client freed the raft unseen

#### Scenario: Solo, the truth
- **GIVEN** one offline player whom he has just called and who carries nothing of the hotel's
- **WHEN** they press on him
- **THEN** they say over their head that they came by sea, and he walks them to the stop without waiting for the seconds

#### Scenario: Solo, on second thoughts
- **GIVEN** one offline player with a wristband and a machete in hand, whom he has just called at ten in the morning
- **WHEN** they put the machete in the bag within 6 s
- **THEN** he tells them to enjoy their stay and goes on, and they never left his sight

#### Scenario: Solo, six o'clock
- **GIVEN** one offline player with a wristband, 3 tiles from him, as the clock strikes six in the evening
- **WHEN** they stay where they are
- **THEN** he says that the wristband is done for the day, and they have 6 s to be gone

#### Scenario: Solo, one thing for another
- **GIVEN** one offline player with a wristband whom he called for running 2 s ago
- **WHEN** they stop running and crouch, and stay crouched
- **THEN** the same 6 s run out, and he walks them out

#### Scenario: Solo, a third bump
- **GIVEN** one offline player with a wristband whom he has called twice within a minute for running, and who stopped both times
- **WHEN** they run past him a third time and stop within 3 s
- **THEN** he wishes them a good rest and goes on

### Requirement: The guard's round
At the hotel ("The hotel" of `island-generation`) a guard, Evelio, SHALL walk the paved road from his booth to the pedal boats and back, day and night: 83 steps one way at 2.2 tiles a second, 10 s at the booth and 8 s by the boats, one round in 93.5 s (all data). His place is worked out from the island's clock and from one number, the second at which his round last set off from the corner by the pool toward the boats, never from where a player is, so every peer draws the same man on the same cell. The host sets that number as a party lands, at whatever hour, to the second of the landing: he is on their screen 3 s later and lights the raft from the 8th second to the 17th. Whatever holds him up is added to it. Whenever he comes to that corner between nine at night and midnight he SHALL stop there for the show ("The show"); at a hotel with the conga he sets off from it to the boats and back at ten and at eleven, if he stands there at that hour, with the conga behind him ("The conga"); and at midnight he sets off from it toward the boats; if midnight finds him anywhere else he does not jump, and goes on from where he is. He never leaves the paving. He sees whoever is within 5.9 tiles of him from six in the morning to six in the evening (a hair under 6, so that nobody on the west lounge chairs, 6 tiles from the paving, is his), and within 4 from then to six in the morning, when the lantern he carries lights exactly the ground he sees; while he stands at the show the stage is lit and he sees 6. What he can see is a living player on their feet or lying down to rest, visible, on the island, in play. Whoever is hidden (under a roof, crouched in scrub), under water, lying down fallen, held by an animal or aboard a crossing he does not see, and companions and everybody else who stands there are nobody's business. His keys are heard before he is seen. He cannot be hurt, robbed or pushed, and creatures take no notice of him. With exactly 1 player, offline, the same.

#### Scenario: Solo, where the light is
- **GIVEN** one offline player who lands at the hotel at two in the morning
- **WHEN** they watch from the beach for 94 s
- **THEN** his lantern comes down the paving within 3 s, stands by the pedal boats 8 s and goes back the same way, and the raft was within his light for between 8 and 11 s

#### Scenario: Solo, the free hours
- **GIVEN** the same player at the landing, at the tap, at the clothesline, under the ranchón or among the air mattresses
- **WHEN** a whole round goes by, at night or by day
- **THEN** he saw none of those places

#### Scenario: The same man on two machines
- **GIVEN** a host and a client at the hotel, and a guard who was held up twice, 6 s and 3 s
- **WHEN** both draw him at any second of the clock
- **THEN** he is on the same cell on both, 9 s behind the round that nobody held up

#### Scenario: Solo, midnight on the causeway
- **GIVEN** one offline player who was walked out of the front row at a quarter to twelve
- **WHEN** midnight comes
- **THEN** he is on the causeway or at his booth and nowhere else, his round goes on from there, and the stage is empty when he passes it

### Requirement: The lifeguard
From six in the morning to six in the evening a lifeguard, Yordan, SHALL sit on his chair on the beach, at (10,32), and see 8 tiles in the open: the beach umbrellas and all the lounge chairs but the two farthest, (17,27) and (17,36), which are in the guard's half, and neither the landing nor the raft. He looks after the beach and asks nobody for a wristband: he minds only what shows ("What shows": the rush, the crouch, the hand and the load), of whoever he sees, guest or not; on a guest also the pool game left halfway, and on whoever wears the hotel's cap only the crouch and an errand whose time is up. To a cap he says tú (`lines.md`). When something shows he blows his whistle and calls out by what it is, and the player has the same seconds to put it right or be out of his sight as with the guard ("Called by the guard"), with fewer the second and the third time within a minute, as there; the calls of the two count together. Whoever takes up one more big thing while he is calling them for their load has no seconds left. When none of these shows any longer he says so and the call is over. If the seconds run out he calls Evelio, who walks that player out ("Walked to the stop") wherever his round was, and lets whoever he was asking be. While Evelio is already walking somebody out, or has not come back to his booth from it, nobody comes: the lifeguard says so, lets the player be and minds nobody until then. After Evelio's coffee he whistles as ever and nobody comes: when the seconds are up Evelio answers, once a day, that it is getting cold, and the lifeguard lets the player be and does not whistle at them again for 60 s (data) ("Coffee for the guard"). While he is on his chair whoever stands within his 8 tiles is his to mind, wristband or not, and the guard calls nobody there (no cell of the paving lies that near); a call belongs to whoever made it until it is over, so nobody is ever called by both at once. At six in the evening he climbs down, saying that the sea is closed, and walks off along the shore; he is on his chair again at six in the morning, whoever watches. He cannot be hurt, robbed or pushed. With exactly 1 player, offline, the same.

#### Scenario: Solo, no running
- **GIVEN** one offline player with no wristband who runs past the lounge chairs at noon
- **WHEN** they stop running within 6 s of his whistle, and walk on
- **THEN** he tells them to relax, and nothing else happens

#### Scenario: Solo, two umbrellas at a time
- **GIVEN** one offline player with a wristband and a towel on who takes a second pole in front of him
- **WHEN** 6 s go by with both in the bag
- **THEN** he calls Evelio, the picture goes black for 4 s, and they stand at the stop with neither pole and no towel, and with their wristband

#### Scenario: Solo, all of them in one walk
- **GIVEN** one offline player with a towel on, whom he has called for a second pole
- **WHEN** they take a third 2 s later
- **THEN** he calls Evelio at once, and the three poles are back on their cells

#### Scenario: Nobody comes
- **GIVEN** a host whom Evelio is walking to the stop, and a client whose seconds with the lifeguard run out
- **WHEN** the lifeguard calls him
- **THEN** he says that there is another one waiting, the client stays where they are, and he whistles at nobody until Evelio is back at his booth

#### Scenario: Solo, from the landing
- **GIVEN** one offline player at the landing by day, crouched, with a machete in hand
- **WHEN** they look about for 20 s
- **THEN** nobody called them

#### Scenario: Solo, one behind the other
- **GIVEN** one offline player who runs about the lounge chair at (17,30), 3 s into the lifeguard's call, as the guard comes down the paving
- **WHEN** the lifeguard's seconds are up
- **THEN** they were called once and walked out once

#### Scenario: Solo, they are calling you
- **GIVEN** one offline player with the cap on and a guest's errand whose time is up, who walks past his chair at noon with four poles
- **WHEN** he sees them
- **THEN** he whistles and tells them that they are being called, as one tells a colleague, and says nothing of the poles

### Requirement: Walked to the stop
A player who is walked out, by the guard's own call or because the lifeguard called him, SHALL lose the picture for 4 s (data) while a line says how the walk went, one by how many times it has happened to them in the run, but for the first walk with the hotel's cap on, which has its own ("On the staff"), and then stand on the paving of the stop at the causeway's end, beside the guard, who says goodbye. The clock runs on, and they are on the island all the while for every rule that asks: nobody travels because of it, and the night is not hurried for the friends who sleep. Nobody is arrested, nothing is hit, no Ánimo is lost, and it is no capture: no flag of a capture is set, and with exactly 1 player the run goes on. Whatever they had in both arms is left where they stood; what belongs to the hotel goes back ("What goes back to the hotel"). Their companions come after them as always. For 20 s (data) after the goodbye he does not see that player, whose wristband is still theirs. He then walks back the way he came: up the causeway to his booth, and from there his round goes on toward the pool, seeing and calling on the way as on any stretch of it, so for some 46 s nobody guards the boats. Players whose seconds ended together are walked out together, each with their own line. Every peer shows him gone from his round, then at the stop, then on his way back.

#### Scenario: Solo, thrown out with courtesy
- **GIVEN** one offline player with 2 inner tubes of the hotel's and a knife, in his light when their 6 s run out
- **WHEN** the picture comes back
- **THEN** they stand at the stop with the knife and without the tubes, their health and Ánimo as they were, no capture was marked, and the tubes lie by the pool

#### Scenario: Solo, faster than he is
- **GIVEN** the same player, set down at the stop at night
- **WHEN** they run back along the paving to the raft
- **THEN** they pass him, he says nothing, and they have at least 15 s at the raft before he comes

#### Scenario: Solo, he has told you that one
- **GIVEN** one offline player walked out for the third time in a run
- **WHEN** the screen is black
- **THEN** it tells of the right knee

#### Scenario: One is walked, three are not
- **GIVEN** four players, of whom he walks one out
- **WHEN** the picture goes black for that one
- **THEN** the other three see the island as before, with no guard on the paving for some 15 s and nobody by the pedal boats for some 50 s

#### Scenario: A friend dies meanwhile
- **GIVEN** a host and a client, the client 2 s into the black screen
- **WHEN** the host dies of thirst
- **THEN** nobody travels: the picture comes back at the stop and the client goes on

#### Scenario: Solo, welcome
- **GIVEN** one offline player with a wristband whom he walked out at noon
- **WHEN** they walk back up the causeway half a minute later and along the paving until he sees them, with nothing that shows
- **THEN** he welcomes them to the hotel and asks whether it is their first time

### Requirement: The day passes
Zenaida SHALL have one wristband less than there are players who land, and at least one. She puts one on the wrist of each player who talks to her (in the bag, if one is on it already), one a player, until they are gone, at any hour, as the first thing she does after her first words, and says that a guest walks; whoever finds none left is told that it can be borrowed. Right after either she tells each player, once a run, where the caps hang ("On the staff"); and from six in the evening to six in the morning the next talk opens with when the buffet does and where to sleep until then. A wristband is worn on the wrist, a place of its own on the body that takes nothing else off; it weighs nothing, is worth nothing to a trader, is handed over as anything else, is never taken back by the hotel, and is good every day from six to six for whoever wears it. Off this island it is a paper wristband. They are counted as the party lands, and a run taken up again at the hotel begins the island anew: they are all with her again. With exactly 1 player, offline, there is one.

#### Scenario: Solo, at four in the morning
- **GIVEN** one offline player who talks to Zenaida for the first time at four in the morning
- **WHEN** they have read her first words
- **THEN** they have a wristband on, she has said from when to when it is good and that a guest walks, and then where the caps hang; and the next time they talk to her, where to sleep until the buffet opens

#### Scenario: Four of them
- **GIVEN** a host and three clients who all talk to her
- **WHEN** the fourth does
- **THEN** three have a wristband, the fourth is told to borrow one, and when a friend hands theirs over and it is put on, the fourth passes for a guest and the friend does not

### Requirement: The chambermaid
Zenaida SHALL stand by the clothesline of the hotel, day and night, 8 s from the landing and out of the guard's way, in every hotel. She is on the player's side and says tú: she tells a player who talks to her where the raft is while it is hooked, unless they have already been within 3 tiles of it, gives a wristband while she has one and tells where the caps hang ("The day passes"), and gives one towel swan a run to whoever talks first (1 cloth). To a player whose raft is under 50, or who has none, while nobody in the party carries rope, she says where the curtains hang. After that she says what is of use at that hour: where the guard walks and how to hide from him, when the man of the boats comes and when he has lunch, or, from nine to midnight, what that night's show leaves unguarded ("The show"). To whoever wears a wristband that is good she says none of these: she says how a guest walks, what a towel is for, with none on, and, while the raft is hooked, that it can be signed for. To whoever wears the hotel's cap she says none of these either, but that it suits them and, by day, while the cup is still at the counter, that the cook has coffee put away. She has a word about the cord while the player carries one, and about her cousin once the raft is free. The moment the raft is freed, or as soon after it as the guard is asking nobody, she calls down to the beach, once a run and only if nobody has talked to her yet; the call says who speaks and points to her. She never tells the guard anything, trades nothing and joins nobody. Her first words of all are said once a profile; later runs open with another. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first talk
- **GIVEN** one offline player who never met her, at four in the morning, with the raft hooked at 70, who has not been near it
- **WHEN** they talk to her
- **THEN** she says that they are no guest, that she has a cousin just like them, where the raft is, and gives them a towel swan, and the talk's later presses tell of the guard's path and of hiding from him

#### Scenario: Solo, at the show
- **GIVEN** the same player at half past nine at night, at a hotel with the trio
- **WHEN** they talk to her again
- **THEN** she says that they are all at the show and that the beach is theirs until twelve, and there is no second swan

#### Scenario: Solo, off without a word
- **GIVEN** one offline player who went straight from the landing to the raft
- **WHEN** they free it with nobody asking them anything
- **THEN** she calls down that they are leaving without having seen the pool, once, and they can launch at that same moment

#### Scenario: Solo, nothing to tie with
- **GIVEN** one offline player who landed with a raft at 30 and no rope
- **WHEN** they have the swan and talk on
- **THEN** she speaks of the curtains in the bungalows

#### Scenario: Two of them
- **GIVEN** a host and a client who both talk to her
- **WHEN** the host was first
- **THEN** only the host has a swan, and each heard their own first words

#### Scenario: Solo, called back up
- **GIVEN** one offline player who freed the raft at four in the morning and was called up for the swan
- **WHEN** they have their first talk with her
- **THEN** she has told them of the wristband and of the caps, though the raft is free

#### Scenario: Solo, a night of conga
- **GIVEN** one offline player at a hotel with the conga at half past nine at night
- **WHEN** they talk to her a second time
- **THEN** she says at what hours it goes down to the boats and that nobody looks in there, and not that the beach is theirs

### Requirement: Doreen
A Canadian guest, Doreen, SHALL lie on the lounge chair at (13,30), on it and not beside it, day and night, in every hotel. She talks as Gary does, sees nothing but a cap, sells nothing and tells nobody. Whoever wears the hotel's cap she asks once a stay for a picture ("Errands"). Whoever else talks to her, and a cap she has nothing to ask of just then, she takes for another guest: the first talk is about the wristband they wear, or about the excursion they come back from; she gives Gary's towel, once a run, to whoever talks first; and after that she says one of her lines, the night's own by night. Her first words are said once a profile, and later runs open with another. With exactly 1 player, offline, the same.

#### Scenario: Solo, first beach
- **GIVEN** one offline player who never met her and lands at the hotel at four in the morning
- **WHEN** they talk to her twice
- **THEN** she asks whether they saw Gary and gives them his towel, and then says that at night nobody takes your chair

### Requirement: The man of the pedal boats
From nine in the morning to nine at night, but for his lunch from twelve to two, Cuco SHALL sit by the pedal boats, at (16,43), beside the thatched umbrella. He sees nothing but the hook: while he is there and not saying his line to somebody, no player he can see within 4 tiles of him can unhook the raft, but one who wears a wristband that is good can sign it out in front of him, and one with the hotel's cap on can count the boats for him, whatever shows: he looks at boats and at his list ("Number seven" of `escape-routes`); a hold under way ends when he comes back, and he says that he looks after boats and not people; until six in the evening, the first time a player with neither a wristband nor the cap on puts a hand on the hook in his sight, he asks instead whether they lost it, and says who has more. He calls nobody and remembers nothing. A press on him gets one of his three lines, one of which is the hour of his lunch, and for 10 s (data) from then on he looks at whoever pressed and at nothing else. He walks off along the shore at noon, saying so, and at nine at night, and is there again at two and at nine in the morning, whoever watches. Once number seven is off its hook, or if none ever hung there, he speaks of his list. He cannot be hurt, robbed or pushed. With exactly 1 player, offline, his lunch, the night and the show are that player's way.

#### Scenario: Solo, by day
- **GIVEN** one offline player with neither a wristband nor a cap at ten in the morning, 1 tile from the hooked raft, whom he has already asked whether they lost their wristband
- **WHEN** they hold to unhook it
- **THEN** nothing is unhooked, he says that number seven is on his list, and no guard is called

#### Scenario: Solo, lunch
- **GIVEN** the same player at a quarter past one, 2 s after the guard has turned back from the boats
- **WHEN** they hold for 6 s
- **THEN** the raft is free and nobody called them

#### Scenario: Solo, before he opens
- **GIVEN** one offline player who slept under the ranchón and is up at seven in the morning
- **WHEN** they hold for 6 s with the guard out of sight
- **THEN** the raft is free

#### Scenario: One talks, one unhooks
- **GIVEN** a host and a client by day, the client at the raft
- **WHEN** the host presses on him and 2 s later the client begins to hold
- **THEN** the raft is free

#### Scenario: Solo, on the list
- **GIVEN** one offline player with a wristband at ten in the morning, 1 tile from the hooked raft, with three planks of their own in the bag
- **WHEN** they hold for 3 s
- **THEN** he has them sign, the raft is free, and there is a life vest in their bag

#### Scenario: Solo, six
- **GIVEN** one offline player with the cap on at ten in the morning, beside the hooked raft
- **WHEN** they hold for 3 s to count the boats
- **THEN** they say that there are six, he writes six down, and the raft is free

### Requirement: The buffet
At the ranchón, from six to six, Migdalia SHALL serve whoever wears a wristband: a plate is a hold of 3 s at the counter and is eaten there (20 hunger), and leaves an empty plate on the table beside it. Without a wristband that is good she serves advice; whoever has one she serves whatever shows. What gives a guest away here is not the guard's business but hers, and she is on the player's side: when somebody asks for a third plate the same day, or clears their own plate from the table (a hold of 1 s), she knows that they are no guest, says so, and from then on says tú to them. She gives a bag for the road (`pan_con_algo`, 1; for whoever cleared their plate a water pouch with it, `bolsa_de_agua`, 1), and one bread more for each player with no wristband on within the reach of a talk, once a day each, and serves that player nothing more that day. A cap gets no plate from her: the glass of ice of an errand ("Errands"), the guard's coffee once a stay ("Coffee for the guard"), and otherwise the news that staff eats in the staff cafeteria. Each player has their own count and their own secret with her; a new day starts the count again and not the secret: whoever she knows she serves with other words, and at the third plate or a cleared one she gives the bag with its line alone. The table holds one empty plate a player, which only that player is asked to clear, and the next takes the place of the last. Nobody but the players ever clears a table; an uncleared plate is gone after 60 s. At six she closes, saying so. All numbers are data. With exactly 1 player, offline, the same.

#### Scenario: Solo, the third plate
- **GIVEN** one offline player with a wristband at hunger 30 at noon, with hunger drain stopped
- **WHEN** they ask for three plates, one after another
- **THEN** their hunger is 70, they have been found out, they have one bread with something, and a fourth press gets no plate

#### Scenario: Solo, somebody raised them well
- **GIVEN** one offline player with a wristband who has had one plate
- **WHEN** they clear it from the table
- **THEN** she asks who raised them so well, gives them bread and a water pouch and serves them nothing more that day, and no guard was called

#### Scenario: Two at one counter
- **GIVEN** a host who was found out and a client who has had one plate
- **WHEN** the client asks for another
- **THEN** she serves it and still takes the client for a guest, and the host's press still gets nothing

#### Scenario: Solo, the next day
- **GIVEN** one offline player she found out yesterday, with a wristband on
- **WHEN** they ask for a plate
- **THEN** she serves it saying that she knows what neighborhood they are from, and finds nobody out a second time

#### Scenario: Family
- **GIVEN** a host with a wristband who has had one plate, and a client without one beside them
- **WHEN** the host clears the plate
- **THEN** the host has two breads and a water pouch, and she says that family doesn't count

### Requirement: The other guests
By day the hotel SHALL have a few guests at the pool: two who float and two on its rim, with one line every 40 s, in turn (`lines.md`). Every peer draws them from the clock alone, as it does the show's ("The show"), and only whoever is within 10 tiles of the pool reads what they say. The two on the rim sit at (13,18) and (18,23). They see nobody but a cap, whom these two ask for things ("Errands"); a press on them hands those over and does nothing else; they cannot be touched or pushed, and are in nobody's way. They are there from eight in the morning to six in the evening. One of them is a Cuban whose cousin pays. With exactly 1 player, offline, the same.

#### Scenario: Solo, by the pool
- **GIVEN** one offline player who stands by the pool for 90 s at eleven in the morning
- **WHEN** they listen
- **THEN** they have read two different lines, and nobody has answered them

### Requirement: What goes back to the hotel
What the hotel is short of is, thing by thing, what it laid in its own rows (group `hotel`) less what still lies on their cells. When a player is walked out, the host SHALL take from their bag, what they wear and a tied sack included, and from what lies loose within 3 tiles of where they stood and is not on one of those rows' own cells, of each such thing the smaller of what is there and what the hotel is short of, and lay it back on those rows' cells, the empty ones first, with its hotel look. It asks nobody whose each thing was: whoever brought a rope of their own and has one of the hotel's gives back one. What has been put into a raft, its box or its stove, a building site or a teammate's bag stays there. The ones it does not count are what the beach has anyway (aloe, lighter, leaves, fruit, coconuts) and the chambermaid's swan. A cap of the hotel's, worn or in the bag, goes back on its rack besides. The black screen says that something went back. A run put down and taken up again finds everything laid as at the landing, and none of it in the bags. With exactly 1 player, offline, the same.

#### Scenario: Solo, one of theirs, one of yours
- **GIVEN** one offline player who landed with 2 rope, took one curtain cord, and is walked out with 3
- **WHEN** they look in their bag at the stop
- **THEN** they have 2 rope, and a cord hangs on that bungalow again

#### Scenario: Solo, once it is a raft
- **GIVEN** one offline player who put 4 poles into a raft and carries 2 more
- **WHEN** they are walked out
- **THEN** 2 poles are back, and the 4 are in the raft

#### Scenario: Solo, one that never left its place
- **GIVEN** one offline player who put 4 poles into a raft, carries nothing, and is walked out beside an umbrella that still stands
- **WHEN** the picture comes back
- **THEN** that umbrella stands where it stood, and the black screen said nothing of the hotel's things

#### Scenario: Handed over in time
- **GIVEN** a client with an air mattress who is called, and a host beside them, hidden
- **WHEN** the client hands it over and is walked out
- **THEN** nothing goes back

### Requirement: The show
From nine at night to midnight the hotel SHALL have its show, on the stage by the pool: one of three, dealt by the run's number with dice of its own (number 0 is the trio), each as likely and the same for everybody in the run. **The trio**: a trio and a singer who play the game's own son over and over. **The magician** ("The magician"), with the trio under him, who speaks in the singer's place. **The conga** ("The conga"), the trio and the singer on their feet. In all three there are a few guests dancing, lights, and the guard with his face to the stage from the moment he gets there, which he says once a night. But for the conga's trips the beach, the bungalows and the boats are nobody's, and the chambermaid says by night which show it is and what it leaves unguarded. The singer calls out as the show starts, every 25 s and at the end, and the magician at the hours of `lines.md`. At a hotel with the trio whoever plays something (data: the maracas, the conch horn `conch_horn`) within 6 tiles of the stage plays with them: the singer says so, nobody calls that player for 10 s (data) from then on, and once a night every living player within 10 tiles gains 6 Ánimo; to the Músico with his maracas she says that she knows them. Everybody on the stage and round it is drawn by each peer from the clock alone: they see nobody, cannot be talked to or touched, and take up no cell anybody needs to walk through the paved rim. The rest of the day the stage is empty, but for the game at eleven and at four ("The pool game"). With exactly 1 player, offline, the same.

#### Scenario: Solo, the hour to carry
- **GIVEN** one offline player who landed at half past ten at night at a hotel with the trio and waited under the thatched umbrella until the guard went back to the pool
- **WHEN** they unhook the raft, mend it and launch it
- **THEN** nobody has called them, and the son was heard from the beach

#### Scenario: Solo, in the front row
- **GIVEN** one offline player who walks up to the stage at ten at night, at a hotel with the trio
- **WHEN** they are within 6 tiles of the guard
- **THEN** he calls them, show or no show

#### Scenario: Solo, a late start
- **GIVEN** a guard who is at his booth as the clock strikes nine
- **WHEN** the show starts
- **THEN** the trio plays without him, and he walks the paving to the pool and stops there about 30 s later

#### Scenario: Solo, a trio of four
- **GIVEN** one offline player with the maracas at a hotel with the trio, 5 tiles from the stage and 7 from the guard, at ten at night
- **WHEN** they play them and walk up to the stage
- **THEN** the singer welcomes them, they have 6 Ánimo more besides what the maracas give anyone, and nobody calls them for 10 s

#### Scenario: Three hotels
- **GIVEN** run numbers 1 to 3,000 with the hotel pinned
- **WHEN** their show is dealt
- **THEN** each of the three comes on 30% to 37% of them, and nothing else of any run is another
