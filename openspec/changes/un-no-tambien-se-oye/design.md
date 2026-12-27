# Design: un-no-tambien-se-oye

*Un no también se oye*: a no is heard too.

## Decisions (each with its reason)

- **D1 One sound for a no, and one gap for all of them.** It is `refuse`, which menus, traders and the rest key say no with already. The same press can be refused twice over: the row at the top says that the tide comes up here, and the drying line beside the player says that it is empty. So one listener, `HandSounds`, says all of them (`refused()`), no closer than `no_gap_s` (1 s). Whoever hammers the button hears one no a second and not a rattle.
- **D2 The row says that it said no.** `RunHud` shows its two refusals in `_say_ground` and `_say_no_dive`. Both end in one local signal, `said_no`, right where the line is shown, so what is read and what is heard cannot come apart. With no line there is no sound: whoever presses on nothing at all, with nothing to set up, is still told nothing.
- **D3 What only waits is known before the press.** Two kinds of thing answer a press with nothing: a prompt that only says what is missing (`idle_prompts` in `hand_sounds.tres`: the bucket on its way up, the well with no rope or no water, the ship's plates with no pliers or no nails left, the plant and the lamps with no fuel, La Vieja whose eggs one took), and a food point that has nothing to do and shows what it waits for, with no key (`InteractPrompt.only_waits`). The listener already remembers what was on offer just before the press (`Offer`), and now also whether that was `idle`. An animal that takes no notice of this player now (`Creature.wait_key`: the nest, for whoever is too tired to kick it) is the same.
- **D4 A bucket nearly up is worth the press.** The well's hold is one second, and a bucket that comes up within it gives its cup to whoever holds on. So the bucket is a no only while its wait is longer than the hold.
- **D5 The dead ask, and the host may say nothing.** The host answers what an ánima does by showing it to everybody, or not at all: too soon, too far from a living friend, or nothing there to warn of. No answer is sent for a no, and none is added here. `AnimaControl.asks` tells the listener of the ask, before it is sent, because on the host the answer comes within the same call. After `asked_wait_s` (0.5 s) with no `anima_shown` of this very player and act, it was a no: `refuse`, `asked_no_db` (6 dB) softer than to the living, heard by whoever asked and by nobody else. Three presses within that time are one ask, and one no.
- **D6 Two windows said no in words alone.** The panel of a place shows a choice dimmed when the player has not got what it asks for. A press on it wrote the refusal and was heard as a press that works. A trader asked with nothing in hand did the same. Both now say `REFUSED`, which takes the place of the press.
- **D7 Out of breath, by the row's own number.** `out_of_breath` was made for a swimmer off an island who is winded, and `player.winded` is never set in a crossing. There the energy is the breath: the swim drains 3 of it a second, and at nothing Salud goes. `AlarmSounds` now asks `Crossing.strength_left_s`, as the row does, against the same `drown_lead_s` (8 s in `crossing_text.tres`; no second number), so eye and ear are told together. It comes once for each time in the water. A life vest makes that time endless (INF) and nothing is said.
- **D8 Nobody yawns in the sea.** Before, `tired_low` fell at 25 energy, which is 8.3 seconds from drowning: at the right time, the wrong word. The cue for energy does not look while its player is in the water, so it neither speaks nor counts as spoken. Back on dry wood with 25 or less it speaks by its own rules, and whoever was told before they fell in is not told twice.
- **D9 The splash first.** Somebody can fall in with less than eight seconds left. `fall_in` and `climb_aboard` last 0.9 and 0.8 seconds, the last of them a tail, so neither the gasp nor the yawn comes within `splash_s` (0.8 s) of going in or out. Of eight seconds that is little, and a gasp under a splash is not heard at all. A crossing that ends in the water ends behind a dark screen and the landing's tune, and the yawn waits until that has cleared.
- **D10 Thirst waits its turn.** It was the one warning of the body that `RunSounds` said, at once and over anything. It is now in `AlarmSounds`' queue: Salud, breath, the sun, thirst, hunger, tiredness, no closer than `gap_s` (1.4 s) to one another. Its numbers are the ones it had: 25, where the Sed bar starts to pulse, and again after 30. They are in `alarm_sounds.tres` with the rest and no longer in the bank.
- **D11 A dry mouth.** The old sound was a thin square wave a fifth down, half a second long, which said "alarm" and not which. Every other warning of the body says what it is: the stomach growls, the breath runs out, somebody yawns. The new recipe is a dry tongue that clicks twice against the roof of the mouth, a dry breath with nothing in it, and the muted two-note voice of `health_low` a fifth further down. It is mouth and voice, as thirst is, and the last note droops, because it is half a joke, until it is not. Its caption is "Boca seca", or "Dry mouth". See the numbers below.
- **D12 A sip is a swallow.** What a friend holds out to somebody with a full bag is drunk there and then (`item_sipped`). Nothing changes hands, so it is no `hand_over`. It is `drink_gulp`, at the drinker, as the cup gets to their hands: the same flight (`TakeFly`) that the eye follows, 0.22 to 0.45 seconds. The giver and the drinker hear it whole and anybody else `mate_db` softer. If the two stand further apart than a hand reaches (`PlayerBody.HOLD_REACH_PX`) the cup was thrown, and `throw_out` leaves the thrower first, as with anything else that is thrown. The drinker's bars rise at that moment and `use_done` would fall on the gulp, so `ToldGains` keeps it quiet, as it does for a meal at a trader's.
- **D13 A call that nobody answers.** A host who presses "Pegar toc, toc" is told on the screen that it rings, for three minutes, and then that nobody answers. By then nobody is looking. `InviteScreen` says `NO_ANSWER` once for each house as it turns `UNANSWERED`, whether its window is in sight or not. The same friend's message pasted again is another call, and may go unanswered again.
- **D14 No words, no sound.** `RestKeeper.show_note` wrote an empty line and told its listeners all the same. For a player held by the guard or down there is nothing to say, so a caught player who pressed the rest key heard a no with nothing to read. It now remembers the note and stops there.

## What was measured

Nobody could listen, so the old and the new `thirst_low` were rendered over the beds as the game plays them, at 24 places of each bed, and looked at as spectrograms. How far each stands out of the bed in its best third of an octave, in decibels, and for how long it is 6 dB or more over it (medians):

| Over | Old, at -8 dB | New, at -2.5 dB | `out_of_breath`, at -6 dB |
|---|---|---|---|
| Sea and wind, by day | 33.5, 0.49 s | 39.5, 0.73 s | 39.2, 0.61 s |
| `sea_laps`, sea and wind, by night | 34.2, 0.49 s | 39.0, 0.73 s | 39.1, 0.61 s |
| A squall, with its rain | 29.8, 0.48 s | 37.3, 0.73 s | 36.8, 0.60 s |
| A beach, with surf and birds | 33.5, 0.49 s | 40.2, 0.74 s | 40.4, 0.62 s |

- The old one spoke at 250 to 350 Hz and with a thin edge about 10 kHz, where a phone and an older ear have little: 15 % of it is over 2 kHz. The new one speaks at 250 to 1375 Hz, and 5 % of it is over 2 kHz.
- The clicks alone, the first 0.16 seconds, stand 36 dB or more out of every one of the beds: whoever knows them needs no more.
- What a small speaker keeps of it is -15.4 dB, where the old one had -17.6 and an alarm must have -23.
- The level is the mix's own (`mix.py --apply`, the alarm tier: as loud in its loudest moment as the other warnings). By that same rule the old one would have been 1 dB louder and no more, so 3 to 6 dB of the difference are the recipe's own.
- `refuse`, `drink_gulp` and `throw_out` keep their recipes and levels. Over the first three beds they stand 22 to 26, 27 to 28 and 28 to 35 dB out, the least in the squall. The soft no to the dead is 6 less: 16 there, 20 on a calm sea.

## Where the code said otherwise

- The items said that a tap at a nest one is too tired to kick plays the sound of a job done. It did not: `kick_nest` has no row among the holds, and the tap was silent. It is a no now (D3).
- They asked what the paste button of the invite window says. It is heard as the press it is, so the ring that starts then needs nothing of its own. A message pasted straight into the field is typing, and typing is silent.
- They asked for silence as somebody comes in from the house that was called, if something says it already. It does: `seat_in` in the lobby and `tun_tun` in a run. So nothing was added.
- The invite window lives no longer than it is open. Behind another window it still hears the call run out (D13). Once closed it is gone, and so is the only place where "Nadie contesta" is written. A sound with nothing on any screen to read it by would be a riddle, so then there is none.

## Left out

- **What tells how, and not no.** A tap on work that is held is told to hold the button. That is advice, and no refusal.
- **A thing that waits and still does something.** A drying line that has fish on it and more in the hand of whoever comes says what it waits for and takes the press all the same.
- **A build that lacks what it asks for** says `refuse` already, by its own answer (`PlayerBody.fed_site`), and a weak builder's work is slow and not refused.
- **What a dead player asks for as a crab.** The crab walks, takes and lets go on every screen, or does not, and the one who asked is looking at it. Its asks are not among those the host may leave unanswered in silence (`AnimaControl.asked`).
- **A friend's last strength**, told to the others. Everybody's own body speaks to them alone. Their friends see them in the water.
- **A new sound for the no.** It would be one more to learn, for what `refuse` says already.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.java` `actUnlock()` and `actOpenChest()`; `Waterskin.java` `execute()`): a locked door with no key, a locked chest and an empty waterskin each write one line in the log (`GLog.w`) and make no sound, where the same press that works is heard (`UNLOCK`, `DRINK`). Borrowed: the line, which we had. Rejected: the silence. In a turn-based game the hero stands still and the line is all that moved; ours is a moving screen, and nobody looks at the top of it. Also (`Hunger.java` `act()`): hunger speaks once as it crosses its step, in writing. Also (`Hero.java` `damage()`, `HEALTH_WARN` and `HEALTH_CRITICAL`): the one warning that is heard is for a heavy blow, louder the worse it is. Borrowed: a warning belongs to the crossing of a step and not to being under it.
- **Brogue CE** (`Time.c` `printNutritionMessages()` and `handleHealthAlerts()`): hunger tells each of its steps once, and says in the same line if there is no food in the pack; health flashes over the player's head at each of four steps. Borrowed: the word comes with the place where one looks, which for us is the ear. Rejected: more than one step for thirst. From 25 down to nothing there are only a few minutes, and the bar pulses all through them.
- **Dungeon Crawl Stone Soup** (`message.cc` `canned_msg()`; `main.cc` `process_command()`, `flush_input_buffer(FLUSH_ON_FAILURE)`; `player.cc` `flush_hp()`): every refusal is one of a short list of lines, the same for the same cause wherever it comes from, and a command that failed throws away the keys that were typed after it, so that a no is not hammered through. Borrowed: one no for all, and a gap for whoever hammers. `flush_hp()` writes its warning at every loss under the step. Rejected: that is a rattle.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Examine lines", "Falling overboard" and "Biggest lessons"; wiki pages Quotes and Drowning): an action that is not allowed has a line of its own for each character, and danger is said before it hurts: a spoken line before the dark strikes, growls before the hounds. Borrowed: a no is answered where the player is, and the body is what speaks, not a bell. Rejected for the sea: nobody swims there, whoever falls in is moved to the nearest coast, so it has nothing to say about the last eight seconds. The pages read do not tell what a ghost hears when nothing comes of what it asks.

## Solo

One offline player hears every no of the hands and of the two windows, their own dry mouth, and their own last breath in the sea, for which alone nobody comes: the climb is theirs. They have no `AnimaControl` and never ask as the dead do, nobody holds a cup out to them, and they call no house. Their own drink is one swallow, as ever.

## Risks

- **A guest whose line takes more than half a second** to come and go may hear the no before their mark appears. The mark still says yes. A longer wait would come too late to belong to the press.
- **A no a second** is the most that somebody who keeps hammering can get, at the level of a refusal in the menus.
- **The caption** takes a row of the written sounds, which holds the last three. The same warning was silent for whoever cannot hear.
