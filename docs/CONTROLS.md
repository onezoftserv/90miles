# Controls

Every named input action and its default binding, read from the `[input]` section of `game/project.godot`. Keys are bound by physical position, so a non-US layout keeps the same places (the HUD prints the key your layout shows there). Gamepad names here are Xbox names. The game names each button as the gamepad in use prints it (Xbox, PlayStation or Nintendo; `InputLabels.pad`), or as the player picks in "Cambiar teclas" (`el-mando-a-la-mano`).

**Changing them (`las-teclas-tuyas`).** "Controles", then "Cambiar teclas" (title or run menu): press an action's key or gamepad button, then the new one. An input another action uses is swapped with it. The choice is kept in this install's settings file (sections `[keys]` and `[pad]`, codes `k<key>`, `b<button>`, `a<trigger>`) and is never sent to anyone. The walking stick, the D-pad, Start, Esc, Enter, F11 and the slot keys stay as they are.

No key, mouse button or gamepad button is bound to two of these actions (`test_input_map_hud.gd`). Godot's built-in `ui_*` focus actions are not listed: menus use them, and they share Enter, Esc, the arrows, the D-pad and A/B with these by design. The engine gives `ui_accept` and `ui_cancel` no gamepad button, so `project.godot` repeats them with A and B added (`el-mando-entero`).

| Action | What it does | Keyboard / mouse | Gamepad |
| --- | --- | --- | --- |
| `move_up` | Walk north | W | Left stick up |
| `move_down` | Walk south | S | Left stick down |
| `move_left` | Walk west | A | Left stick left |
| `move_right` | Walk east | D | Left stick right |
| `run` | Run while held | Shift | LB (button 9) |
| `crouch` | Crouch while held; dive in deep water | Ctrl or C | B (button 1) or LT (left trigger) |
| `interact` | Use what the prompt names; choose in the crafting list | E | A (button 0) |
| `use_item` | Use the selected item (hold for its time) | F | X (button 2) |
| `give_item` | Hand one unit of the selected item to the teammate within 1 tile (hold 0.4 s, `coop-hands`); with nobody that near, throw one unit to a teammate up to 6 tiles off in the way you look (`ahi-te-va`); with nobody there either, set the whole stack down (`suelta-algo`); on a crossing, throw it over the side (`bota-algo`) | G | Y (button 3) |
| `attack` | Swing what you hold at the nearest creature in reach; a bare hand without a weapon (la-pelea) | Space | RT (right trigger) |
| `item_card` | Show the selected item's card while held; a tap keeps it open until the next press, another action, a step or two away or a danger (`la-primera-pagina`) | V | LS, the left stick pressed (button 7) |
| `rest` | Lie down to rest or sleep | R | RS, the right stick pressed (button 8) |
| `map` | The run menu straight on the map; again to go on, as Esc and a gamepad's B do | M | Back (button 4) |
| `slot_1` ... `slot_9` | Select screen slots 1 to 9 | 1 ... 9 (number row) | none |
| `slot_10` | Select screen slot 10 | 0 | none |
| `slot_11` | Select screen slot 11 | - (minus) | none |
| `slot_12` | Select screen slot 12 | = (equal) | none |
| `slot_next` | Next slot that holds something (while the crafting list is open the mouse wheel moves its row down instead; D-pad right still moves the slot) | Mouse wheel down | D-pad right (button 14) |
| `slot_prev` | Previous slot that holds something (while the crafting list is open the mouse wheel moves its row up instead; D-pad left still moves the slot) | Mouse wheel up | D-pad left (button 13) |
| `list_up` | Crafting list: row up | Arrow up | D-pad up (button 11) |
| `list_down` | Crafting list: row down | Arrow down | D-pad down (button 12) |
| `list_left`, `list_right` | The night sky's window: the star to the left or right | Arrow left, arrow right | D-pad left and right, through `slot_prev` and `slot_next` |
| `quick_chat` | A quick press points at the spot under the mouse (gamepad: the thing nearest where the walk stick leans) for the whole party; held, the quick-chat wheel (co-op only) | Q | RB (button 10) |
| `toggle_fullscreen` | Fullscreen on or off | F11 or Alt+Enter | none |
| `pause` | Close the crafting list or any other window of the run (a gamepad's B does too); else open or close the run menu (Seguir, Libreta, Mapa, Invitar for a host, Ajustes, Controles, Guardar y salir alone or hosting, Abandonar viaje, which a guest reads as Salir de la partida; "Libreta" is the libreta so far and the route, and up and down scroll its lines), which freezes the run in solo only (run-menu) | Esc | Start (button 6) |

Slots 1 to 12 have no gamepad default: D-pad left and right cycle through every slot that holds an item, and the two slots a worn military belt adds (13 and 14) have no number key, so the wheel, the D-pad and a click reach them. A left click on a slot selects it.

"Comodidad", in Ajustes, has two choices for whoever would not hold keys down (`sin-apretar`):

- **"Un toque en vez de mantener la tecla"**: one press of `interact` goes on by itself while there is work (a hold that fills, a raft's stage, a paddle, the line, a drag, a heavy find) until the next press, a walk away or the end of the work; the prompt says "[E] Soltar" meanwhile. When the work ends by itself, a press in the next 0.3 s begins nothing: it was on its way to let go (`suelta-al-caer`). Ending your own wait on the ground is always a real hold. `use_item`, `give_item`, `item_card` and `quick_chat` take one press too; two quick presses of `quick_chat` point; the phrase a stick pointed at stays picked for 1.5 s after the stick springs back.
- **"Agacharse y correr con un toque"**: `crouch` and `run` turn on and off. A run also ends when the player stops, a dive when the air does.

A text field (the name, the host's address) is written with a gamepad through letters on the screen (`letras-con-el-mando`): A on the field opens them, the D-pad and A write, X deletes, Y leaves a space, Start is done and B goes back.
