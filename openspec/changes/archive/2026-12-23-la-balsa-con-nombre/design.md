# Design: a raft with a name

## Context

`Puntos` sells five boosts for 15 points in all and banks at most 12. A run pays 1 to 6 points, so the shop is empty between runs 3 and 5 and the points mean nothing after it. The numbers of the boosts are the owner's (difficulty), so more boosts, dearer ones or a bigger bank are not this change's to make. What is left is a thing that is wanted for itself.

## Reference games

- **Don't Starve Together**, wiki page "Beefalo Bell": a player who bonds with a beefalo names it, in their own words or with a "Random" button that offers a listed one; with nothing typed it is "[player]'s Beefalo". *Borrowed:* the thing that carries you has a name, there is a list to take one from, and everybody in the world reads it. *Rejected:* typing one. A typed name would have to be kept clean on other people's screens and in the invitation, and the list is where the jokes are.
- **DST**, wiki page "Belongings": looks for items, structures and followers, got by playing, that change nothing but the picture, and put on and off freely. *Borrowed:* bought once and kept, one on at a time, for show only. *Rejected:* a shop with money, random boxes, trading, events that end.
- **Shattered Pixel Dungeon**, `Badges.java` (`isUnlocked`, `unlock`, the global badges kept in `badges.dat`) and `CustomNoteButton.java`: what is won once stays with the install; and the player writes names on things for themselves. *Borrowed:* kept for good, in the install's file. *Rejected:* badges as a wall to look at: here it goes on the raft and is met in the run.
- **Brogue CE**, `Items.c` `call()`: the player names a kind of item, for their own log. **DCSS**, `describe.cc` `inscribe_item` and `item-name.cc` `make_name`: the same, and artefacts named from lists of words. *Borrowed:* a name turns one of many into *that one*. *Rejected:* making names by joining words: Spanish articles and jokes do not survive it, so each name is written whole.

## Goals / Non-Goals

- *Goal:* points are worth something after run 5, for about 15 more runs, and what they buy is seen by the whole party in the run.
- *Goal:* a raft with a name is told as one: on the prompt, when it breaks, on the summary.
- *Not a goal:* any help in the run. No name or flag changes integrity, speed, morale, stealth or weather. A flag is not seen by the cutter either.
- *Not a goal:* the player's own words, money, or anything that is on sale only for a while.

## Decisions

1. **The page opens when every boost is bought**, and stays open whatever is given back later. A beginner's 3 points must not have to choose between a joke and a rope. Until then the page can be read, prices and all, and says what opens it: a reason for later costs nothing to show. A boost given back with the page open leaves a count in the profile (`RaftShop.stay_open`), so its points can pay for the first name.
2. **Names cost 3 points, what flies 4.** A run that reaches island 4 pays for one. Eighteen names and nine things to fly are 90 points: about 20 runs at the points that the careers of the review earned. Nobody needs them all; the first one takes one run. These are not difficulty numbers: they buy no help.
3. **The name is the host's, and the run's.** The host marks the run with a flag (`balsa_se_llama_<id>`), so the name reaches every client and joiner the way all run flags do, is kept in a run left for later, and is `LaBalsa.name_in(record)` for whoever asks, on every peer. A run gone on with keeps the name it left with. Rejected: a field of its own in the session's state, which would need its own sync, save and join.
4. **A raft built again has a number.** The count of rafts built is a run flag too. "La Insumergible II" is the joke and it is what happened. The number is the last raft's, one for the whole run. A raft at sea keeps the one it left with (`Crossing.raft_number`), because those ashore may build the next while it sails; anywhere else, two rafts of one split party at once is rare and the last one's number is said. A run that built none has no raft to tell of on the summary.
5. **What flies is each player's own**, a fourth part of the look string (*pinta*), which already reaches everybody in the lobby, in the run and on a rejoin, checked by the host. A part it does not know is dropped and the look stays. Each look slot has its corner of the raft, so four players see four things and know whose each is by where it stands. It is sent at each press and not as the page closes: a host may start the run with a friend's page still open, over the lobby or over the summary before it.
6. **The poles stand on `RaftFittingsLook`**, which already knows where the raft is ashore, at sea, leaning on land and riding a wave. They stand in front of the tarp, on the near edge of the deck, and are not drawn while the raft is wrecked.
7. **The name is said where the raft matters, not everywhere.** The heading of the lobby, the prompt to launch and to work on it, the line when it is built, when it breaks and when it floats again, the summary and the log. The guide, goals and tutorials keep saying "la balsa": a goal must read the same for everybody.
8. **Text room.** 18 characters at most, measured where it is tightest: the lobby's heading with "(4/4)" and the launch prompt on a gamepad.
9. **On a phone two taps buy.** A finger reads a row only by pressing it, and what is bought is not given back, so the first tap reads and the second buys, as when an oficio is picked. What is already bought goes on and off with one.
10. **Solo.** With exactly one player offline all of it works: they are the host of their own run, so the name and what flies are both theirs.

## Risks

- *A joke read 20 times stops being one.* The line of each name is only on the page; in the run there is only the name.
- *Old versions in one lobby.* Two versions do not play together (`NetVersion` is compared before anything else), so a pinta of four parts never reaches a build that does not know it.
- *A raft drawn anew* (`la-balsa-de-verdad`, merged while this waited) made the deck half as big again: a pole at the stern was lost against the planks, so the first one stands at the bow with the sea behind it, and the others are stuck in the tubes at the corners. The corners are four numbers in `raft_flags_look.gd`, with a test that every pole's foot stands on the raft's own picture.
