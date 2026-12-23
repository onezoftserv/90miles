# Design: sin-esperar-la-orquesta

*Sin esperar la orquesta*: the dance starts with whoever has arrived.

## Measured

This machine, headless, with other work running on it: opening the bank took 250 to 307 ms and now takes 24 to 103 ms, which is reading its text. The 559 files it names, 34 MB, are in 0.2 s later when the system has them at hand, and the game's own thread spends under 5 ms on them in all. On the owner's PC, before this change, the bank's part of the start was 0.34 to 0.39 s in the packed game, and 0.58 s from source when it was started a second time.

## Decisions (each with its reason)

- **D1 A name and not a resource.** Godot reads everything a resource holds as it opens it. The only way for the bank to open without its files is not to hold them. `file` and `take_files` are plain paths, picked in the inspector. They are `@export_file_path` and not `@export_file`, which writes a uid: `mix.py` and `run_mix.py` read the names in the bank's text, and a sound whose name they cannot read would go out at any level with their check green. The export takes every imported resource (`export_filter="all_resources"`), so a file that only a name leads to is still in the pack.
- **D2 The bank stays one file.** Two banks, a small one for the title and the rest, would have needed no new class. But then whoever adds a sound has to know in which of the two it goes, and every tool has to read both.
- **D3 Read all, and not only what is asked for.** The files take 34 MB of memory, as they did. Reading each as it is first heard would save some of it, and would put a small read, with a virus scanner looking at it, in the frame of the first bite or the first thunder. That is the hitch nobody should feel.
- **D4 On a thread of their own.** The first version used `ResourceLoader.load_threaded_request`. The engine runs those on its few threads for slow work, a third of the processors: one on a PC with four to six. The next islands are made on the same ones for seconds, and with a kept run on the title they are asked for first (`KeptIsland.make`), so whoever went on with a run would have started it with some 540 files unread. A second reader found it. One `Thread` with plain `load()` waits for nobody. It leaks nothing either: what leaks in Godot 4.7.2 is `load()` in a WorkerThreadPool task (found in the performance pass), and on a thread of one's own it runs in place. The thread knows names and a shelf with a lock, and nothing of the game. The sounds themselves are only touched by the game's own thread, once a frame.
- **D5 Asked for early, read at once.** `SoundData.take` reads what is missing there and then: for most sounds one file of about 7 KB. Both roads give the same object, because the loader keeps one per path, and if it is the very file being read the game waits for that one. The largest is the title's tune, 1.1 MB, wanted in the first frame. So it is the first in the queue, which begins before the shell is built, and it is the one file the first screen may wait for. To start the tune a moment late would have saved perhaps 10 ms and cost a rule about loops that begin late.
- **D6 `stream` and `takes` still answer.** A dozen test scripts and the credit checks read them. They read the file when they are asked. The player of sounds asks for one take by its number, so a step reads one of its five files and not all.
- **D7 No setting and no bar.** It takes well under a second, and nothing on the screen depends on it.

## Reference games

- **Shattered Pixel Dungeon** (`Sample.load(String[])` puts every sound of `Assets.Sounds.all` in `loadingQueue` as the game is created, and `Sample.update()` reads one a frame): borrowed, a queue that is read behind the first screen. Rejected: `Sample.play()` answers -1 for a sound that is not in yet, so an early press is silent; and one a frame, which would take over nine seconds for ours at 60 frames a second.
- **Dungeon Crawl Stone Soup** (`play_sound()` in `sound.cc`: with SDL it reads the file each time it plays and frees the one before): rejected, a read for each step is what this change avoids.
- **Brogue CE** has no sounds. **Don't Starve Together**: nothing that players can see of how it reads its sounds, so nothing is borrowed.

## Solo

One player alone, offline, is who sees the first screen. The tests of the title have no session at all, and one starts a solo run from the shell while the files are still being read. Nothing goes over the network.

## Risks

- **A branch that still adds a sound the old way.** `stream = ExtResource(...)` in the bank would still play, since the setter takes it, and would be read before the first screen again. A test reads the bank's text and says how an entry is written now.
- **A name that is wrong.** Godot no longer notices a missing file as it opens the bank. `test_sound_bank` still asks every entry for its files, and in the game a missing one is silence, not a crash.
