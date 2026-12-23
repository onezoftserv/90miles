## Reference games

`reference/` is not cloned where this was written, so Shattered Pixel Dungeon, Brogue CE and DCSS were not read for it, and no page of Don't Starve Together's wiki was opened. It stands on `sin-gasolina`, whose design says what was borrowed for being set ashore again. Nothing more is borrowed.

## Decisions

- **Water and food, not a softer capture.** Letting the player keep the raft would make a capture cost nothing on the island where the raft is all there is. What killed them was thirst, so thirst is what changes.
- **The friend's numbers.** `sin_gasolina_tuning.tres` already says what the station gives: thirst to 70, hunger to 50, two milordos and a compote. Both captures read the same file, so they cannot drift apart. It is "at least": nobody loses by it.
- **No rest.** Energy raised to 50 as well won 6 of the 13 runs below instead of 5, and as many got off the bar. It buys nothing the breather does not give, so the captive comes back tired.
- **Only Rodríguez goes by the station.** The Americans' scene feeds its captives aboard already (+30 and +30) and Rodríguez hands them straight back. A party let go on the next cay (a good plea, Caridad's letter) was never taken there.
- **Not when set down on the same beach.** The second capture on one visit happens where it happens. Feeding it would make the soldier a way to drink.
- **One jabita an island.** `SinGasolina` keeps who has had theirs; a party sent back counts, so a friend rowed away later on that island gets none.
- **Given before the travel.** A run left on that beach goes on from the bag the party landed with, so the jabita has to be in it. What does not fit is laid at the player's feet on the island they are sent to, not on the one that is going away.

## Measured

The careful bot alone (`--policies=attentive --party=1 --sight=11`), a Músico who builds at the old 0.8 because he is the one who gets caught there: the 13 seeds of 1 to 40 in which he was caught on the first sandbar.

| | got off the sandbar | landed |
|---|---|---|
| as it was | 0 | 0 |
| water, food and the jabita | 8 | 5 |
| and energy to 50 | 8 | 6 |

The same bot lands about 27 of 40 when nobody catches him early. So being caught on the first sandbar costs about half of the chances, and no longer all of them. Four of the five who still die there were caught a second time.

## Limits

- Bots only. Whether it feels fair to a person is not known.
