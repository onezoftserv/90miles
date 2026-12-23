# Design: a-tono

*A tono*: in tune. It is said of the guitar, and of whoever dresses for the party that is going on.

How it was measured. A note **rubs** when it is neither in the chord under it nor one of the five plain notes of the key, and lies a half step or a tritone from the chord's root or from its third. One that does so and is still in the key's scale counts half, and one that is out of the scale and touches neither counts 0.7. The held notes of each sound were laid over every quarter second of every score. "All" is the mean over the scores of a run, each weighted by how long it is heard in one. "An hour" is counted in ten recorded solo runs, eight hours in all: the sounds that rubbed for more than a third of their length, at the second they were asked for.

## Decisions (each with its reason)

- **D1 Four sounds are rendered again, and do not follow the key.** They are heard all through a run and two of them say something serious, so they must always be the same notes. What they need is notes that fit everywhere they are heard. The march is in F and the danger in C minor, and the two scales share C, D, F, G and B flat. All four are made of those.

| Sound | Notes before | Notes now | March | Danger | Reef | All |
| --- | --- | --- | --- | --- | --- | --- |
| `pickup` | B5 E6 | D5 G5 | 45 to 0 % | 75 to 8 % | 95 to 0 % | 48 to 4 % |
| `sea_open` | A4 C#5 F#5 | G4 C5 F5 | 78 to 0 % | 94 to 0 % | 84 to 0 % | 70 to 19 % |
| `sea_shut` | F#5 C#5 A4 | F5 C5 G4 | 39 to 0 % | 88 to 1 % | 63 to 0 % | 51 to 9 % |
| `night_near` | E6 B5 | G6 D6 | 54 to 0 % | 71 to 13 % | 91 to 0 % | 50 to 6 % |

- **D2 The pick-up is D and G, and not the G and C that were proposed.** Those two are the notes of `use_done`, the sound of a thing that is used, and a thing taken and a thing used must not be the same two notes. Now the pick-up ends on the note where the other begins. It also rubs less: in the ten runs a pick-up rubbed 29.4 times an hour, G and C would leave 4.7 and D and G leave 2.5. When several things are picked up in a row the sound climbs a scale, and there G and C would be a little better (16 % of the notes against 20 %, and 59 % before). But 655 of 716 pick-ups in those runs were the first of a row, so the first one decides. A lower sound seems softer to the ear, and its filter was opened from 1500 to 2200 Hz so that it is not dull. It measures as loud as it was with 1 dB less in the bank, and a small speaker takes 1.8 dB from it.
- **D3 The pick-up's own detuning goes from 4 % to 1 %.** Each row of pick-ups is tuned a little off the last, so that the ear does not tire. 4 % is up to 70 cents, more than half of the way to the next note, and it undid any choice of notes. 1 % is 17 cents. The two sounds of the sea go from 2 % to 1 % for the same reason.
- **D4 The bell's upper partial is softer.** The dusk's bell went up three half steps, and a bell has partials that belong to no scale. The one near 2.7 times the note is at 4.2 kHz now, so it went from 0.22 to 0.15 of the level, and the second bell's from 0.22 to 0.18. The cricket after it is as it was.
- **D5 Tunes written in C move with the score, and the number lives on the score.** They meet every key there is, so no fixed notes cure them. `SoundData.key_step` says how far a tune in C moves to be in that score's key, and `in_c` says which sounds are such tunes. `AudioManager.play_sfx` reads the score heard most, at `key_level` (0.3) or more. With no score, or with the music's volume at nothing, nothing moves. It is one place for every listener, so nobody who plays a sound has to know. `sfx_placed` goes on reporting the pitch that was asked for.
- **D6 Three semitones and no more.** A sound that is played faster is also shorter and brighter. At three semitones up it is a sixth shorter, at three down a fifth longer, and it is still the same instrument. No score needs more. One is left alone though it is not in C all through: the soap opera on the radio, six bars in ten in C minor and a quarter of it, the advertisement, in C. With a step of 3 the eighteen tunes would rub 17 % of the time in place of 21, and be wrong over the advertisement, where they are right now.
- **D7 The number is worked out of the score, and a test holds it there.** `music.key_step` compares the notes of each section with the major and the minor scales, takes the major of the same signature, and needs two thirds of the bars to agree. A score that has all the notes of C but one stays at 0. It gives twelve scores a step (2 up for four of them, 3 up for three, 2 down for four, 3 down for one) and 0 to all the others. `test_music.py` fails when the bank says something else, and names the number. A new score cannot forget it.
- **D8 Which tunes.** The share of the time each rubs, over all the scores, and over the danger:

| Sound | All | Danger | | Sound | All | Danger |
| --- | --- | --- | --- | --- | --- | --- |
| `album_new` | 26 to 7 % | 46 to 0 % | | `promise_kept` | 18 to 8 % | 15 to 3 % |
| `use_done` | 12 to 5 % | 0 to 0 % | | `look_out` | 18 to 5 % | 27 to 0 % |
| `feat_done` | 24 to 7 % | 35 to 0 % | | `all_better` | 21 to 12 % | 23 to 7 % |
| `recipe_new` | 14 to 5 % | 6 to 0 % | | `roast_ready` | 34 to 9 % | 64 to 0 % |
| `skill_up` | 9 to 3 % | 12 to 0 % | | `prize` | 12 to 4 % | 0 to 0 % |
| `favour_done` | 19 to 5 % | 31 to 0 % | | `prize_big` | 16 to 5 % | 16 to 0 % |
| `party_join` | 23 to 7 % | 35 to 0 % | | `morale_down` | 20 to 2 % | 57 to 0 % |
| `party_gone` | 27 to 8 % | 44 to 1 % | | `back_up` | 30 to 8 % | 53 to 0 % |
| `promise_made` | 13 to 8 % | 0 to 5 % | | `lost_them` | 23 to 9 % | 33 to 3 % |

  The mean of the eighteen goes from 20 to 7 %. The last two were not on the list of sixteen that this change began with. They are tunes in C too, and both are heard with the danger music on: one gets up, or shakes a boat off. Over the theme of the landing with the child, and over the theme of the party that stays, the prizes rubbed 94 % of the time and now 0 %.
- **D9 Which stay.** `morale_up` would be better in general (38 to 29 %) and worse over the last crossing's tune (8 to 21 %). `boss_won` is heard as the giant's own music ends, and that one's step is 0. `build_done` is a hammer. `landing_tune` and `lost_tune` are scores themselves. `arrival` and `act_change` are heard where one music has gone and the next is not in yet, so there is mostly nothing to agree with (in the ten runs they rubbed 0.3 times an hour and never). Horns, bells and alarms are signs, and a sign has one voice.
- **D10 The prizes' scale is five notes.** The steps are 0, 2, 4, 7, 9 and 12 semitones, the scale the pick-up already climbs, and no two of its notes rub. The level is the next note. Past the last step it stays there, as the pick-up does: a run rarely wins seven things, and higher would be thin.
- **D11 The strum wins over the one pluck.** `cada-cosa-a-su-hora` made one sound of a press that shows it all, because the plucks ran on for nearly two seconds behind the rows. The strum cures the same fault and says more. It is over within a second for six things, one can hear how many there were, and the rule is the same for "Reducir destellos", where all rows come at once with no press. So `SummaryScreen.hurried` is gone, and `MenuSounds` only asks whether more than one row came out since its last look. `strum_gap_s` is 0.12 s. The bank lets `prize` repeat after 0.1 s, and a test holds the one over the other.
- **D12 One big chord at a time.** `prize_big` rings for 2.4 s. In a strum there is one, and it is last. One by one, a second big one within `prize_big_s` (1.8 s) of the first is played as the next small one. On a first landing two or three things can be the last of their kind, and their chords covered each other.
- **D13 The theme waits for the tune.** The falling tune goes at 108 beats a minute through C minor and ends in C major. The theme of a lost run goes at 112 through G minor and C minor. The theme was only 2 to 6 dB under the tune, and in the tune's own pause it was the louder of the two (-25 dB against -29). Now `SummaryScreen` asks for the theme as the tune's file ends, 6.97 s after it begins. The last note of the tune dies at about 6 s and the theme takes a moment to come in, so there is a breath of about 1.4 s between them. A bright landing tune keeps its theme under it as before, and so does whatever has no falling tune: a party that stayed, and a cut line with a living player.
- **D14 Whoever leaves takes the music along.** If the screen goes first, no theme starts: the next screen has its own music. If a page or a window is opened before the tune has fallen, the theme starts there and then and the tune is let go. Reading one's keepsakes in silence is strange, and so is a tune of defeat as one comes back from choosing a hat. `cada-cosa-a-su-hora` held the tune back until the page was closed. That was right while the theme played from the start. A page opened after the tune began changes nothing: the theme comes when the tune is over.
- **D15 A run's loops go out.** With the theme held back there is nothing over the cut of the sea, the wind and the night, and a cut is heard more than what it cuts. `stop_run_loops` takes them out of the service's list at once, so their level and their turn read 0 as before, and lets each go out over `run_out_s` (1.5 s) by itself. The next run gets loops of its own. `stop_loops` still stops everything at once, also what is on its way out.

## Reference games

- **Shattered Pixel Dungeon** (`Music.fadeOut(duration, onComplete)`, used in `HallsBossLevel.unseal()`: the boss's music fades for five seconds, and only its callback starts `THEME_FINALE`): borrowed, one piece ends and then the next begins, and what ends goes out and is not cut. (`Sample.play(id, leftVolume, rightVolume, pitch)` and `Gold.doPickUp()`, with a random pitch from 0.9 to 1.1): rejected for tunes. A tenth up or down is nearly two half steps, right for coins and wrong for notes. `Sample` never looks at what `Music` plays. (`SuperNovaTracker.act()`: three blasts, now and `playDelayed` by 0.25 and 0.5 s): borrowed, a few of the same in a quick row are one event.
- **Brogue CE** has no sound at all. Nothing to borrow.
- **Dungeon Crawl Stone Soup** (`play_sound()` in `sound.cc`, and `one_SDL_sound_channel` in `options_guide.txt`, off by default: with it on, a new sound stops the one before it): borrowed in one place, that two loud things may be one too many (the second big chord). Rejected as a rule: a cut sound is worse than two.
- **Don't Starve Together** (wiki "Soundtrack/DST", as `la-vitrola` read it; `docs/REFERENCE_DST.md` has no entry on music): its music changes with the season, the place and the danger, as ours does. Nothing we read there says that its short sounds follow the key, so nothing is borrowed for that.

## Solo

One offline player hears all of it, and hears it more often than anybody: every pick-up is theirs, and so is every lost run. The tests of `test_a_tono_solo.gd` have exactly one player, except for one with three friends in one session and no network. `test_a_tono_net.gd` has a host and a guest over localhost. In both, each hears the same news in the key of their own music.

## Risks

- **A tune that moves is a little shorter or longer**, by a fifth at the most. A caption stays as long as it did.
- **The key is that of the moment the sound begins.** If the music changes while a tune sounds, that tune stays in the old key. The tunes last two seconds at most, and the scores take longer than that to change.
- **A lost run has seven seconds without a theme.** Before, it had one from the first second. In them one hears the bells, the prizes and the tune, and nothing under them.
- **An old habit.** Whoever knows the old pick-up will hear a lower one. It says the same thing in the same rhythm.
