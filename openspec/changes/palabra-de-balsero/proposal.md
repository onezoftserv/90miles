## Why

About a hundred changes went in after the first check of the game's promises, and many brought new words. A second reading set some 2,160 of those statements (what people and the player's own voice say, the libreta, the hints, the notices, the sounds in writing, the endings, the nicknames and the player's guide) against what the game does. Forty-one looked wrong; a second pair of eyes tried to prove each one right, and thirty-five stood. More readings followed as more went in (another 6,980 statements, 50 not so; of these, 22 in the last three pull requests, for sound, for co-op and for the first two islands, and in the first fixes of this change). Two of the first cost something: a player whose friends lost the line longer than 90 seconds ago reads that saving will keep their things, and Tania tells the party to hide in a squall, the one time when no boat comes.

## What Changes

- **Nobody announces a boat that is in port.** Tania and her badge leave out the boats a squall sends away, and nothing says that the guard "watches the sea again" while a squall or fog keeps it from seeing.
- **Companions talk about what happened.** The plane's box once it has fallen, the bale while its owners may still come for it.
- **Who stayed is not missing.** Tomás, who asks to stay on the last cay, is on no list of the lost, and *Todos* no longer says that everybody came.
- **A nickname counts what it says.** Ropes pulled tight are counted (nobody could earn that one), getting oneself up is no first aid, and what a snare caught did not come out of the water.
- **The red tide is this cay's.** Its smell is said once on each red reef, by what it poisons: fish, oysters, conch, lobster.
- **A guest knows what a lost host means**: join at once if the line was theirs, wait if the host's game closed, and nothing to wait for if the host gave the run up, which the host is now told loses it.
- **Leaving a party says what it costs you.** A guest on the ground or with the guard reads that what is theirs is lost if the wait ends so; the host reads that giving the run up loses it also for whoever left before, and how to keep it. A host who does not answer is not said to have closed the game: the line may have dropped, and then there are seconds left to come back in; and whoever hopped to another network reads to look at that first.
- **A job ashore can be done.** Sea water, rum and beer are no drinks to take to a friend, the coconut is thrown by whoever has one, and the fire that draws the guard is lit on the shore, where a boat sees it.
- **A lost signal is heard whenever it is written**, and a fly, or a boat that takes people away, is written as what it is.
- **La Vieja dives.** At sea, the turtle's end sounds like a dive, not like a raft breaking.
- **Words**, in both languages: the guide's water at sea, its 90 seconds, who the raft takes and what rest gives back; Ramón's motor and his name for the shark; the two boats that tow the raft; the last crossing's squall; Caridad's and Tomás's last pages; the American cutter's loudhailer; the village that has people in it; the norte's clouds; how one swims and gets one's breath back; the manchineel's shade, the sail board's card, the wood that floats a raft again; what the fog hides from Garrido, the shade Tito does not have, what burns besides the sun, three words about a death, the guide's yellow arrow; what the raft's name, two keepsakes and the storm cay's ending ask for; five sounds in writing; and the lines that said "raft" on any vessel.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: when a companion speaks of the plane's box and of the bale, and Tania's forecast in a squall.
- `guardacostas-stealth`: what is said of a lure in a squall or in fog.
- `escape-routes`: the family's boat and the guard's dinghy tow a finished raft (the rule since `a-remolque`; the two requirements still said it stays).
- `endings-progression`: the loss line, what a nickname counts, and the note of another run getting ready.
- `ui-shell`: how long a dropped player is waited for, and what leaving costs.
- `audio`: the end of a living carrier, and when a lost signal is heard.
- `coop-networking`: what the notice of a silent host says.
- `weather-daynight`: what is said of a red tide.

## Impact

- Archive after `el-que-se-va-primero`: both change "Abandoning a run" (`ui-shell`), and this one's text is the newer.
- Also the texts of two changes not archived yet: `manos-en-la-orilla` (what counts as a drink, where the fire is lit) and `quien-toca` (a host who does not answer).
- Code: `shore_jobs.gd`, `alarm_sounds.gd`, `game_shell.gd`, `join_screen.gd`, `title_screen.gd`, `patrol_forecast.gd`, `launch_sight.gd`, `lure_watch.gd`, `humareda.gd`, `avioneta_keeper.gd`, `avioneta_tuning.gd`, `ending_scene.gd`, `practica.gd`, `practica_tuning.gd`, `item_user.gd`, `world_item.gd`, `crossing_ropes.gd`, `sea_sounds.gd`, `sea_sound_tuning.gd`, `marea_watch.gd`, and the lines of `host_lost_screen.gd`, `pause_menu.gd`, `summary_screen.gd` and `balsa_page.gd`.
- Data: the ten companions' talks, Caridad's page, the player's voice, three endings' words, the nicknames, the sound bank's captions, two routes, the crossing's and the ropes' lines, the last crossing's opening, the guide.
- One new run flag, `avioneta_caja`. No message between players changes, and no number of difficulty, healing or time.
