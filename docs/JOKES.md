# Who keeps which joke

One joke has one owner. When two people tell the same one, the second time it is a repeat, and the player hears the writer. Before you write a joke, search the game for it (`game/resources/`, and `openspec/changes/*/lines.md` for what is written and not built); the same one was often told already. When you find it, give the new person something of their own trade or story.

This list is not every joke. It is the ones that were told by several people until somebody read everything in one go (2026-12-23), and who kept them.

## v1

| Joke | Owner |
| --- | --- |
| "I know that face" | Rodríguez (the capture) |
| The frequent customer's card, the second volume of the file | Rodríguez |
| "On the ration book" for what falls from the sky | Delgado, Yunior |
| American cars that do not sink, they get sunk | Tomás |
| What goes in the minutes | the three with the motor; Fefa keeps it out of them |
| Next month, says the State | Garrido; the five-year plan is El Recomendado's |
| Cooked by the sun | the player's own voice (mojo, no oil), the other balseros (the frying pan), Yunior (the egg), Gary (this side is done) |
| The squall as a shower | Yamilé |
| A black sky as a blackout | Tania |
| The rain with no permit | Garrido |
| The heart that gets off and comes back | Alfredo |
| "Closed for inventory" | the patrol boat's loudhailer |
| Calling the roll and answering for those who are missing | Suset |
| "Ten minutes and it's good as new" | Papo |
| "Extra innings" | Yusnavy |
| "He must be eating" | Ramón, only about Rolandito |
| The enemy who never came | Tomás |
| The meeting suspended for the weather | Fefa |
| "You said you were going to the bathroom. That was on Tuesday." | the promises in the libreta |
| Something heavy that ends up holding a door | Tomás |
| Getting married twice, for the beer | Tomás |
| Joining a line without knowing what it is for | Papo |
| Free shade | El Loco |
| A page of your own in somebody's book | Eusebio |
| "That's not medicine, it's faith" | Alfredo |
| The storm that makes a lot of noise and passes, like an official | Rosita (Caridad says it of a bad class) |
| The hurricane, the only one who warns you to your face | El Chino |
| The forecast that arrives when it is over | Rosita |
| "The power's gone, and this time it's me" | the player's own voice |
| All the lights on at once, unheard of | Tania |
| The food is not missing, it is in a meeting | El Recomendado |
| "Diagnosis: ... Treatment: ..." | Dayana |
| A lifetime asking for water, and look when it comes | Dayana |
| "Doesn't ask for your ID" | the sea, in what is said of a death; the sun, in the libreta |

## v2, written and not built

| Joke | Owner |
| --- | --- |
| "You again!" as a greeting | the man on the foam, the one with the rod |
| Water sold apart from the shade | the man who sells your raft |
| "It's my fault" said at last, and agreeing for the first time | the exes; the two in the rowboat |
| "I wouldn't trade it for anything" | Mirta |
| "How did I get here before you?" | the man in yellow |
| The story that grows each time it is told | the two who went fishing in your raft |
| Who is last in line | the people waiting for the phone (`otros-cuatro-sitios`) |
| Selling the same thing several times | Tito |
| "At last", when the sea takes something | the toilet and its running water |
| The empty fridge | the man in plain clothes |
| What they pay at the hotel | Evelio, the guard (the lifeguard has the crab that is not on staff) |
| The palms that left | Evelio |
| "I have a cousin just like you" | Zenaida |
| Scoldings by quota | Evelio, to a cap |
| Disappearing without an interview | the magician |
| Fuel that runs out on schedule, with an apology over the loudspeaker | the patrol of Operativo nacional |
| The crab with a complaint, who gets his ration in full | the crabs of La venganza del cangrejo |
| Giving hurricane season an extension | Temporada ciclónica |
| Wearing all your clothes so they don't count | Equipaje de mano |
| Going to the neighbor's for a light, and nobody's in | Ni un fósforo |
| The raft's previous owner | the hole of Balsa de segunda mano |
| How you came out in the photo; the ID photo nobody would know you by | the plane and the drone of Ya tienes expediente |
| The clothes that go back and forth in the post, somebody who mails herself, a hen in the oven | your aunt's box (El encargo) |
| Lunch was him, for once | the logro for the shark |
| Transferring the case | the logro for driving off a boss |
| The one with the binoculars loses his bonus | the logro for never being caught |
| The evil twin who isn't in any ending | the logro for four endings |
| The good china, for looking at | the foot of the logros' page |
| Your mother says you can't do a thing | the logro for the seven oficios |
| The two logbooks that both gossip about you | the title's question (`dos-casas-una-libreta`) |

## Forms that wear out

Each of these is fine once. They were counted several times in one run, so think twice:

- lines that open "Con este calor" (or "Con esta neblina") or "Bueno,";
- lines that close on "gratis", "sin cola", "por si acaso", "igualito que en la casa" or "y nadie preguntó";
- "Es el primer... que..." and "Nunca había..." in the libreta;
- lists of three;
- a second sentence that explains the first.

`test_leido_en_frio_solo.gd` fails when two people of v1 end a line on the same four words, and lists the everyday exceptions with their reason. For the jokes that have words of their own ("closed for inventory", "in a meeting") it also looks through every text of the game, and fails when somebody else says them: its list `TOLD_IN` names the files that may.
