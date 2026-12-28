## Why

Found on a whole run of three, with large letters, looking for words over words (seed 9852, island 2): a friend stood where the picture has this player's meters, drank and handed over a knife, and "+9 Thirst", "+1 Knife", "-1 Knife" and "+10 Energy" were written over one another on top of the rows of Health, Thirst and Hunger. Nobody could read either, and "+9 Thirst" over one's own thirst says that one has drunk.

About a sixth of the picture is under a window of the HUD, so it happens to whoever plays with friends and does not stay glued to them. A line with no free place stays over its body (`las-letras-en-su-sitio`), which is right for the player whose HUD it is and wrong for a friend, who cannot even be seen there.

## What Changes

- What changed for a friend is not written when there is no free place for it over, under or beside them on this player's picture. The friend reads it on their own.
- What changed for the player whose HUD it is stays as it was: written over them, with room or without.
- The tool that looks for words over words (`tests/manual/words_watch.gd`) gives what rises over a body, and a bubble that something covers, the time of the run and not that of the film: both stayed up there for up to nine times as long as in play.
- The checks played by hand with two programs pass again on today's game (`las-pruebas-de-a-mano`).

## Capabilities

### Modified Capabilities

- `survival-meters`: "Change floats over the body".

## Impact

`game/scenes/ui/change_floats.gd`, `game/scenes/ui/run_hud.gd`; helpers and checks under `game/tests/`. Drawing only: nothing is sent, and no number of the game moves.
