# Design: quien-toca-se-oye

*Quien toca, se oye*: whoever knocks is heard. *Tocar* is to knock and also to touch, and most of this is about what other hands touch.

## Decisions (each with its reason)

- **D1 The knock is `tun_tun`, and it is one at a time.** The bank has it since entre-socios for somebody who turns up at the door in a run, and this is the same news. A friend who is turned away tries again at once, and again, so there is one knock every `knock_gap_s` (3 s). It is for all three reasons, a full party too: to the host each is somebody outside who wants to be written to.
- **D2 The knock takes nobody's place.** What a screen says is heard in place of the press that led to it, and only one sound of a frame plays. A knock answers to no press, so it is played beside whatever else that frame has, as the friend who sits down is.
- **D3 Only in the lobby.** `GameShell` hands the news to the lobby alone, because in a run the host is busy (quien-toca, decision 3). The ear follows the eye.
- **D4 A no for whoever knocked.** `JoinScreen.said_of` gave the engaged tone to all that is not a wrong address or a dropped line. With another version, or another game inside the same version, somebody did answer. That is `refuse`. A full party keeps the engaged tone: there it is just right.
- **D5 A friend's logs are read from the build.** Every peer has each build's contents already (`BuildSite.deposited` and `tags_deposited`), so the listener compares them with a look ago and nothing new is sent. A press puts in several things at once, and a player empties a bag press by press, so a friend's pats come no closer than `fed_gap_s` (0.4 s).
- **D6 Whose it was is known a moment later.** The build tells what is in it and not who brought it. One's own is told by `PlayerBody.fed_site`, as the press is answered. On the host and alone that word is there before this looks. A guest hears from the host first that the build is fuller and then that it was theirs, so a guest waits `fed_after_s` (0.1 s) with what may be a friend's. A friend's log in the same half second as one's own (`own_fed_s`) is not heard: it is one moment.
- **D7 The raft is watched, not her job.** A mend is mostly opened with all it needs in hand, so the job and what is in it come together. If the first look at a job only seeded, what a friend opens one with would never be heard. So the raft is what is watched, from before there is a job on her, and a new job starts from nothing. Whoever has just come is told of an old job within their first moments (`settle_s`), and that is no news. Any other build seeds at its first look, on a guest at the host's first word of it.
- **D8 A heavy find is heard from the build as well.** The item asked for a thud where a watched find turns `consumed`. But a find is used up in four other ways: loaded on a raft that sails, taken along on a raft that is towed, taken by a boatman for his motor (D14), and told of late to whoever joins. The build's own count of heavy units has none of those. So `_step_builds` gives the thud, for whoever is near, and `_step_loads` leaves out the fall of a find that was used up while in hands. One in hands as the raft sails is still heard put down, as recien-llegao has it (`went_aboard` marks it).
- **D9 One thud and no pat.** What goes in with a motor, the two ropes of its job, is not heard beside it. One's own thud is in the ears as the press is answered. A friend's is at the level at which lifting, dragging and dropping are heard already, for a motor weighs the same in any hands.
- **D10 A guest's copy may shrink or grow by itself.** When a player comes or leaves, a build that asks for each player's share asks for another amount, and a guest's copy shows no more than it asks for. So a look with another number of players only seeds.
- **D11 One eye open is quiet.** `RestKeeper.waits_for_friends` is what the screen itself asks before it writes "Con un ojo abierto". While it holds, the player's own snore is held at `eyes_shut_snore_s` (1 s), so the first comes just after the dark has closed (`RestTuning.close_eyes_s`, 0.6 s), and `problems()` holds the two together. Friends who lie near snore on for whoever is up, and for the one with an eye open: that is what they would hear. The wait may also end because the friend who was up died, or left. Then nobody lay down, and a snore one second later would fall on the bells of that death, which last 2.6 s. So whenever the island's rest counts one player fewer, every sleeper begins again with the usual pause (`snore_after_s`, 4 s), those who slept already too.
- **D12 The bar ticks as a slider does.** `LevelBar.picked` comes only when the level changes, so a hand that trembles on one cell is silent and a bar dragged over three cells ticks three times. It is asked for as a press, so a volume with a sample of its own is heard by that alone. Over the title the music has no sample, because its tune is playing, and the bar ticks there.
- **D13 A bar that only shows a level lets the mouse by.** The small bars of Recuerdos and "Lo visto" are the same control. A click on one would have ticked and changed nothing. `LevelBar.small` now ignores the mouse.
- **D14 What Yoyo takes is heard to go.** `BoatmanKeeper.talk` takes a battery or a motor that is within three tiles of him, off the ground or out of the hands of a friend who stands there. With the rule of D8 alone it would vanish in silence, where one in hands was heard to fall before. Every peer is told that the find is used up, and then how many parts he has (`job_changed`), in that order. So the thud comes with his word, for a find that was used up no longer than `fed_after_s` ago. If it makes his motor run, the motor catches at that same moment (`motor_catch`, el-griterio), and that is heard in its place. A find seen for less than `settle_s` says nothing: whoever joins is told of both at once.

## Where the code said otherwise

- The items said that the - and the + give `ui_slide`. In Ajustes they do. In "Sonido" they are heard as the presses they are, and a test of los-menus-contestan holds that. Left so: a button is a button, and a bar is dragged.
- A favour was named among the things a heavy find goes into. One takes it, Yoyo's, and by a call that a search for `consume(` does not find: see D14.

## Left out

- **A knock during a run**: see D3.
- **Who it was.** The pat has no name and no instrument. The goal row says what is in, and the friend is there to be seen.

## Reference games

- **Shattered Pixel Dungeon** (`WndSettings.java`, `AudioTab`, `optSFX`; `OptionSlider.java`): the effects' slider clicks as it is touched, says nothing while it is dragged, and as it is let go (`onPointerUp`) plays one of six sounds of the game, and once in a hundred a seventh. Borrowed: the effects are judged by an effect. Rejected: only at the end, and a different one each time. Ten cells are few, and one same tick at each lets two levels be compared. Also (`ItemSprite.java` `update()`): a thing that lands is heard by the ground it falls on, only if the hero sees it, below full volume. Borrowed: what others put down is heard softly, and near. Also (`CharSprite.java` `showSleep()`, with `EmoIcon.Sleep`): whoever sleeps has a mark over the head and no sound. Our mark stays as it is, and the sound follows the player's eyes.
- **Brogue CE** (`Time.c` `autoRest()`): resting goes on turn by turn and stops as something disturbs it. Nothing to borrow for who snores: there is one player, and rest is never waiting for somebody.
- **Dungeon Crawl Stone Soup** (`webserver/webtiles/process_handler.py` `add_watcher()` and `update_watcher_description()`; `webserver/static/scripts/chat.js` `update_message_count()`): when somebody comes to look on, everybody's list changes without a sound, and a hidden chat counts its new messages in writing. Rejected: our host looks at another window, and a line there is what already failed. Also (`items.cc` `drop_item()`): what one puts down is told in a line, once.
- Nobody joins anybody's run in those three, so none of them refuses a version.
- **Don't Starve Together** (`docs/REFERENCE_DST.md` "Health, healing and sleep" and its notes on joining): they say nothing of what a server of another version answers, nor of what others hear when somebody feeds a build or sleeps. Nothing borrowed.

## Solo

One offline player hears no knock and no friend's pat. A motor they bring is heard once and not twice, or with its weight where it was a pat, and one that Yoyo takes off the ground is heard where it made no sound. They snore as before, for alone the eyes close at once. The bar ticks for them as for anybody.

## Risks

- **A friend who feeds a build bit by bit** gives a pat every 0.4 s at most, for the few presses that a build takes.
- **A guest on a bad line** may get the host's two words of their own log more than 0.1 s apart, and then hears it twice, the second time softly.
- **Two people at the raft in the same half second** are one pat for the one of them who fed it.
