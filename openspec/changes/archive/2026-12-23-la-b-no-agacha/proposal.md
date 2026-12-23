## Why

On a gamepad B is both "back" and crouch. With "Agacharse y correr con un toque" on, the B that closed the map or the menu also ducked the player, who then crept along at half the pace with nothing on the screen to say why. With the option off they only dipped for as long as the button was down. The notes, the lists and the people's windows already took that press for themselves (`el-mando-a-la-mano`); the run menu and its pages did not.

## What Changes

- The run menu takes the press that closes it, and so does a page opened straight from play.

## Capabilities

### Modified Capabilities
- `player-movement`: the press that closes the menu begins nothing.

## Impact

`player_input.gd` (one function), `pause_menu.gd` (one line). Each peer's own input only; nothing on the wire.
