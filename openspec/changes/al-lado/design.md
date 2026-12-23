# Design: al-lado

*Al lado*: beside you.

## Decisions (each with its reason)

- **D1 Read, not sent.** Every peer already holds each player's meters, bag, rest, movement and signal, for the drawing reads them. Every sound here is read off that. No RPC, no synced property, no signal was added.
- **D2 A friend's blow is not your own blow.** `hurt_hit` means "look at your bar", and it shakes the gamepad in your hands. Heard for a friend it would send you to the wrong bar. So `mate_hurt` is a sound of its own, from their side, with no shake, on the instrument of `mate_down`: the two are one story. What counts as a blow is what the bars count (`HurtCues`: 3 points past what goes on slowly, and 25 for a big one).
- **D3 At once.** A swing's own blow waits for the picture of the stroke (a-su-tiempo). Here there is no stroke of the listener's to wait for: the numbers float over the friend the moment they are read, and the sound comes with them.
- **D4 One sound for one moment.** A fall is `mate_down` alone. A blow that takes the listener too within 0.15 s is the listener's own. Food that also hurts is the meal. Water that gets somebody up is `back_up`. Whoever a blow wakes makes no rustle.
- **D5 The bars keep what is theirs.** The HUD shows one body: one's own, or the watched friend's for a dead player. It tells that body's blows and meals already, so nothing here is played for it.
- **D6 A meal is known by what went.** The host tells nobody what a friend used, and does not need to: a friend who is better at once (the same jump that moves the drawn hands to the mouth) beside a bag that has just lost a can of food has eaten it. The thing's own use picks the sound, from the table one's own hands use. The bag is added up by item, so changing pockets is no meal. The friend's own bag is asked first, and then the bags within reach, for whoever feeds a friend spends their own. The two bags may come over the network one after the other, so they are matched within 0.3 s. The listener who does the feeding has heard their own hands already.
- **D7 What leaves no trace stays silent.** A meal at the raft's stove takes nothing from a bag, so a friend's is not heard. A sip at the shore is a hold and was heard already.
- **D8 A fish is a fish.** The flight to the hands (`TakeFly.fished`) is also what a cup dipped in the sea does. Only somebody whose last hold was a fishing one, done 1.5 s ago at most, has caught something. One's own catch is told by the bag, as before.
- **D9 Getting up is one rustle.** No yawn and no pats, because `lie_down` and `back_up` have those. Not from the dominoes, where nobody lay down, and not for whoever is down, taken or gone. The whole camp gets up at dawn in one instant, and the sound's own gap (0.3 s) makes that one rustle under the rooster.
- **D10 The body is only cloth and sand.** `heavy_drag` has metal knocking inside, which is right for an engine and wrong for a friend. Every 18 px, which is about half a second at a drag's pace, and the first pull as it starts. As loud for whoever pulls as for whoever is pulled. Over water they float and on a deck there is no sand, so neither is heard. A captive is led by the same handle and walks, so not them.
- **D11 One signal, one episode.** Silent and then given up is one loss. A kept place taken again is one return, though the friend comes back with a new peer id. Whoever is taken out of the run while away makes no second sound, because nobody came back. The sounds follow the state and not the notice, which shows the host's line again every second.
- **D12 A radio, and not the lobby's stool.** `seat_out` is somebody who leaves the table. A lost signal is nobody's choice. The note that is swallowed is the note that comes back first, so the second sound answers the first.
- **D13 The dead are light.** A breath and a flute, the family of their warning, 5 dB under it. No minor chord, no wail, nothing to laugh at either. They are captioned ("Un soplo", "Un toquecito"), because a small mark is easy to miss. The nudge is heard where the thing came to rest, which is where the mark is drawn.
- **D14 The tug answers the press.** The prompt names no target while something holds the player, so the press alone is read, before the target is asked for. The sound's gap is 0.2 s: faster mashing is a rhythm and not a rattle, and the pulses of the two easier ways to break free (one every 0.27 s) are all heard.

## Left out

- **A friend's tug at a grip.** A guest's presses reach the host only, and no other guest can know of them. Sending them would be a new message for a small sound. The creature's own grip (`squeeze`) is heard by everybody near, as before.
- **A net that holds a player.** Only a creature grips a player in the code (`set_gripped`, in `HiddenAmbush`). Whatever grips one later through the same flag is heard with no more work.
- **The eater's own munch.** It already falls on the last bite drawn, and it is three bites long. One for each bite drawn would triple it.

## Reference games

- **Brogue CE** (`Combat.c` `attack()` with `messageColorFromVictim()` in `IO.c`: a blow on an ally is told in the same bad colour as a blow on you; a fight that is heard and not seen is one line a turn, `heardCombatThisTurn`): borrowed, a friend's blow is bad news and is told at once, and one line is enough for a moment. Rejected: the same signal for both, since here it would point at the wrong bar.
- **Shattered Pixel Dungeon** (`Char.attack()`: the hit is heard when the attacker or the one attacked is in the hero's view, whoever they are, at a slightly different pitch each time, 0.87 to 1.15; `Hero.damage()`: only the hero's own serious damage adds a health warning): borrowed, a blow on others is heard, and the alarm is kept for one's own body. (`DriedRose`: its ghost has one sound, `GHOST`, for all it says and also when the player sends it somewhere): borrowed, a friendly ghost has a sound and it is no threat. Rejected: one for everything, since a point and a nudge ask for different looks.
- **Dungeon Crawl Stone Soup** (`mon-act.cc` `_monster_eat_item()`: a jelly that eats off the floor is heard slurping by a player in earshot, "distant" when it is not in view, and once a meal however many things it eats): borrowed, somebody else's meal is heard from where they are, once. (`traps.cc` `player::struggle_against_net()`: each try gets an answer, and which one tells how much the net gave): borrowed, each pull is answered. Rejected: telling the progress by ear, for a press here is a tenth of a second and not a turn.
- **Don't Starve Together** (wiki "Ghost Characters", `docs/REFERENCE_DST.md` "Ghost form and haunting"): the dead keep acting in the world of the living, for good and for ill. Borrowed: what they do can be noticed. Rejected: that it wears the living down. Ours only help.

## Solo

One offline player hears two of these: getting up, and their own pull at a grip. There is no friend to be hit, fed, dragged or lost, no line to lose and no dead to point, and none of that is heard.

## Risks

- **Four friends in a fight.** Blows on friends are the softest of a fight's sounds that still matter, never two within 0.15 s, and never over one's own.
- **A meal taken for another.** Somebody who gets better by a sip at the shore in the same third of a second in which a friend within reach uses up food without getting visibly better would be heard eating it. It needs both at once, and costs one wrong soft munch.
