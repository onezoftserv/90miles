# Design: los-menus-contestan

*The menus answer back.*

## Decisions (each with its reason)

- **D1 A screen says what happened, not which sound.** `MenuSounds.say(Said.REFUSED)`: nine words, whose sounds are data in `menu_sounds.tres`. The buttons are still heard without any screen knowing; only what no button can know is said. With no shell (a screen alone in a test) nobody listens and nothing happens.
- **D2 What a screen says replaces the press.** One sound a frame, as before, and this weighs the most: a press that is refused is one buzz, and not a click with a buzz on it.
- **D3 The host-lost window was a mistake, not a silence somebody chose.** `play_shell_music` says it plays there and the spec says "under every menu"; the window is opened by hand and nobody asked for the tune.
- **D4 A lost line is not a tragedy.** The tone sinks and the plug pops: funny and short. A run that was kept is warm, because it is good news in the same window.
- **D5 A join that fails is the engaged tone of an old telephone.** It comes ten seconds after the press, when the player has looked away. It has to call them back, and it is as true of a party that is full as of nobody there. A name or an address that is none is a plain no, at once, and a line that drops half way in is the line that drops.
- **D6 The storyteller's card gives way.** Half of what it tells is a box opened, a radio found, a motor that coughs: the thing is heard, and a flick of paper over it would be noise. It waits a quarter of a second, and says nothing if anything with a caption (that is, anything the bank thinks is news) was heard around it. Under a sign that is being read it waits, as its words do.
- **D7 The landing card is a pencil, very low.** It is the moment people sit back; the ending's own theme is under it. The first line has the landing's tune, so it adds nothing. When the scene gives way to the libreta a page turns.
- **D8 One syllable for a friend's shirt, once they have settled.** Somebody trying on forty shirts would be forty syllables. One's own is heard as it is tried, in its window.
- **D9 A volume is heard by what it turns.** The samples go by the bus they are for, as only the voices do among the one-shots. The effects need none: the press is an effect. Over the title the music needs none either: it is playing. The voices use the instrument the player will talk with.
- **D10 Left silent on purpose**: the raft that sails the 90 miles on the summary (the ending's music is on), the points put away, an ending's picture in Recuerdos, the wait while an island is made, and the autosave, which is nobody's business.
- **D11 No captions.** Everything here is on the screen in words already.

## Reference games

- **Shattered Pixel Dungeon** (`WndSettings.java` `AudioTab`, `optSFX.onChange()`: the effects slider plays one of a handful of the game's own sounds each time it moves; `optMusic` plays nothing, since the music is on; `Button`'s click in `StyledButton`, `IconButton`, each by itself): borrowed, a volume is tried with the real thing, and nothing for the tune that is already playing. Rejected: each screen playing its own click, which is how some get none.
- **Dungeon Crawl Stone Soup** (`sound.cc` `check_sound_patterns()`: a sound is matched to the text of a message as it is written; `message.cc` `canned_msg(MSG_OK)`, "Okay, then." when something is called off): borrowed, what the game writes is what can be heard, and calling something off is an answer too. Rejected: matching words, which breaks with every translation.
- **Brogue CE** (`IO.c` `flashMessage()`, `temporaryMessage()`: it has no sound, and a word that matters flashes across the board): borrowed, a refusal has to reach somebody who is not reading the line at the bottom.
- **Don't Starve Together** (wiki "Dedicated Server", and our notes in `docs/REFERENCE_DST.md`, "When a player disconnects"): what a guest hears as the server goes is not told there, so nothing is borrowed; the case itself is, that a guest's run can end by somebody else's hand and has to be told apart from one that was kept.

## Solo

All of it but the lobby, the host's line and the rematch is a lone player's too: the papers, the volumes, the keys, what is locked and a run kept for tomorrow. Tested with one offline player.

## Risks

- **A card that tells of something with a captioned cry nearby** (a gull, half a second before) comes in silent now and then. Better than a flick over a motor.
- **A picked-up habit**: a screen written tomorrow that refuses something and does not say so is silent, as today. It is one line to add.
