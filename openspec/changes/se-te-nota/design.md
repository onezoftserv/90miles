## Context

What the code and the first change give (project files, `v2-specs/facts/n1`, `n2`, `n4`, `n5`; `v2-specs/wip/hotel/`):

- The host knows how every body moves (WALK 4 tiles/s, RUN 6, CROUCH 2, and CRAWL 1 for whoever has no energy left), what is in the selected slot, what is worn and what is in the bag, for four players, every tick. Nobody in the game judges any of it but an inspector who looks for lobster.
- Under a roof or in a thatched umbrella's shade a player is hidden, in any posture. So no rule about guests applies there, and the lobby and the ranchón are places of rest.
- In `veintiseis-palmas` the guard calls whoever he sees, by day from 6 tiles. He sees the east half of the beach (four umbrellas and four lounge chairs) for some 10 s a round, and never its west half, the landing, the tap or the ranchón. So by day the beach is as good as empty and free, which is right at four in the morning and wrong at noon.
- One hour is 30 s. The wristband's day, six to six, is six minutes. A careful player alone lands, in the middle case, 72 s before six in the morning, and leaves island 2 after some two and a half minutes when no patrol holds them back. So the day of the hotel is met by whoever waits a minute, and by whoever is still there.
- One big thing is a stack: planks lie ten to a slot, are set down all together, and the slot a thing has just gone into stays selected. A tied sack holds four whole stacks. The careful player lands on island 2 with two or more pieces of their own wood in 38 landings of 41.
- One button uses a thing, and sends the first of its uses whose conditions hold (`UsePlan.first_open_use`).
- A worn thing takes off whatever is worn in the same place. The wrist is no place today.
- Food and water hardly move a prepared run (28 landings of 40 against 27 with every meter full).

Measured on the map, walking (4 tiles a second), the lifeguard's chair at (10,32):

| | From the landing | From the chair | To the raft |
| --- | --- | --- | --- |
| The eight beach umbrellas | | 2.2 to 7.8 tiles, all in his sight | 2.6 to 5.2 s |
| The lounge chairs with their towels | | 3.2 to 8.6 tiles | |
| The landing, the raft, the workbench, the air mattresses | 0 to 5.8 s | 9.2 to 15.8 tiles, none in his sight | |
| Doreen | 3.3 s | 3.6 tiles | |
| The buffet | 8.0 s | 22.7 tiles | |

Eight umbrella poles carried to the raft one at a time, under a towel: 62 s. Two at a time, with a whistle each: about 35. All at once at night: under 15. A walk over all eight and out of his sight is 22 tiles, 5.5 s: less than his 6 s, which is why whoever takes up a third one while he calls has no seconds left.

## Goals / Non-Goals

**Goals:** the same beach asks for the opposite by day; what gives you away can be read before anybody says it, and is always something you do; a buffet where good manners are the tell; the oldest joke of the mangrove paid off.

**Non-Goals:** staff, caps, errands and shows (`doblando-turno`); the pool bar, which the plan had; a meter of suspicion; a room number to know by heart; buying a day pass; any judgment of looks, skin, clothes or speech; more than one guest to talk to.

## Decisions

- **D1. Five things, one reader.** What a guest does not do is worked out by one pure function from the body the host has, in a fixed order, and everybody who looks asks it: the guard, the lifeguard, the row in the meters' window. No meter fills. Either it shows or it does not, and putting it right is immediate, because it is a comedy of manners and not of patience. For that same reason running, crouching and the thing in hand always leave 3 s, however often: having no seconds at all was made for whoever dances at the edge of the lantern.
- **D2. A second of grace.** On a phone and with toggled keys one bumps into running and crouching. One second of either is nobody's business, and the crawl of somebody with no strength left never is: a tired guest is the most believable of all.
- **D3. Big things by their weight.** What shows in a bag is whatever weighs 2 or more: planks, tubes, tires, canvas, a cooler, and any that somebody adds later. No list to keep, and no question about whose they are, which the game cannot answer: a guest does not walk about with planks, wherever they come from. Cord, nails and jugs are nobody's concern.
- **D4. One thing under the towel.** This is the day's price: 62 s for the eight poles instead of one trip. Whoever does not want to pay it takes two and a whistle, waits for six o'clock, or brings friends with towels. A sack counts for what is in it: tied with the chambermaid's swan and a curtain cord it would carry the whole hotel past everybody as one thing. And what is big is never judged as being in the hand, because the slot a pole goes into is the selected one: it would show every time, on whoever does just what the chambermaid says.
- **D5. The lifeguard minds manners and not papers.** If he asked for wristbands, whoever has none would be shut in at the landing all day, and a party of four always has one like that. So he minds his 8 tiles alone, the guard calls nobody there, and by day the beach belongs to whoever behaves, the paving to whoever wears a wristband, and the sand behind the main building to everybody. He is there from six to six, as the wristband and the buffet are, so one sentence of the chambermaid's covers the whole day. The sign has said it since the first change: at six the sea closes.
- **D6. He calls Evelio.** A second person who walks people out would be a second everything. Evelio comes from wherever he was, off the screen, as he goes off it. What the others see is a guard who is not on his round. And while he is walking somebody out nobody comes, and the lifeguard knows it: one friend on the way to the bus stop is a free beach for the rest.
- **D7. The good manners are the cook's.** The best idea of the plan is that what gives you away is what your mother taught you. If the guard punished it, it would be a trap; so it is the cook who sees it, who says tú from then on, and who gives you bread. The button is there, it says "Clear your plate", and it is the right thing to do: so it pays better than asking for a third, with water for the road besides. The third plate leads to the bread alone, for the hungry. A friend with no wristband gets bread too, because the only place by day where a party stands together should not be where one of them is left out.
- **D8. Two doors for number seven.** With a wristband the raft is signed for, by day, in front of its keeper, in 3 s, and a life vest comes with it. So waiting for the day is worth something, and the hook at night is still quicker. Whoever has the wristband signs, whatever they carry: nearly everybody lands with planks of their own, and he looks at boats, not at people. To whoever has none he says that there is such a thing, once, because at ten in the morning the way out is 8 s away and nothing else on the screen tells it. The vest is worth 3 to a trader (Tito asks 6 for one) and saves a swimmer with no strength left: its worth goes to the Duet chat.
- **D9. Not over the head.** The row in the meters' window tells the player what shows before anybody has seen it, and is private. A mark over everybody's head at noon would be one more thing in the air, on a screen where the mark means that somebody has called you.
- **D10. The wristband at any hour.** The chambermaid gives it in her first talk, day or night. At four in the morning it is a promise: in a minute it is six, the buffet opens 2 tiles from her, and whoever lies down under its roof wakes up in line; so she says that too. She puts it on the wrist herself, because a thing that has to be found in the bag and worn is a thing that is worn too late, and the row in the meters' window says when it opens. It is judged by the clock at the moment of looking, so no item has to change or end.
- **D11. One less than there are of you.** As the plan has it. It is counted at the landing and not again. It can be lent, and it has no photo. `doblando-turno` gives a cap to whoever has none.
- **D12. Gary.** The texts that wait for that towel are his own, Yamilé's and the libreta's, and with the towel given none of them is drawn in that run. He pays with his sunglasses, because now he has the towel over his face, and the crab asks about his. He is met in about a third of the runs; for the others the towel dries.
- **D13. A hotel in another country.** One of the places where a run may land is a hotel's pool with a man who asks for a room number. Whoever still has the paper wristband shows it. It will be seen by few, and told by all of them.
- **D14. A Cuban by the pool.** One of the four lines is of somebody whose cousin pays. So nobody can take the player's trouble for a law: what is missing is a room (`docs/LORE.md`, 9).
- **D15. Two pull requests.** First what shows and everybody who looks at it, with number seven; then the buffet, the guests, Gary and the last pages. The hotel is whole after each.
- **D16. The run bot.** By day it walks in the lifeguard's sight, takes no pole there while it has one, and leaves its machete in the bag. It puts on a wristband if it has one, which it does not, because it talks to nobody: `--pulsera` gives it one, for the numbers.
- **D17. A lounge chair is for lying on.** It is the first thing anybody with a wristband will try, and it is the day's answer to the bush: whoever lies there with four planks shows nothing. It gives what waiting gives anywhere, it lets the afternoon go by, and it asks for a chair whose towel somebody has already taken.
- **D18. Numbers for the Duet chat** (the merge does not wait): the lifeguard's 8 tiles; 3 s at the least; 1 s and half a second; the weight of 2; one thing under a towel; 20 hunger a plate, two plates, 15 for the bread, 35 thirst for the water pouch; the vest; Gary's 6 Ánimo.

## References

- **Brogue CE** (`Time.c`: `currentStealthRange`; `Monsters.c` and `IO.c`: `rogue.justRested` and `rogue.justSearched`, what the player did in the last turn): how far one is noticed is worked out each turn from what one just did, and is shown as a number. Borrowed: the judge reads deeds of the last moment and the screen says it beforehand. Rejected: a range that grows and shrinks; here the sight is fixed and the deed decides.
- **Shattered Pixel Dungeon** (`Mimic.java`: a chest that behaves as a chest until it is touched; `NPC.java`: people nobody can fight; `Shopkeeper.java`: `processHarm`, one warning and then the consequence): something passes for something else by keeping still. Borrowed: the warning before the consequence. Rejected: that the disguise ends for good at the first mistake.
- **DCSS** (`mon-behv.cc` and the neutral monsters of `good_neutral`; the Temple and shops, where nobody attacks): a place where the rules of the dungeon stop. Borrowed: that such a place has its own manners. Rejected: that one deed turns everybody hostile at once.
- **Don't Starve Together** (wiki: [Bunnyman](https://dontstarve.wiki.gg/wiki/Bunnyman), [Clever Disguise](https://dontstarve.wiki.gg/wiki/Clever_Disguise), [Beefalo Hat](https://dontstarve.wiki.gg/wiki/Beefalo_Hat)): creatures that turn on whoever carries meat, unless it is wrapped; a hat that makes them take the wearer for one of theirs, and stops the moment it comes off. Borrowed: what is in the bag gives you away and a wrapping hides it; a worn thing changes how one is taken, for as long as it is worn. Rejected: a disguise that costs sanity and wears out.

## Risks / Trade-offs

- **A beach where one may not run.** On purpose, in one place of 8 tiles, for twelve hours of the game's day, with a second of grace and six more after a whistle. If it bores, the number to move is his sight.
- **A fifth of a screen to explain.** Five reasons are many. The row names the one that holds, the notice comes once and in place of the one about hiding, the chambermaid says "walk" as she puts the wristband on, and by day her hints say it again: slowly, with a towel, and that number seven can be signed for.
- **The buffet.** Food as a joke in a game where the meter is called hunger. The laugh is at the rice, at the sign and at one's own good manners, and the cook gives more than she is asked for.
- **A wristband lent back and forth** can make two guests out of one, in turns. Let it.
