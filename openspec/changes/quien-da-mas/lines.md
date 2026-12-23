# Quién da más: every line

Spanish first; the English keeps the joke, not the words. People talk in the talk panel (90 characters a line) to one player: tú, but Caridad, who says usted and whole words, and Gary, who speaks tourist. A choice takes two rows of 47; the page two rows of 56; the libreta 125; a line of the ending 160. The limits count the line with its longest `%s` in it. The things' names are those of `felo-y-el-tareco`; people's and islands' names are the game's.

## 1. Felo says who ordered it

Two lines between the three of his business and the two of the offer, in the first talk, only when somebody did: who, and then what it is worth.

| Id | Español | English |
| --- | --- | --- |
| `el_loco` | Esto lo pidió El Loco, el del cayo de piedra, por radio. Contesté yo, que no tengo radio. | El Loco, on the rocky cay, ordered this by radio. I took the call. I don't own a radio. |
| `mirta` | Esto lo encargó Mirta, la del arrecife. Lleva tres negocios míos esperando. | Mirta, on the reef, ordered this. She's been waiting through three of my businesses. |
| `tito` | Esto lo encargó Tito, el del último arrecife. Dice que ya lo vendió. | Tito, on the last reef, ordered this. He says he's already sold it. |
| `caridad` | Esto lo pidió Caridad, la del faro, pa'l aula. Alumnos no tiene, pero el aula 'tá lista. | Caridad, at the lighthouse, ordered this for her classroom. It's ready. No students yet. |
| `turista` | Esto lo apartó un turista y se fue a ver el manglar un ratico. De eso hace once días. | A tourist put this on hold and went to see the mangroves. That was eleven days ago. |
| after any of them | Y el que encarga paga más que nadie. Yo nunca he durao lo suficiente pa' cobrarlo. | And whoever orders pays best. I've never stayed in business long enough to collect. |

## 2. The page on the island before

On the notice row, after the fork's line and its other pages.

| When | Español | English |
| --- | --- | --- |
| the thing lies on this island, and the fork ahead offers the island of whoever ordered it (person, island, thing) | %s 'tá en %s, esperando %s, y paga bien. | %s is on %s, waiting for %s, and pays well. |

## 3. What each one says

`pide` is the last word of a talk while the thing is far and in nobody's hands: each of them says it once a run to each player. `cerca` is the last word of every talk while it is almost there: within 10 tiles, away from the raft, and still too far or in somebody's hands. `oferta` and `encargo` are the last word while it lies near, in nobody's hands: the first from whoever would take it, the second from the one who ordered it. Both open two choices; the second is "Ni loco" / "Not a chance", as Ramón's. The `no` line is also what they say when the choice arrives and somebody has the thing in their hands.

### El Loco

| State | Español | English |
| --- | --- | --- |
| `pide` | ¡Shh! El radio dice que en la playa hay un tareco con dueño nuevo: yo. Arrímalo. | Shh! The radio says that old thing on the beach has a new owner: me. Bring it over. |
| `pide`, he ordered it | ¡Shh! 'Tán dando lo mío: llegó mi encargo. Yo no bajo a la playa, que pierdo la señal. | Shh! It's on the air: my order's in. I can't go down to the beach, I'd lose the signal. |
| `cerca` | Ahí se pierde la señal. Arrímalo un poco más y suéltalo. | You lose the signal there. Bring it a little closer and let go. |
| `oferta` | Te doy un ron y la antena de repuesto. Parece una soga porque es una soga. | I'll give you rum and my spare antenna. It looks like a rope because it is a rope. |
| choice | Dárselo: 1 ron y 1 soga | Give it to him: 1 rum and 1 rope |
| `encargo` | Un ron, una bengala y la antena de repuesto. Es una soga, pero coge hasta Miami. | Rum, a flare and my spare antenna. It's a rope, but it picks up Miami. |
| choice, he ordered it | Dárselo: 1 ron, 1 soga y 1 bengala | Give it to him: 1 rum, 1 rope and 1 flare |
| yes | Hecho. ¡Shh! ...Acaba de llegar y ya 'tá transmitiendo. | Done. Shh! ...It just got here and it's already on the air. |
| no | Te entiendo. Yo tampoco vendo el radio, y eso que no tiene pilas. | I get it. I wouldn't sell the radio either, and it has no batteries. |
| it is gone by then | Aquí no hay na'. ¿Ves? Y después el que oye cosas soy yo. | There's nothing here. See? And they say I'm the one who hears things. |

### Mirta

| State | Español | English |
| --- | --- | --- |
| `pide` | ¿Eso que dejaste en la playa se cambia? Arrímalo pa'cá, que yo de lejos no cambio. | Is that thing on the beach up for a swap? Bring it here. I don't swap from afar. |
| `pide`, she ordered it | Eso que dejaste en la playa es mi encargo. Felo dijo «ya casi» hace tres negocios. Tráelo. | That's my order on the beach. Felo said "almost there" three businesses ago. Bring it. |
| `cerca` | Un poquito más pa'cá, y suéltalo. Yo no muerdo. Eso tampoco, espero. | A little closer, and put it down. I don't bite. Neither does that thing, I hope. |
| `oferta` | Te lo cambio por comida caliente pa' to' el que ande por aquí, y dos pescaos salaos. | For that, hot food for everybody standing here, and two salted fish on top. |
| choice | Dárselo: comida caliente y 2 pescaos salaos | Give it to her: hot food and 2 salted fish |
| `encargo` | Comida caliente pa' to's, dos pescaos salaos y mi neopreno. Lo que se encarga, se paga. | Hot food for everybody, two salted fish and my wetsuit scrap. You order it, you pay. |
| choice, she ordered it | Dárselo: comida caliente, 2 pescaos salaos y 1 neopreno | Give it to her: hot food, 2 salted fish and 1 wetsuit scrap |
| yes | Trato hecho. Y pa' qué lo quiero, eso no te lo cambio por na'. | Done deal. And what I want it for, that I won't swap for anything. |
| no | Tú sabrás. Pero eso no se come ni se sala, y yo ya lo miré por to' los laos. | You know best. But you can't eat it and you can't salt it. I've looked it over. |
| it is gone by then | ¿Y dónde 'tá? Se lo llevó la marea, seguro. Yo también le echo la culpa a ella. | So where is it? The tide took it, I'm sure. I blame the tide for everything too. |

### Tito

| State | Español | English |
| --- | --- | --- |
| `pide` | Eso que dejaste en la playa lo vendo yo en diez minutos. Tráelo y te lo demuestro. | That thing on the beach, I could sell it in ten minutes. Bring it and I'll prove it. |
| `pide`, he ordered it | ¡Epa! ¿Eso es lo mío? Tráelo pa'cá, que ya tengo el pregón y me falta el artículo. | Whoa! Is that mine? Bring it over. I've got the pitch, I'm just missing the goods. |
| `cerca` | ¡Casi, campeón! Dos pasitos más, y suéltalo aquí al lao mío. | Almost, champ! Two more steps, and put it down right here by me. |
| `oferta` | Ocho clavos y un buchito de café. Y te lo digo llorando, que así se compra. | Eight nails and a sip of coffee. And I say it in tears, because that's how you buy. |
| choice | Dárselo: 8 clavos y un buchito de café | Give it to him: 8 nails and a sip of coffee |
| `encargo` | Ocho clavos, un buchito y un salvavidas. Con garantía: si no flota, me lo devuelves. | Eight nails, coffee and a life vest. It's guaranteed: if it doesn't float, bring it back. |
| choice, he ordered it | Dárselo: 8 clavos, un buchito de café y 1 salvavidas | Give it to him: 8 nails, a sip of coffee and 1 life vest |
| yes | ¡Comprao! Mañana lo ves aquí mismo, al doble y con historia. | Bought! Tomorrow you'll see it right here, for twice the price and with a story. |
| no | ¡Eso es regatear! Si aprendes a llorar, me quitas el puesto. | Now that's haggling! Learn to cry and you'll have my job. |
| it is gone by then | Campeón, me 'tás vendiendo el hueco. Ese negocio lo inventé yo. | Champ, you're selling me the empty spot. I invented that one. |

### Caridad

| State | Español | English |
| --- | --- | --- |
| `pide` | Eso que dejó en la playa me serviría para el aula. Tráigalo, y derecho, por favor. | What you left on the beach would do for my classroom. Bring it in a straight line, please. |
| `pide`, she ordered it | Lo que dejó en la playa lo encargué yo, para el aula. Llega tarde, como los alumnos. | I ordered what you left on the beach, for my classroom. It is late, like the students. |
| `cerca` | Un poco más cerca y lo suelta, por favor. Por la mitad no se aprueba. | A little closer, then put it down, please. Halfway is not a passing grade. |
| `oferta` | Le pago como paga un maestro: una soga, dos vasos de agua hervida y las gracias. | I pay the way a teacher can: a rope, two cups of boiled water and my thanks. |
| choice | Dárselo: 1 soga y 2 vasos de agua hervida | Give it to her: 1 rope and 2 cups of boiled water |
| `encargo` | Una soga, dos vasos de agua y las cortinas del aula, que a los alumnos les daban sueño. | A rope, two cups of water and the classroom curtains. They put the students to sleep. |
| choice, she ordered it | Dárselo: 1 soga, 2 vasos de agua hervida y 2 trapos | Give it to her: 1 rope, 2 cups of boiled water and 2 rags |
| yes | Muchas gracias. Mañana entra en el programa, en la clase de Historia. | Thank you very much. Tomorrow it goes on the syllabus, under History. |
| no | Hace bien. Le pongo la falta, porque hay que ponerla, pero hace bien. | You are right. I am marking you absent, because I have to, but you are right. |
| it is gone by then | No lo veo. Y mire que llevo treinta años de práctica mirando. | I do not see it. And I have had thirty years of practice at looking. |

### El turista

| State | Español | English |
| --- | --- | --- |
| `pide` | ¿Eso en la playa se vende? Muy típico. ¿Tú puedes traer? Yo no camino. Estoy asado. | That on the beach, it is for sale? Very typical. You can bring it? I am too roasted. |
| `pide`, he ordered it | ¡Mi souvenir! El señor Felo dijo «un momentico». Once días. ¿Tú puedes traer? | My souvenir! Mister Felo said "un momentico." Eleven days. You can bring it? |
| `cerca` | ¡Muy cerca! Un poquito más, y tú sueltas. Yo aplaudo. | Very close! A little more, and you let go. I applaud. |
| `oferta` | ¡Qué auténtico! Yo doy los espejuelos y dos latas. ¿Es mucho? ¿Es poco? Nadie me dice. | So authentic! I give the sunglasses and two cans. It is much? It is little? Nobody says. |
| choice | Dárselo: espejuelos oscuros y 2 latas de carne rusa | Give it to him: sunglasses and 2 cans of Russian meat |
| `encargo` | Los espejuelos, dos latas y mi sombrero. El sombrero no funciona: mírame a mí. | The sunglasses, two cans and my hat. The hat does not work: look at me. |
| choice, he ordered it | Dárselo: espejuelos, 2 latas de carne rusa y 1 sombrero | Give it to him: sunglasses, 2 cans of Russian meat and 1 hat |
| yes | ¡Gracias! ¿Esto cabe en el avión? ...¿Hay avión? | Thank you! This fits on the plane? ...There is a plane? |
| no | Ah, comprendo. Es de la familia. | Ah, I understand. It is in the family. |
| it is gone by then | ¿Dónde está? Yo soy turista, pero no tanto. | Where is it? I am a tourist, but not that much. |

### The other balseros (`otros_balseros`, never `los_del_motor`)

They never ordered it: they have no `encargo`.

| State | Español | English |
| --- | --- | --- |
| `pide` | ¿Y ese tareco, asere? Arrímalo, que aquí se coge de to'. | What's that old thing, asere? Bring it over, we take anything here. |
| `cerca` | Arrímalo más, asere, y suéltalo. Cargar es lo nuestro: mañana empezamos. | Bring it closer, asere, and let go. Carrying is what we do. We start tomorrow. |
| `oferta` | Una cámara y un coco. Si flota, va pa' la balsa. Y si no flota, también. | A tube and a coconut. If it floats, it goes on our raft. If it doesn't, it goes anyway. |
| choice | Dárselo: 1 cámara y 1 coco | Give it to them: 1 inner tube and 1 coconut |
| yes | Ya es nuestro. El peluquero lo quiere de sillón, y mi socio, de almohada. | It's ours now. The hairdresser wants it for a chair, and my buddy for a pillow. |
| no | Haces bien, asere. Mi socio trajo un ventilador. Corriente no hay, pero ya tiene nombre. | Smart, asere. My buddy brought an electric fan. There's no power, but it has a name. |
| it is gone by then | ¿Y dónde 'tá? Aquí las cosas se pierden mirándolas. | So where is it? Things around here get lost while you're looking at them. |

## 4. What the rest have to say of it

News ("Word gets round"), topic `tareco`: once a run for each player, while the thing lies on this island.

| Id | Español | English |
| --- | --- | --- |
| `el_chino` | Con ese tareco en la playa, socio, a mí ya no me mira nadie. Qué descanso. | With that old thing on the beach, socio, nobody's looking at me anymore. What a relief. |
| `tomas` | En el noventa y cuatro vi una balsa con un piano. La tuya le gana. | In ninety-four I saw a raft with a piano on it. Yours beats it. |
| `garrido` | ¿Factura? Todo artículo sin factura se presume desviado. Con factura, también. | Receipt? Anything without a receipt is presumed to be State property. With one, too. |

## 5. The libreta

There and then, to whoever gave it.

| To | Español | English |
| --- | --- | --- |
| `el_loco` | El Loco se quedó con %s. Dice que lo anunció el radio, y yo ya no discuto con el radio. | El Loco kept %s. He says it was on the radio, and I no longer argue with the radio. |
| `mirta` | Mirta me cambió %s por un plato caliente. Nunca un tareco me supo tan rico. | Mirta gave me a hot meal for %s. No old thing ever tasted so good. |
| `tito` | Tito me compró %s. Lloró él, lloré yo, y los dos creemos que ganamos. | Tito bought %s from me. He cried, I cried, and we each think we won. |
| `caridad` | Caridad se quedó con %s pa'l aula. Es la mejor nota que he sacao en mi vida. | Caridad kept %s for her classroom. Best grade I ever got in my life. |
| `turista` | Le vendí %s a un turista. Dice que es auténtico. Aquí a eso le decimos de otra forma. | I sold a tourist %s. He says it's authentic. Back home we have another word for it. |
| `otros_balseros` | Los otros balseros se quedaron con %s. No preguntaron pa' qué sirve, y yo no dije na'. | The other balseros kept %s. They didn't ask what it's for, and I didn't say. |

## 6. The last page

For a run in which it was sold, whoever landed and whoever did not.

| To | Español | English |
| --- | --- | --- |
| `el_loco` | El Loco le puso una antena a lo que le diste. Ahora coge dos emisoras: la de siempre y la de Felo, que acaba de cerrar. | El Loco stuck an antenna on what you gave him. Now he gets two stations: the usual one and Felo's, which just closed. |
| `mirta` | Mirta tiene algo nuevo secándose entre los pescaos. Nadie sabe pa' qué sirve, y ella cobra por explicarlo. | Mirta has something new drying among the fish. Nobody knows what it's for, and she charges to explain it. |
| `tito` | Tito vendió tu tareco tres veces en una semana. Todavía lo tiene. | Tito sold that old thing of yours three times in one week. He still has it. |
| `caridad` | En el faro empezaron las clases. Hay un solo pupitre, y es lo que tú le llevaste a Caridad. | School has started at the lighthouse. There's only one desk, and it's what you brought Caridad. |
| `turista` | El souvenir de Gary llegó a Canadá antes que Gary, y pagó menos. | Gary's souvenir got to Canada before Gary did, and paid less for the trip. |
| `otros_balseros` | Los otros balseros le dieron un puesto en la balsa a tu tareco. Dicen que rema mejor que el primo peluquero. | The other balseros gave that old thing of yours a seat on the raft. They say it rows better than their cousin the hairdresser. |
| `ramon` | Ramón metió tu tareco en una nasa, a ver qué cae. Hasta ahora, un pulpo, que no se quiere ir. | Ramón put that old thing of yours in one of his traps, to see what turns up. So far, an octopus, and it won't leave. |
