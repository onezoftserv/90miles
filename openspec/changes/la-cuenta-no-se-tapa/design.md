## Context

`RunHud.refresh_weather` picks one text for the weather window. The name of the current weather came first (art-mood-pass), then the squall's forecast, the hurricane's countdown (el-ciclon), the last tide's (las-noventa-millas), the norte and the wind. Each was added behind the ones before it, and nobody asked what happens when two are true.

## Reference games

- **Brogue CE**: borrowed. `printMonsterInfo` (`IO.c`) gives every status with a time its own bar in the side bar, so none covers another. The window here has room for one, so the order must do that work.
- **DCSS**: rejected. `_print_status_lights` (`output.cc`) prints as many lights as fit and drops the rest, in the order of the list and not by what is urgent.
- **Shattered Pixel Dungeon**: borrowed. `BuffIndicator` writes the turns left on the icon itself (`iconTextDisplay`): the number is the news, not the name.
- **Don't Starve Together** (wiki: Seasonal Bosses, Weather): rejected as it is. It gives no sign at all, only sounds and lines that come closer together. Here the line is said once, so the sign has to stay.

## Decisions

1. **Order and not a second window.** Two windows would need room the top band does not have on a phone.
2. **The hurricane before the tide.** They are never on the same island today; the order only says which would win.
3. **A tide with nothing left to count goes back behind the weather's name.** "Se fue el banco" is a last word, not a clock.
4. **"Viene agua" waits too.** The squall's forecast is also said by the player and heard as thunder.
