# The hotel's map

112 by 76 cells, one character a cell. Rows 0 to 3 and 70 to 75 are open sea (`~`). It is the coast cay's own coast, but for three things: the lagoon in the west is filled in and is the pool now, the rocky point has a road down it, and a causeway leaves its south end for a stop with nothing behind it. It was loaded in a copy of the game on 2026-12-23: the layout builds with no problem reported, no walkable cell is out of reach, 200 numbers were dressed with none bad, and nothing stands under the picture of the beached raft (`RaftBed.under`: columns 14 to 19, rows 45 to 47). Copy the rows from here; a cell that changes changes the walks in `design.md` too.

```text
     0         0         0         0         0         0         0         0         0         0         1         1
     0000000000111111111122222222223333333333444444444455555555556666666666777777777788888888889999999999000000000011
     0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901
  4  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~------------------~~~~~~~~~~~~~~~~~~~~~
  5  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~--------------------~~~~~~~~~~~~~~~~~~~~
  6  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~-----------::::::--::::::---~~~~~~~~~~~~~~~~~~~~
  7  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~------------::::::::::::::::---~~~~~~~~~~~~~~~~~~~
  8  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~-----::::::::::::::::::::::::----~~~~~~~~~~~~~~~~~~
  9  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~----::::::::g:g::::::::::g:::::-----~~~~~~~~~~~~~~~~
 10  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~---:::::::::ggg::::::::::ggg::::-----~~~~~~~~~~~~~~~
 11  ~~~~~~~~~~~~~---------~~~~~~~~~--------~~~~~~~~~~~~~~~~~~~~---::::::::::ggg::::::::::ggg::::::----~~~~~~~~~~~~~~
 12  ~~~~~~~~~~~~-----------~~~-----------------------~~~~~~~~~~---:::::::::::g::::::::::::gg:::::::----~~~~~~~~~~~~~
 13  ~~~~~~~~~~~---.......-----------......------------~~~~~~~~---.:::::::::::g:......:::::ggg:::::::----~~~~~~~~~~~~
 14  ~~~~~~~~~~---..:::::.---CCCC...P................-------~~~---.::::::...:::..----....:::::::::::::----~~~~~~~~~~~
 15  ~~~~~~~~~---..P:::::...D....jj...................-----------..::::.........------......:::::::::::----~~~~~~~~~~
 16  ~~~~~~~~---..........::::::::::::::::::::::::::.::::..------..:::...------------------..:::::::::::---~~~~~~~~~~
 17  ~~~~~~~-:::::::::::::::qfTfTfYMXXXXXXXXXXXXXXXy::::P:..----..:::...----------~~--------..:::::::::::--~~~~~~~~~~
 18  ~~~~~~~-:::===========::::::::XXXXXXXXXXXXXXXX::::::::......:::...----~~~~~~~~~~~~~~---..:::::::::::--~~~~~~~~~~
 19  ~~~~~~~-::u=ppppppppp=::::::::XXXXXXXXXXXXXXXX:::::::::..y.:::...----~~~~~~~~~~~~~~~~---...:::::::::--~~~~~~~~~~
 20  ~~~~~~--:::=ppppppppp=::::::::________________::HrHV:HrH........----~~~~~~~~~~~~~~~~~----...:ggg::::--~~~~~~~~~~
 21  ~~~~~~--:::=ppppppppp=:====:::________________::::::::::..RRRRRR----~~~~~~~~~~~~~~~~~~---...:ggg::::---~~~~~~~~~
 22  ~~~~~~--::u=ppppppppp=:====:::________________:y::::y::...RRRRRRR---~~~~~~~~~~~~~~~~~~~--...ggggg:::---~~~~~~~~~
 23  ~~~~~~--:::===========:::::::::ggg..Q==...ggg:::::::::::::RRRRRRRR---~~~~~~~~~~~~~~~~~~---..:::::::::--~~~~~~~~~
 24  ~~~~~~--:::::::::::=========================================RRRRRRR---~~~~~~~~~~~~~~~~~---..:::::::::---~~~~~~~~
 25  ~~~~~~--....ggg....=............----------gg..............R=RRRRRRRR---~~~~~~~~~~~--------..:::::::::---~~~~~~~~
 26  ~~~~~~---..........=.......---------------------..........g=RRRRRRRRR--~~~~~~~~~~----------.::::::::::--~~~~~~~~
 27  ~~~~~~~--..:wL::wL:=....------------------------------....g=RRRRRRRRR--~~~~---------...----.::::::::::--~~~~~~~~
 28  ~~~~~~~--.U::::::::=..-----------------------------------.g=RRRRRRRRR--~~~---------:g...--..:::::::::---~~~~~~~~
 29  ~~~~~~~--..::::::::=.------------------------------------..=RHrmRRRR---~~~---::---:gg......::::::::::---~~~~~~~~
 30  ~~~~~~~--P.:wL::wL:=.------------------------------------..=RRRRRRRR---~~~--::::::ggg.:...::::::::::---~~~~~~~~~
 31  ~~~~~~~---.::::::::=.k-----------------------------------..=RRRRRRRR---~~~--::::::gg...:::::::::::::---~~~~~~~~~
 32  ~~~~~~~~--.::::::::=..-----------------------------------.R=RRRRRRRR---~~~--::::::g......::::g:::::---~~~~~~~~~~
 33  ~~~~~~~~-..:wL::wL:=.k------------------------------------R=RRRRRRRR---~~~---::::::---....:::ggg:::---~~~~~~~~~~
 34  ~~~~~~~~--.::::::::=..------------------------------------R=RRRRRRRRR--~~~---:::::-------..::::gg::--~~~~~~~~~~~
 35  ~~~~~~~---U.:l:::::=.k------------------------------------R=RRRRRRRRR--~~~~---:::---------..:::ggg:--~~~~~~~~~~~
 36  ~~~~~~~--..:wL::wL:=.------------------------------------.R=RHrHRRRRR--~~~~---------------..::gggg:--~~~~~~~~~~~
 37  ~~~~~~~--..::::.:.:=.k-----------------------------------..=RRRRRRRRR--~~~~~-------------..::::::::--~~~~~~~~~~~
 38  ~~~~~~~--..::::sSn:=.------------------------------------..=RRRRRRRRR--~~~~~~~~~~~~~----..:::::::::--~~~~~~~~~~~
 39  ~~~~~~~--.......W..=.k-----------------------------------..=RRRRRRRRR--~~~~~~~~~~~~~---..::::::::::--~~~~~~~~~~~
 40  ~~~~~~~--...Ehh....=.------------------------------------..=RRRRRRRRR--~~~~~~~~~~~~---..:::g::::::---~~~~~~~~~~~
 41  ~~~~~~~--..........=.k-----------------------------------..=RRRRRRRRR--~~~~~~~~~~~~---..:ggg::::::---~~~~~~~~~~~
 42  ~~~~~~~--.1.2......=.--------------------------------------=RRRRRRRRR--~~~~~~~~~~~---..::gggg:::::--~~~~~~~~~~~~
 43  ~~~~~~~--....ggg.U..v--------------------------------------=-RRRRRPR---~~~~~~~~~~----..:::g:::::::--~~~~~~~~~~~~
 44  ~~~~~~~---3.4........--------------------------------------=--RRRRR----~~~~~~~~~~---..:::::::::::---~~~~~~~~~~~~
 45  ~~~~~~~~---........B.--------------------------------------=====RRR---~~~~~~~~~~~--..::::::::::::---~~~~~~~~~~~~
 46  ~~~~~~~~~---.......------------------------------------------A===G---~~~~~~~~~~~~--..:::::::::::---~~~~~~~~~~~~~
 47  ~~~~~~~~~~---......-------------------------------------------===---~~~~~~~~~~~~~--...:::.:::::----~~~~~~~~~~~~~
 48  ~~~~~~~~~~~---.....--------------------------------------~~~~~===--~~~~~~~~~~~~~~--.........:::---~~~~~~~~~~~~~~
 49  ~~~~~~~~~~~~---....--------------------------------------~~~~~===~~~~~~~~~~~~~~~~--...........---~~~~~~~~~~~~~~~
 50  ~~~~~~~~~~~~~--....--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~---.....--------~~~~~~~~~~~~~~~
 51  ~~~~~~~~~~~~~--------~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~---------------~~~~~~~~~~~~~~~~
 52  ~~~~~~~~~~~~~~------~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~---------~~~~~~~~~~~~~~~~~~~~~
 53  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 54  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 55  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 56  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 57  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 58  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 59  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 60  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 61  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 62  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 63  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 64  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 65  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 66  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 67  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~===t=Z=~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 68  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~=======~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 69  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~=======~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
```

## What each character is

| | Ground | What stands there |
| --- | --- | --- |
| `~` `-` | Sea, shallows | |
| `p` | Shallows | The pool: swum, never deep, and no part of the sea |
| `.` `:` | Beach, dune | |
| `g` | Scrub | The hedges, and the scrub of the monte |
| `R` | Rock | |
| `=` | **Paved ground** (new) | The walk, the rim of the pool, the stage, the road of the causeway and the stop's yard |
| `X` `M` | Bulkhead | The main building's walls: they stop a step. Its scene hangs on `M`: the lobby's back wall, and the front |
| `_` | Paved ground | The lobby: a porch 16 cells wide and three deep, in shade |
| `H` | Paved ground | A bungalow's porch, in shade. Not rock: a roof over rock is a sea cave to the tide (`TideBand.cave_cells`) |
| `r` | Paved ground | The same, with a curtain cord (rope, 1) |
| `m` | Paved ground | The same, with the bungalow's mirror (1) |
| `V` | Dune | The sign about the door |
| `T` `q` `f` | Dune | The ranchón's roof; its scene hangs on `q`: the back posts, the buffet, the table, the roof and the bulb; `f` has a grapefruit (`toronja`, 1, back each dawn), drawn 6 px west of its cell's middle, clear of the roof's front post |
| `Y` | Dune | The buffet's sign |
| `S` `s` `n` | Beach | The tool shed's roof; its scene hangs on `s`; `n` has the nails (4) |
| `U` | Beach | A thatched umbrella, open: a cell of shade |
| `w` | Beach | A beach umbrella folded round its pole (driftwood, 1): no shade |
| `L` | Beach | A lounge chair with a towel on it |
| `u` | Dune | An air mattress (inner tube, 1) |
| `k` | Shallows | A pedal boat, numbers 1 to 6 |
| `v` | Beach | The pedal boats' board, drawn 8 px east of its cell's middle, clear of whoever stops at the end of the road |
| `B` | Beach | The raft's place: number 7 |
| `W` | Beach | The workbench, at the shed's door |
| `D` | Beach | The tap behind the main building |
| `C` | Dune | The clothesline: one picture, hung on (24,14) |
| `j` | Beach | A detergent jug (plastic jug, 1) |
| `h` | Beach | Swept leaves (dry grass, 1) |
| `l` `y` | Beach, dune | The lighter (1); aloe (1) |
| `E` | Beach | "The sea closes at six" |
| `Q` | Paved ground | The lobby's program |
| `P` | Beach, dune or rock | One of the five palms, two coconuts each. Each stands where its crown hides nothing that is read, taken or watched: (31,14) and (51,17) are behind the roofs, and (66,43) is on the rock behind the booth. The glyph's own ground is beach, as on every island: in the dune the game keeps the dune whole, and on the rock it leaves a small bed of sand |
| `G` | **Paved ground** | The guard's booth: the paving's kerb and the stones in the water are its foot |
| `A` | Shallows | The arch over the road, a scene that carries its own words (`carries_words`): no board is drawn, and it is read on this cell, at its left post |
| `t` `Z` | Paved ground | The stop of Ruta 90, hung on `t`; its sign, `Z`, is the signpost in that same picture (`carries_words`): no board is drawn, and it is read on (63,67), in front of the bench |
| `1` to `4` | Beach | Where the party lands, the same four cells as on the coast cay |

Places by name (`poi_cells`): the clothesline `tendedera` (21,15), the loudspeaker `altavoz` (22,20), the arrow post `flecha` (18,40), the raft's mooring `amarre` (17,44). Zenaida stands on (20,15), the free dry cell beside `tendedera` that her rule finds: west of the tap, and clear of the ranchón's roof, which would hide the sheet she folds. Ramón's cove starts at (57,28), as on the coast cay. Shade falls under `_`, `H`, `r`, `m`, `S`, `s`, `n`, `U`, `T`, `q` and `f`; of those only `H`, `r` and `m` are buildings (`metadata/shelter_glyphs`). There is always a fork ahead of island 2, so the arrow post always stands: at `flecha`, on the sand beside the road. By its own rule it would stand at (18,42), where the thatched umbrella has half its board; on (18,40) nothing covers it and it covers nobody who stops at the end of the road. Nothing stands on `amarre`: a named cell is one the raft's picture keeps off (`RaftBed.drop`), so the raft lies on rows 45 to 47, and not one row higher, over the umbrella's foot and under Cuco's chair. Cuco sits at (16,43), beside the thatched umbrella and drawn 9 px west of his cell's middle, so that the thatch leaves him his hat: 3.6 tiles from the raft, so within his 4, and out of reach of a press at (18,45). At the stop the guard stands at (62,68), and whoever is walked out at (62,69), (63,69), (64,69) and (65,69), in the order of their peer ids.

## The guard's road

(63,45), (59,45), (59,24), (19,24), (19,42): 84 cells and 83 steps, all of them paved, from his booth to the pedal boats.
