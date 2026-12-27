# Proposal: que-se-vea-de-lejos

## Why
The game is played on a 1366x768 laptop and on a television across the room too. We looked at every screen at those two sizes. The picture is drawn at whole multiples of 640x360, so on the laptop a letter of the smallest font is 16 pixels tall and on a 1080p screen 27, just what Microsoft's guideline XAG 101 asks of a console. A player who needs more turns on "Grande" in Comodidad, and there the help stopped halfway:

- **"Grande" left out what is read most.** Talk, signs, the item card and the crossing's line were large, but the meters, the clock, the goal, the weather, the friends, the raft, the companions and how many of a thing are in a slot stayed at 8 pixels. From the sofa those are the ones that decide whether one drinks or runs.
- **Some warnings were one pixel thick** whatever the letters: an animal about to bite, the blood of a wounded one, how much of you a soldier has seen, the pull on a rope, the last minutes of a tide.

## What Changes
- With "Grande" the run's windows are read in the large letters: the meters and what is wrong with you, and the word beside a row that says why it moves; the clock, with the day's strip under it, twice as wide; the goal; the weather; the friends with their names, needs and errands; the raft; the companions; names over heads and beside arrows; what a change gives or takes; a boss's window; the sea's bar; the rest window; the call to whoever left the keyboard. How many of a thing a slot holds is drawn twice as large, and so are the halves of the domino padlock.
- Each window keeps its corner and none stands over another, in Spanish and in English. To make that room, the miles of the journey stay in the libreta, and the meters go back to small letters while a window the player opened would hide their last rows.
- Always, with either size: the marks over a creature's head, a bleeding one's drops, the eye of a soldier, the bars of the rope and of the trolling line, the beats of the Músico and the tide's mark are at least two pixels thick inside their outline.
- On a phone with no bars at its sides, where "Grande" is what the game starts with, the menu, map, rest and chat buttons stand under three friends in large letters.

## Impact
- Specs: `ui-shell`, `inventory-hud`, `creatures-ai`, `phone-play`.
- Code: the pieces of `game/scenes/ui/` that write on the run's screen, `letra.gd`, `boss_plate.gd`, `hud_digits.gd`, `strip_slot.gd`, `creature_tell.gd`, `creature_mood.gd`, `bleed_drops.gd`, `body_marks.gd`, `rope_point.gd`, `troll_point.gd`, `touch_controls.gd`, `glass_picture.gd`.
- With "Normal" every window is as it was. Drawing only: no setting is new, nothing is sent, no difficulty number is touched, and with exactly 1 player, offline, all of it is the same.
- The menus with "Grande" are the next change.
