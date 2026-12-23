# se-ve-que-abre

## Why

To open the game a phone has to make its thousand scripts ready: work for the processor, about six seconds on this repository's test machine. By our estimate that is 15 seconds on a phone of the kind most people buy, and half a minute on an older cheap one. All that time the phone shows our raft and nothing moves, and a player takes that for a game that hangs.

## What Changes

On a phone alone:

- **A small scene comes first.** It shows the raft where the phone's own start had it, and under it a smaller raft that sails nine marks, one every ten miles, with a line of text. The game is made ready meanwhile on another thread, and then takes its place.
- It remembers how long the way was the last time, so the small raft arrives with the game.

- The services that are always there no longer bring the whole game with them. Two things did: the network's table asked the HUD's texts for one short function, and the weathers were read as the program began. The function lives in `Habla` now, and the sky is made when somebody first asks for it.

On a computer the whole game is still made ready before the first scene, in the order it always was.

## Impact

- Specs: `phone-play`.
- The first picture came after 11 seconds in the editor's build on the test machine and comes after 1. The game itself is ready when it was, or half a second later.
- **Windows opens, looks and plays the same.** Its first scene is the game, as before.
