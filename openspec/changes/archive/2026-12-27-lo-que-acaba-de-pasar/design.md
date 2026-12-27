## Context

`con-los-ojos-en-el-mar`, `en-la-cosa`, `gente-con-memoria`, `un-texto-a-la-vez` and `letra-fresca` came out of the first forty runs and each has a subject. This one has a question, asked of every text three more readers stopped at: was it true at that second? The answers are small and lie all over the game, so they are one change with many short requirements instead of a dozen changes of one line.

## Decisions

- **D1. The rule stays, the words change.** A norte's grey sky stops the still and changes no meter (`survival-meters`), so heat and burns go on under it. Taking the heat away would have been simpler to say and would have changed the reefs' balance. The set of a line gets a suffix for where the player is (`_nublao`, `_bleeding`), as it has for the water and for a cay with no shade.
- **D2. In port is one fact, asked in one place.** `WeatherData.patrols_in_port` already decides who can see a launch. The notices about the lure and the humareda, which say nothing then, the forecast of the companion who reads the patrol's log and the launch line now ask it too. The launch line also waits until no squad is ashore: the boat goes home at once, and its people are still on the beach for a while.
- **D3. A whisper before anything else.** While a squad is ashore, companions answer with one line of `guardia_en_tierra`, and open no chat, no news and no exchange by themselves. What they need (food, water, pills) still comes first when asked: it is what the player came for.
- **D4. Old news are not news.** Whoever joins marks as told every flag that was already set, but not the weather nor the place, which they can see. They also keep quiet for 20 s, so joining and the first piece of news are two moments.
- **D5. Yoyo's word is a promise, so it is kept.** 90 s from the first meeting, on the host, saved with the run. Longer than that and dusk would mean nothing.
- **D6. The smugglers' last 20 s.** Their mood opens with a hail that needs 15 s to be read and answered; with dawn on top of it they left in the middle of their own threat. They simply go, unseen, and may come another night.
- **D7. The notebook has one line an island, and the raft goes first.** A raft in pieces is what the player has in front of them. The cay's own line is not lost: it waits for another visit, as any line not read.
- **D8. `aside`.** The later slogans, and whatever else is good to look up and dull to read twice, are notes the libreta keeps and the end's book leaves out.
- **D9. The epilogue's turn is counted over endings of any kind.** An epilogue line belongs to the run and not to the ending, so counting tellings of one ending gave the same car the same words in two endings running.
- **D10. `TALKED_TO` is a condition**, next to `RETURNING`: whom this player has talked to in this run, as the host knows it. Yamilé's greeting is its first use.

- **D11. Hearsay is told, not shouted.** Whoever joins could forget old news altogether, and then ten written lines about a capture would never be read in a run where the capture came first. They keep them for when they are asked, and the shout over the head is for what they lived.
- **D12. One voice for the guard.** A noise, a smoke or a swimmer belongs to the island and not to the boat that noticed it: what was tiring was reading of the axe three times in a minute, from whichever boat, or two jokes at one swimmer in the same second. The light still turns every time, which is what the player must see.
- **D13. The order outranks the creature.** `una-a-la-vez` let a dangerous kind cover any other line of one's own. The hurricane's order is the one thing on that island that kills in a minute, so its bubble carries a mark and the album waits for it.
- **D14. A quarrel steps back by one.** Keeping both halves in one line would be too long for a shout, and starting over from the first pair would repeat what was read. Going back to the last question is what somebody telling it again would do. Once: a passer-by who came four times heard the same question four times and never its answer, so a question is told again one time and then it is the next one's turn, and the answer comes as soon as the question has been read (about 3 s), while whoever heard it is still there.

## Left out

- A line of each companion's own with the dead one's name. The notice of `en-la-cosa` says who it was the moment it can be read, and a second text with the name a minute later read as the same news.

- A way for the notebook to tell a cay seen again and a raft lost on the same page: two lines an island is what `libreta` decided against.
- The bark of the hurricane over a companion's shout: `un-texto-a-la-vez` already gives the row to the danger.

## Reference games

`docs/REFERENCE_DST.md`, "Examine lines" (wiki "Quotes"): a character says another thing of the same object once its state has changed. Borrowed: the state of the world is asked before the line is chosen, and the plain line is what is left when nothing else holds. "Hound waves: timed attacks with a warning" (wiki "Hound/DST"): the warning is part of the attack and says plainly what is coming. Borrowed for the crabs: the words vary, the crabs are named in every one. From the notes of `te-conozco` and `gente-con-memoria` on the three roguelikes (nothing new was opened): DCSS looks for the most particular line of a monster first and falls back to the plain one (`mon-speak.cc`, `_get_speak_string`), which is how the suffixes work, and Shattered Pixel Dungeon does not introduce a quest twice (`Ghost.java`, `interact`), which is Yamilé knowing who has talked to Suset. Rejected: a log of messages to scroll back through, as Brogue and DCSS have, which would make it cheap to say too much. No code, text or number was taken from any of them.

## Risks

- Seventy lines spread over eleven files are easy to repeat. The table in `lines.md` is made from the data by comparing it with main, and `test_leido_en_frio_solo.gd` still forbids two people the same last four words.
