# ¿Y la balsa?: every line

Spanish first; the English keeps the joke, not the words. What the three of them say aloud goes by the HUD's call windows (`CoopSession.show_call`), which stay on screen and point at a speaker who is out of it, and holds at most 80 characters. A libreta line holds 125, a line of the ending 160, one of Ramón's 90; in the seller's panel his words take three rows of 47 (large letters) and a choice two; the goal row 40; a prompt wraps at about 28. The limits count the line with its longest `%s` or `%d` in it. The clerk is an official: usted, and whole words. The seller and his customer say tú, to one player.

**first** is what a player reads who never met that person; **again** is for whoever did, by each player's own profile.

Hours are the game's (30 s each) and round up: the wait starts at 8 h, a working day.

Their names, where one is shown: El funcionario / The clerk; El vendedor / The seller; El cliente / The customer.

## 1. `retenida`: the clerk, with a chain, a paper seal and three folding windows

| | When | Español | English |
| --- | --- | --- | --- |
| first | He calls out | ¡Un momento! ¡Ese medio flotante no puede salir! | One moment! That flotation device may not leave! |
| again | He calls out | ¡Un momento! ¿Usted otra vez, y con otro medio flotante? | One moment! You again, with yet another flotation device? |
| held | He puts the chain on | Queda retenido para su propia protección. La de él, no la de usted. | It is being held for protection. Its protection, not yours. |
| terms | Right after | Son tres cuños. Con el tercero me quedo con %s, de evidencia. | Three stamps. With the third one, I keep %s as evidence. |
| waiting | Right after, under his umbrella | O espere a que cumpla mis ocho horas. Hay sombra. El agua está solicitada. | Or wait out my eight hours. There is shade. The water has been requested. |
| wrong window | At a window whose turn has not come | Para este cuño falta el de la ventanilla %s. Vaya, que yo lo alcanzo. | This one needs the stamp from window %s first. Go on, I will catch up. |
| stamp 1 | | Primer cuño. La %s abre cuando cierre esta. Y en esa también estoy yo. | First stamp. Window %s opens when this one closes. That one is also me. |
| stamp 2 | | Segundo cuño. Falta la %s. Si ve a alguien corriendo, soy yo. | Second stamp. Window %s is left. If you see someone running, it is me. |
| stamp 3 | | Tercer cuño. Usted ya puede irse. Yo ya puedo almorzar. | Third stamp. You are free to go. And I am free to have lunch. |
| nobody there | He reaches a window and nobody waits | ¿El próximo? Nadie. Así da gusto trabajar. | Next? Nobody. Now this is what I call a good day at work. |
| cutting | The first noise of the cut | ¡Oiga! ¡Eso es propiedad del Estado! ¡La cadena, digo! | Hey! That is State property! The chain, I mean! |
| cut | The chain gives | Muy bien. ¿Y ahora con qué voy a retener la próxima? | Very well. And what am I supposed to hold the next one with? |
| hours | His eight hours are up | Ya cumplí mis ocho horas. La cadena me la llevo, que la firmé yo. | My eight hours are up. The chain comes with me: I signed for it. |

The windows' numbers, for `%s`: uno, dos, tres / one, two, three.

What he keeps, for `%s`:

| Fitting | Español | English |
| --- | --- | --- |
| `raft_vela` | la vela | the sail |
| `raft_cajon` | el cajón | the locker |
| `raft_fogon` | el fogón | the stove |
| `raft_farol` | el farol | the lamp |
| `raft_toldo` | el toldo | the awning |
| `raft_defensas` | las defensas | the fenders |
| `raft_fuera_borda` | el motor | the outboard |
| `raft_tanque` | el tanque | the float drum |
| none of these | dos palos | two planks |

## 2. `venta`: the man who sells it, and his customer

| | When | Español | English |
| --- | --- | --- | --- |
| first | To the customer, by the raft | ¡Mira qué balsa! ¡Importada! Llegó hoy mismo, por mar. | Look at this raft! It's imported! Came in by sea, just today. |
| again | To the customer | ¡Mira qué balsa! Mejor que la del otro día, que era del mismo dueño. | Look at this raft! Better than the other day's. Same owner, too. |
| customer | Right after | ¿Y flota? | Does it float? |
| guarantee | Right after | Hasta ahora, sí. Te doy garantía hasta la orilla. | So far, yes. It's guaranteed as far as the shoreline. |
| panel | The words over the choices | ¿Tuya? Mejor, ya la conoces. Son %s, o cosas que lo valgan. El coco es la única moneda que no baja. Bueno, de la mata sí. | Yours? Good, you know it already. That's %s, or the same in goods. Coconuts never drop in value. Only off the tree. |
| panel, part paid | The same, once he has been given something | Todavía me debes %s. Sigue, que vas bien. | You still owe me %s. Keep going, you're doing fine. |
| panel, parking | The same, once he was answered right | Es tuya, no hay duda. Entonces me debes el parqueo: %s. | It's yours, no doubt about it. So you owe me for the parking: %s. |
| row 1 | | Darle: %s x%d | Give him: %s x%d |
| row 1, too much | It is worth more than is owed | Darle: %s x%d (no da vuelto) | Give him: %s x%d (he has no change) |
| row 1, dimmed | Nothing in hand he would take | Ponte en la mano algo que valga | Hold something he'd take as payment |
| row 1, dimmed | Seawater in hand | ¿Agua de mar? De eso tengo la playa entera. | Seawater? I've got a whole beach of it. |
| row 2 | While a question is left | Probarle que es tuya (si fallas, sube el precio) | Prove it's yours (get it wrong and the price goes up) |
| row 2, dimmed | He is asking somebody else | Le 'tá preguntando a otro | He's busy asking somebody else |
| question `golpe` | | A ver: si es tuya, ¿con qué chocó la última vez? | All right: if it's yours, what did it run into last? |
| question `cuantos` | | A ver: si es tuya, ¿cuántas veces chocó viniendo pa'cá? | All right: if it's yours, how many times did it run into something on the way? |
| wrong, first | | Frío. Al que no la conoce se la vendo más cara: %s. | Cold. A stranger pays the stranger's price: %s. |
| wrong, second | | Frío otra vez. ¿Seguro que es tuya? Ahora son %s. | Cold again. Are you sure it's yours? Now it's %s. |
| too slow | 20 s with no answer | Si hay que pensarlo tanto, no es tuya. Ahora son %s. | If it takes that much thinking, it isn't yours. Now it's %s. |
| waiting | A player closes his panel for the first time with the raft still his | Piénsalo, que aquí hay sombra. El agua va aparte. | Think it over, there's shade right here. Water is extra. |
| mended | A mend or a fitting done while he sells it | ¡Eso, arréglala! Así se vende mejor. | That's it, fix it up! It'll sell better that way. |
| paid | | Vendida. Ahora sí es tuya. | Sold. Now it's really yours. |
| even | Answered right when he had already been given the parking | Es tuya, no hay duda. Con lo que me diste, el parqueo 'tá pago. | It's yours, no doubt about it. What you gave me covers the parking. |
| parking paid | | Parqueo pago. Vuelve cuando quieras, que aquí hay sombra. | Parking paid. Come back any time, there's plenty of shade. |
| customer, sold | Right after either | ¡Oye, que yo la vi primero! | Hey, I saw it first! |
| untied | Somebody untied it while he asked | ¡Óyeme! Bueno, esa ya la tenía vendida dos veces. | Hey! Oh well, I'd already sold that one twice. |
| hours | His eight hours are up | Ocho horas y nadie compra. Llévatela, que me espanta la clientela. | Eight hours and no buyers. Take it, it's scaring off the customers. |
| hours, part paid | The same, when he was given something | Ocho horas y nadie acabó de pagarla. Llévatela, y gracias por el adelanto. | Eight hours and nobody finished paying. Take it, and thanks for the deposit. |
| customer, hours | Right after either | Yo lo voy a pensar. Es que vivo en el monte. | Let me think about it. I do live up in the hills. |

What is owed, for `%s`, counted in coconuts by the trade value of one, to the half:

| Coconuts | Español | English |
| --- | --- | --- |
| 0.5 | medio coco | half a coconut |
| 1 | un coco | one coconut |
| 1.5 | un coco y medio | a coconut and a half |
| 2 and more | %d cocos | %d coconuts |
| 2.5 and more | %d cocos y medio | %d and a half coconuts |

After a wrong answer that line stays as the panel's words until something else is said.

The answers to `golpe`:

| Cause | Español | English |
| --- | --- | --- |
| `piedra` | Con una piedra | A rock |
| `palo` | Con un palo a la deriva | A drifting log |
| `tiburon` | Con un tiburón | A shark |
| `tromba` | Con una tromba | A waterspout |
| `cachalote` | Con un cachalote | A sperm whale |

The answers to `cuantos`: the number, and "Ninguna" / "None" for 0.

## 3. The raft's own prompt, the goal row and the notices

| | Español | English |
| --- | --- | --- |
| prompt, clerk | Retenida: %d de 3 cuños. Cierra en %d h. | Held: %d of 3 stamps. The office closes in %d h. |
| prompt, chain, no tool | La cadena se corta con machete o alicate. | A machete or pliers will cut the chain. |
| prompt, chain, tool in hand | Cortar la cadena (se rompe la herramienta) | Cut the chain (it breaks the tool) |
| prompt, seller | En venta. Se cansa en %d h. | For sale. He gives up in %d h. |
| prompt, while he asks somebody else | Zafarla mientras pregunta (queda floja) | Untie it while he asks (weakens the lashings) |
| prompt, another way off is laid here | Las otras salidas 'tán en la libreta. | The other ways off are in the libreta. |
| goal row, clerk | Retenida: %d/3 cuños, cierra en %d h | Held: %d/3 stamps, office closes in %d h |
| goal row, seller | En venta: se cansa en %d h | For sale: he gives up in %d h |
| notice, press on the raft, clerk | 'Tá retenida: tres cuños, un alicate o paciencia. | It's being held: three stamps, a pair of pliers, or patience. |
| notice, press on the raft, seller | La 'tán vendiendo: págala, reclámala o espera. | It's up for sale: buy it, prove it's yours, or wait. |
| prompt at a window | Pedir el cuño en la %s | Ask for the stamp at window %s |
| prompt at the last window, its turn come | Pedir el último cuño (se queda con %s) | Ask for the last stamp (he keeps %s) |
| prompt at the seller | Hablar de la balsa | Talk about the raft |
| rest, hint in the shade | [%s] Esperar por la balsa | [%s] Wait for the raft |
| rest, hint out of it, near the raft | Pa' esperar por la balsa, [%s] bajo la sombrilla | To wait for the raft, [%s] under the umbrella |
| rest, title with the eyes closed | Esperando a que suelten la balsa… | Waiting for them to let the raft go… |
| rest, the wait's end | Ya soltaron la balsa. ¡Arriba! | They've let the raft go. On your feet! |

## 4. The libreta

| | Español | English |
| --- | --- | --- |
| `retenida:cunos` | Me retuvieron la balsa y la solté con tres cuños. Tres ventanillas y un solo funcionario: corrió más él que yo. | They held my raft, and three stamps got it out. Three windows, one clerk: he did more running than I did. |
| `retenida:cadena` | Le corté la cadena al funcionario. El sello de papel se lo respeté: ese no molestaba a nadie. | I cut the clerk's chain. The paper seal I left alone: it wasn't bothering anybody. |
| `retenida:hora` | El funcionario cumplió sus ocho horas y se fue. Nunca me había alegrao tanto de un horario de oficina. | The clerk put in his eight hours and left. I've never been so grateful for office hours. |
| `retenida:dejada` | Dejé la balsa retenida y salí en otra cosa. Más protegida que ahí no va a estar nunca. | I left the raft in the clerk's custody and found another way off. It'll never be better protected. |
| `venta:pago` | Compré mi propia balsa, de segunda mano. El dueño anterior la tenía bien cuidada. | I bought my own raft, secondhand. The previous owner had taken good care of it. |
| `venta:parqueo` | Demostré que la balsa era mía, y me cobraron el parqueo. En una playa. Con una sola balsa. | I proved the raft was mine, and got charged for parking. On a beach. With one raft on it. |
| `venta:soltada` | Mientras uno le contestaba al vendedor, el otro zafó la balsa. Lo que se ha perdido el teatro. | While one of us answered the seller, another untied the raft. The theater has no idea what it's missing. |
| `venta:hora` | Un hombre se pasó ocho horas vendiendo mi balsa y nadie la quiso. Me ofendí un poco. | A man spent eight hours trying to sell my raft, and nobody wanted it. I took that a little personally. |
| `venta:dejada` | Dejé la balsa en venta y salí en otra cosa. Si la compran, que me escriban. | I left the raft up for sale and found another way off. If it sells, I hope somebody writes. |

## 5. The last page

| | Español | English |
| --- | --- | --- |
| `retenida:cunos` | Allá preguntaron por los papeles de la balsa. Era la única que los tenía. | Over there they asked for the raft's papers. It was the only one who had any. |
| `retenida:cadena` | La cadena cortada sigue en el inventario. Todos los diciembres la cuentan como dos. | The cut chain is still in the inventory. Every December they count it as two. |
| `retenida:hora` | El funcionario sigue cumpliendo sus ocho horas. Ahora protege la cadena. | The clerk still puts in his eight hours. Now he protects the chain. |
| `retenida:dejada` | El expediente de la balsa sigue abierto. El funcionario se citó a sí mismo pa'l jueves, y no se presentó. | The raft's file is still open. The clerk gave himself an appointment for Thursday, and didn't show up. |
| `venta:pago` | La garantía era hasta la orilla. Y hasta la orilla llegó. | It was guaranteed as far as the shoreline. And that's as far as it had to go. |
| `venta:parqueo` | El recibo del parqueo también cruzó. Allá lo miraron y dijeron: qué barato. | The parking receipt made it across too. People over there looked at it and said: what a bargain. |
| `venta:soltada` | El vendedor la sigue vendiendo. Dice que la balsa viene en camino. | The seller is still selling it. He says the raft is on its way. |
| `venta:hora` | El que la vendía jura que no la quería nadie ni regalá. Y mira tú. | The seller swears he couldn't even give that raft away. And look at it now. |
| `venta:dejada` | La balsa sigue en venta. El cliente todavía lo 'tá pensando. | The raft is still for sale. The customer is still thinking it over. |

## 6. Ramón's news

| When | Español | English |
| --- | --- | --- |
| `retenida:cunos` | ¿Con tres cuños? Entonces esa balsa 'tá más legal que mi bote. | Three stamps? Then that raft is more legal than my boat. |
| `retenida:cadena` | Me contaron lo de la cadena. Si te sobró un pedazo, a mi ancla le hace falta. | I heard about the chain. If you've got a piece left over, my anchor could use it. |
| `venta:pago` | ¿Pagaste por tu propia balsa? Baja la voz, que si se enteran me cobran mi bote. | You paid for your own raft? Keep it down, or they'll charge me for my boat. |
