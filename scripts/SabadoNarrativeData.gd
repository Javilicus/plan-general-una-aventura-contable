extends Node

static func get_event(week: int) -> Dictionary:
	var events = {
		1: 		{
			"npc_id": "don_emilio",
			"scenes": [
				{"speaker": "",
				"text": "La campana de la panadería suena dos veces cuando empujas la puerta. No es una campanilla moderna: es de las de antes, de las que cuelgan de un muelle y tiemblan un par de segundos después de sonar.\n\nEl interior huele a levadura y a mantequilla caliente. Hay barras de pan alineadas en estanterías de madera, algunas todavía humeantes. Detrás del mostrador, un hombre de unos sesenta años está de espaldas, metiendo una bandeja en el horno. Tiene las mangas remangadas y los brazos manchados de harina hasta el codo.\n\nCuando se da la vuelta y te ve, se queda quieto un momento. No es sorpresa lo que ves en su cara. Es reconocimiento.\n\n—Don Emilio —dice, tendiéndote la mano—. Has crecido. Pero se te ve en la mirada. Eres igual que él.\n\nNo hace falta que pregunte de quién habla."},
				{"speaker": "Don Emilio",
				"text": "Señala una silla junto a la ventana. La madera está gastada de tanto uso.\n\n—Siéntate. Te he llamado porque necesito un favor. Llevo cuarenta años con esta panadería, y treinta de ellos —tu abuelo— me llevaba los libros. Ahora… ahora no sé ni por dónde empiece.\n\nSe sienta frente a ti. La luz de la mañana le ilumina medio rostro; la otra mitad se queda en sombra.\n\n—Quiero cederte los registros. Que seas tú quien lleve la contabilidad. Formalmente. No es mucho trabajo: dos cajas de facturas, nóminas de Mercedes y Valero, algún recibo suelto de la ferretería.\n\nHace una pausa. Demasiado larga.\n\n—Y hay algo más.",
				"choices": [
					{"text": "Acepto. Por mi abuelo.",
					"result": "—Por tu abuelo. —Repite las palabras como si las saboreara—. Él decía lo mismo: 'Por el pan, Emilio. Por el pan y por la gente.'\n\nSe pasa la mano por la cara. Parece cansado.\n\n—Gracias.",
					"speaker": "Don Emilio",
					"add_relation": {"npc": "don_emilio", "delta": 2},
					"peligro_points": 0,
					"add_npc_arc": {"npc": "don_emilio", "stage": 1},
					"advance_quest_stage": true},
					{"text": "¿El qué? ¿Qué es 'algo más'?",
					"result": "Baja la voz. El horno de fondo enmudece un instante.\n\n—Apareció un recibo entre mis papeles. No sé de dónde salió. Tu abuelo lo dejó aquí antes de… ya sabes. Tiene un número marcado: 2147. No sé qué significa. Pero él lo guardaba como si fuera importante.\n\nTe mira fijamente. Hay algo en sus ojos que no termina de decir.",
					"speaker": "Don Emilio",
					"add_clue": "recibo_2147",
					"add_clue_text": "Don Emilio mencionó un recibo con el número 2147. Dice que mi abuelo lo dejó antes de desaparecer. 'Lo guardaba como si fuera importante.'",
					"add_relation": {"npc": "don_emilio", "delta": 1},
					"peligro_points": 0},
					{"text": "¿Por qué yo? Hay gestorías en la ciudad.",
					"result": "—Porque eres de aquí. Porque tu abuelo confiaba en mí, y yo confío en ti.\n\nSonríe, pero la sonrisa no llega a sus ojos.\n\n—Además, las gestorías de la ciudad no saben cómo huele el pan por la mañana. Ni cómo calla la gente cuando algo no va bien.",
					"speaker": "Don Emilio",
					"add_relation": {"npc": "don_emilio", "delta": -1},
					"peligro_points": 1}
				]},
				{"speaker": "Don Emilio",
				"text": "Se levanta y va a la trastienda. Vuelve con un sobre de papel manila, desgastado por los años. Lo deja en la mesa entre los dos, con un cuidado que raya en lo ceremonial.\n\n—Aquí están los registros. —Desliza el sobre hacia ti—. Y esto…\n\nSaca del sobre un recibo doblado. El papel está amarillo, los bordes gastados de tanto manipularlo. Lo extiende sobre la mesa con la punta de los dedos, como si fuera frágil. Como si pesara más de lo que pesa.\n\n—Tu abuelo lo dejó aquí. Dijo: 'Si algún día viene alguien preguntando, dale esto.'\n\nTe mira. Sostiene la mirada un segundo más de lo necesario.\n\n—Y has venido."},
				{"speaker": "Don Emilio",
				"text": "El recibo está impreso en papel de factura antiguo, de los que se usaban antes de los programas informáticos. «Ferretería Local — 120€ — Entrega a El Horno». Vencimiento: 30 días. Todo parece normal.\n\nPero en el margen izquierdo, una anotación a mano. La letra es inconfundible: la de tu abuelo. «Registrado: 100€. Pagado: 120€. Diferencia: 20€.»\n\n—Él lo anotó así —dice Don Emilio, señalando las cifras con el dedo—. Veinte euros. Puede parecer nada, pero él no anotaba nada por casualidad. Nunca.\n\nEl horno emite un zumbido constante, como un latido. El pueblo empieza a despertarse al otro lado de la ventana.",
				"choices": [
					{"text": "Veinte euros. Es una señal.",
					"result": "—Eso mismo pensé yo. —Se inclina hacia adelante—. Tu abuelo no se equivocaba con los números. Los olía. Como yo huelo cuándo el pan está a punto de quemarse.\n\nSeñala la cifra con la uña.\n\n—Alguien pagó 120€ pero registró 100. Eso significa que 20€ se fueron a algún sitio sin dejar rastro. Y tu abuelo los encontró.",
					"speaker": "Don Emilio",
					"add_clue": "diferencia_20",
					"add_clue_text": "El recibo 2147 tiene 20€ de diferencia entre lo pagado (120€) y lo registrado (100€). Mi abuelo lo detectó. Don Emilio dice que 'los números se los olía'.",
					"add_relation": {"npc": "don_emilio", "delta": 2},
					"peligro_points": 0,
					"add_npc_arc": {"npc": "don_emilio", "stage": 1},
					"advance_quest_stage": true},
					{"text": "¿Por qué no me dijiste nada antes?",
					"result": "—Se queda callado. La mandíbula se le tensa. Cuando habla, la voz le tiembla un poco.\n\n—Porque no sabía si podía confiar en ti. Porque tu abuelo desapareció justo después de enseñarme este papel. Y porque…\n\nHace una pausa.\n\n—…porque si alguien quería callar a tu abuelo por saber lo que pone aquí, no quería que te pasara lo mismo.\n\nEl horno cruje. El silencio se hace incómodo.",
					"speaker": "Don Emilio",
					"add_relation": {"npc": "don_emilio", "delta": 1},
					"peligro_points": 0},
					{"text": "Puede ser un error administrativo.",
					"result": "—Don Emilio te mira un momento. Luego asiente, pero no parece convencido.\n\n—Puede. —Guarda el recibo en el sobre con un movimiento lento—. Pero tu abuelo solía decir que los errores administrativos siempre benefician a alguien. Y aquí el beneficiado no es la panadería.\n\nSe levanta. La conversación ha terminado, aunque no del modo que esperabas.",
					"speaker": "Don Emilio",
					"peligro_points": 2}
				]},
				{"speaker": "Don Emilio",
				"text": "Se levanta, va al mostrador y corta una barra de pan. El cuchillo raspa la corteza con un sonido seco. Envuelve el pan en papel de estraza con movimientos precisos, casi automáticos, los de alguien que ha hecho lo mismo miles de veces.\n\n—Lleva el sobre. Estúdialo con calma. Y si necesitas algo…\n\nTe tiende el paquete. Al cogerlo, notas que el papel de estraza está caliente.\n\n—…ya sabes dónde estoy.\n\nSus manos tiemblan. Apenas, pero lo ves. No es el pan lo que le pesa.\n\n—Tu abuelo decía que las cuentas guardan memoria. —Abre la puerta. La campanilla suena al rozar el marco—. A veces… a veces la memoria pesa.\n\nSales a la calle con el pan caliente en una mano y el sobre en la otra. La puerta se cierra a tu espalda. La campanilla tiembla un par de segundos y luego se queda quieta.\n\nEl olor a pan recién hecho te acompaña todo el camino de vuelta."}
			],
			"clue": "Don Emilio —cuñado de tu abuelo— me entregó un sobre con el recibo 2147. Hay 20€ de diferencia entre lo pagado (120€) y lo registrado (100€). Cuando le pregunté, evitó mi mirada. Dice que mi abuelo 'no anotaba nada por casualidad'. Pero tiembla cuando habla del tema. No es miedo. Es saber algo que no se atreve a decir. El recibo tiene una corrección en tinta azul — y esa letra no es de mi abuelo.",
			"tipo": "documento"
		},
		2: 		{
			"npc_id": "antonio",
			"scenes": [
				{"speaker": "Narrador",
				"text": "Llaman a la puerta. No es un llamar tímido, de quien no quiere molestar: son tres golpes secos, espaciados, midiendo el efecto. Cuando abres, el hombre que esperas está ahí: traje oscuro, pelo engominado, sonrisa que enseña los dientes pero no calienta los ojos.\n\n—Antonio Gómez —dice, tendiendo la mano—. Del museo.\n\nHuele a colonia cara y a papel de archivo. Lleva una carpeta bajo el brazo, negra, sin ninguna etiqueta. Antes de que le invites a pasar, ya ha cruzado el umbral.\n\n—Sé que has formalizado la cesión de la panadería. Quiero lo mismo."},
				{"speaker": "Antonio",
				"text": "Se sienta sin esperar la invitación. La silla cruje. El despacho de repente parece más pequeño.\n\n—No es por necesidad —dice, colocando la carpeta sobre la mesa—. Es por transparencia. Prefiero que un tercero lleve los números. Así todo está en regla si alguien pregunta.\n\nHace una pausa. La luz de la mañana le da de lleno en la cara, pero no parpadea.\n\n—Tu abuelo llevaba mis cuentas desde que abrí el museo. Doce años. Y nunca hubo un problema.\n\n—Hasta que los hubo —dices.\n\nAntonio no responde. Pero su sonrisa se afina una fracción de milímetro.",
				"choices": [
					{"text": "¿Por qué yo? Hay otros profesionales.",
					"result": "—Porque eres nuevo. —La respuesta sale demasiado rápida—. Sin ataduras. Sin prejuicios. Y porque tu abuelo ya hizo este trabajo conmigo. Conocía mis números. —Se inclina hacia adelante—. Espero que tú también quieras conocerlos.\n\nHay un peso en esas palabras que no terminas de descifrar.",
					"speaker": "Antonio",
					"add_clue": "abuelo_trabajo_antonio",
					"add_clue_text": "Antonio dice que mi abuelo 'conocía sus números'. Doce años de relación. Algo se rompió.",
					"advance_quest_stage": true},
					{"text": "Acepto. Formalicemos la cesión.",
					"result": "—Bien. —Asiente con la cabeza, una sola vez—. Las mismas condiciones que con él: revisión mensual, discreción. —Abre la carpeta—. Y si ves algo que no entiendes, pregúntame primero.\n\nEl énfasis en 'primero' te hace fruncir el ceño.",
					"speaker": "Antonio",
					"add_relation": {"npc": "antonio", "delta": 1}},
					{"text": "No sé si me fío de ti.",
					"result": "La sonrisa se tensa un instante. Luego recupera la compostura con una facilidad que resulta inquietante.\n\n—No te pido confianza. Te pido profesionalidad. —Cierra la carpeta—. La confianza se gana. Y yo tengo mucho que ofrecer a cambio.\n\nNo especifica el qué.",
					"speaker": "Antonio",
					"add_relation": {"npc": "antonio", "delta": -1},
					"peligro_points": 1}
				]},
				{"speaker": "Antonio",
				"text": "Firmáis el acuerdo en silencio. El único sonido es la pluma rozando el papel. Antonio guarda su copia sin mirarla, como si lo hubiera hecho mil veces.\n\n—Tu abuelo —dice, sin levantar la vista— vino a verme hace un año. Dijo que el museo no podía sostenerse solo con entradas y donaciones. Que necesitaba un plan.\n\nLevanta la mirada.\n\n—Me ofreció un préstamo personal. De su bolsillo. Para cubrir gastos hasta que remontara.\n\nLa confesión cae como una losa sobre la mesa.\n\n—Lo rechacé.\n\nSilencio.\n\n—Y entonces —continúa— el dinero apareció igual. Pero no de él. De otro sitio. Y cuando le pregunté, me dijo que no preguntara.\n\n—¿Y tú obedeces? —preguntas.\n\n—Yo aprendí a no hacer preguntas cuyas respuestas puedan cerrar el museo."},
				{"speaker": "Antonio",
				"text": "Deposita la carpeta sobre la mesa. La abre. Dentro hay documentos ordenados por año, cada uno con una etiqueta amarilla.\n\n—Los registros del museo. Donaciones, entradas, subvenciones. —Pasa las páginas con dedos precisos—. Verás partidas recurrentes de la ferretería local. Colaboramos en proyectos culturales.\n\nSe detiene en una página. La señala con el dedo índice.\n\n—Pero también verás esto.\n\nEn el margen, escrito a mano: 'C. — 2147 — 309'. Las mismas cifras. La misma combinación que en el recibo de la panadería.\n\nAntonio cierra la carpeta antes de que puedas leer más.\n\n—Nada fuera de lo normal —dice. Pero su mano tiembla al apartar la carpeta.",
				"choices": [
					{"text": "¿Quién es C.? ¿Carlos?",
					"result": "—Se queda quieto. La mandíbula se le tensa.\n\n—C. puede ser muchas cosas. —Cierra los ojos un segundo—. Pero si tienes que preguntar, pregunta a la persona, no al papel. Eso es lo que tu abuelo habría hecho.\n\nAbres la boca para replicar, pero él levanta una mano.\n\n—Y antes de que preguntes: no, no sé dónde está tu abuelo. Ojalá lo supiera.\n\nHay algo en su voz que suena a verdad. O a una mentira muy bien trabajada.",
					"speaker": "Antonio",
					"add_clue": "carlos_2147_309",
					"add_clue_text": "Antonio tiene una nota: 'C. — 2147 — 309'. Dice que C. podría ser cualquiera. Pero cuando lo dijo, no me miró a los ojos. La misma cifra que en el recibo de la panadería. Y el abuelo le ofreció un préstamo personal antes de que el dinero 'apareciera solo'.",
					"add_relation": {"npc": "antonio", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "Esto se parece al recibo de la panadería.",
					"result": "—Puede. —Se encoge de hombros, pero el gesto es forzado—. Los números se repiten más de lo que creemos. Como las personas. Como los errores.\n\nSe levanta. La entrevista ha terminado.\n\n—Cuida esos papeles. Y cuida lo que ves.",
					"speaker": "Antonio",
					"add_relation": {"npc": "antonio", "delta": 1},
					"peligro_points": 0},
					{"text": "Tú y mi abuelo fuisteis socios antes del museo, ¿verdad?",
					"result": "Antonio se queda inmóvil. La sonrisa se congela. Por un instante, parece que va a negarlo. Luego exhala despacio.\n\n—Hace quince años. Una tienda de artesanía. Local pequeño, producto local, buenas intenciones. —Pausa—. Duró dos años. Tu abuelo puso la mitad del capital. Yo puse el trabajo. Cuando quebró, él recuperó su inversión. Yo perdí todo.\n\n—¿Y qué pasó?\n\n—Lo que siempre pasa. Malas decisiones. Mal timing. —Sonríe, pero no hay alegría—. Tu abuelo salió limpio. Como siempre. Yo me quedé con las deudas. Y aprendí una lección: nunca dependas de nadie.\n\n—Él te ofreció un préstamo después. Para el museo.\n\n—Sí. —Su voz se vuelve más baja—. No necesitaba su dinero. Necesitaba que creyera en mí. Y no lo hizo. —Abre la carpeta—. Así que encontré el dinero yo solo.\n\nEl silencio se instala entre los dos. Ya no sé si lo que siento es rabia, lástima o miedo.",
					"speaker": "Antonio",
					"add_clue": "antonio_socio_fallido",
					"add_clue_text": "Antonio y mi abuelo fueron socios en una tienda de artesanía que quebró hace quince años. Mi abuelo recuperó su inversión. Antonio lo perdió todo. Cree que mi abuelo no confiaba en él. Por eso rechazó el préstamo. Y por eso buscó el dinero a su manera.",
					"add_relation": {"npc": "antonio", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "No voy a sacar conclusiones precipitadas.",
					"result": "—Bien. —La sonrisa vuelve, pero más pequeña—. Eso te diferencia de la mayoría.\n\nRecoge su copia del acuerdo y se dirige a la puerta.\n\n—Cuando termines de revisarlo, ya sabes dónde estoy.\n\nSe marcha. La puerta se cierra con un clic suave. El despacho se queda más vacío de lo que estaba antes de que entrara.",
					"speaker": "Antonio",
					"peligro_points": 1}
				]},
				{"speaker": "Antonio",
				"text": "Se levanta. Por un momento parece más pequeño que cuando entró.\n\n—Cualquier cosa, ya sabes dónde estoy. —Llega a la puerta y se detiene—. Pero recuerda: si ves algo que no encaja, pregúntame antes de sacar conclusiones.\n\nTe mira. Por primera vez, no hay sonrisa.\n\n—Por el bien de todos.\n\nLa puerta se cierra. El clic de la cerradura resuena como un punto y aparte."},
				{"speaker": "",
				"text": "Me quedo solo con la carpeta sobre la mesa. Dentro, los números bailan igual que en el recibo de Don Emilio: 'C. — 2147 — 309'. Las mismas cifras que en la panadería, como un estribillo que alguien repite hasta que deja de ser casualidad.\n\nAntonio no es un monstruo. Es un hombre que vio su museo hundirse y aceptó la mano equivocada. Mi abuelo intentó ayudarlo de verdad — con su propio dinero, no con fondos fantasmas — y Antonio lo rechazó.\n\nPero hay algo que no me dijo. Algo sobre lo que pasó antes del museo. Mi abuelo y él fueron algo más que cliente y contable. Fueron socios. En algo. Y fracasaron. Mi abuelo salió limpio. Antonio no. Eso explicaría por qué el préstamo le supo a humillación en vez de ayuda.\n\nY la nota. «C. — 2147 — 309.» Me la enseñó con demasiada naturalidad. Como si quisiera que la viera. Como si me estuviera midiendo. No sé si fue un error o un desafío. Pero sé que no apartó la carpeta hasta asegurarse de que la había leído.\n\nMañana iré a la cafetería. Rosa dice que ha encontrado pagos que no recuerda haber hecho. Trescientos euros cada trimestre. La misma cantidad. La misma periodicidad.\n\nLas coincidencias se están acabando."}
			],
			"clue": "Antonio no se sorprendió al verme. Me estaba esperando. Doce años llevando la contabilidad del museo. Mi abuelo le ofreció un préstamo personal para salvar la institución. Antonio lo rechazó. Semanas después, el dinero apareció de otro sitio. En su carpeta, una nota: 'C. — 2147 — 309'. C. podría ser Carlos. Pero también podría ser 'cuenta'. O 'cómplice'. Antonio sabe más de lo que dice — y sabe que yo sé que él sabe.",
			"tipo": "documento"
		},
		3: 		{
			"npc_id": "rosa",
			"scenes": [
				{"speaker": "Narrador",
				"text": "La cafetería huele a café recién molido y a leche caliente. Las máquinas silban al fondo. Rosa está detrás de la barra, secando una taza con un paño blanco. Cuando te ve, sonríe con una calidez que no necesita presentación.\n\n—¡Pasa, pasa! —dice, dejando la taza—. El café está puesto.\n\nTe señala una mesa junto a la ventana. El sol de la mañana calienta los cristales. En la mesa hay una libreta abierta y una caja de cartón llena de sobres.\n\n—Don Emilio me dijo que habías encontrado algo raro en sus cuentas. Y Antonio, del museo, también te ha cedido los suyos. —Se sienta frente a ti—. Quiero que sea yo la siguiente."},
				{"speaker": "Rosa",
				"text": "Te sirve un café con leche y se sienta. La taza humea entre tus manos.\n\n—Mira, llevo años apañándome con los números. Pero desde que tu abuelo desapareció, las cuentas empezaron a no cuadrarme. —Rosa baja la voz—. Y he encontrado algo muy raro.\n\nDesliza un extracto bancario hacia ti. Señala una línea con el dedo.\n\n—Cada trimestre sale una transferencia de 300€ que yo no ordené. El concepto pone «P-042». El destinatario empieza por P04.\n\n—¿P04? —dices—. Eso no es un nombre.\n\n—No. Pero sé que va a una cuenta que no controlo.",
				"choices": [
					{"text": "¿Cuánto tiempo lleva esto?",
					"result": "Rosa hojea la libreta.\n\n—Tres años. Doce pagos. 3.600€ que han salido de mi cuenta sin que yo los firme. —Cierra la libreta—. Y no soy la única. He hablado con Sandra, del gimnasio. Le pasa lo mismo. Misma cantidad. Misma fecha. Mismo destinatario.",
					"speaker": "Rosa",
					"add_relation": {"npc": "rosa", "delta": 2},
					"advance_quest_stage": true},
					{"text": "Déjame ver los extractos.",
					"result": "Rosa te pasa la libreta. Hoja por hoja, las transferencias aparecen como un latido regular: 300€. Cada trimestre. Como un reloj.\n\n—El banco dice que están autorizadas con mi firma electrónica. —Se muerde el labio—. Pero yo no las hice.",
					"speaker": "Rosa",
					"add_relation": {"npc": "rosa", "delta": 1}},
					{"text": "¿Por qué no lo denunciaste?",
					"result": "Rosa deja la taza. El gesto es más lento de lo necesario.\n\n—Porque no sé a quién denunciar. Mi firma aparece. Si digo que no fui yo, parecerá que miento. O que perdí el control de mi propio negocio.\n\nSe encoge de hombros.\n\n—Y además... tu abuelo me dijo que esperara.",
					"speaker": "Rosa",
					"peligro_points": 1}
				]},
				{"speaker": "Rosa",
				"text": "Pone un montón de papeles sobre la mesa. Facturas, extractos, albaranes.\n\n—Alguien ha estado corrigiendo mis facturas —dice Rosa, separando una—. Mira esta. No es mi letra. Y no es la primera vez que lo veo.\n\nCoges la factura. Es de la panadería de Don Emilio. La 2147. En la superficie, una corrección en tinta azul — alguien ha reescrito un número sobre el original. Pero hay algo más: al pasarla bajo la luz, notas que el papel tiene hendiduras finas, como si la corrección hubiera sido escrita con tanta fuerza que la presión traspasó a la hoja de abajo.\n\n—¿Tienes una hoja en blanco y un lápiz?\n\nRosa te trae un bloc. Colocas la factura boca arriba y, con el borde del lápiz, empiezas a frotar suavemente sobre la zona marcada. Poco a poco, como si saliera de debajo del agua, aparecen palabras que la tinta azul intentó ocultar:\n\n«P-042 = 2147. No preguntes.»\n\nTu mano se detiene. 2147. El mismo número que en el recibo de Don Emilio.\n\n—¿Qué significa? —pregunta Rosa.\n\nY entonces lo ves. No es un número. Es una ecuación.\n\nP-042 (el pago de 300€) = 2147 (el recibo de la panadería).\n\nLa factura está diciendo que el pago del fondo común y la factura inflada son LA MISMA COSA. Que 2147 no es un recibo. Es un par: una factura real y su espejo. Y P-042 paga el espejo. La corrección azul encima no pretendía aclarar nada — pretendía borrarlo."},
				{"speaker": "Rosa",
				"text": "Pasas el dedo por la corrección azul. Intentó tapar el mensaje original. Pero quien lo escribió presionó tan fuerte que la marca quedó grabada en la hoja de abajo.\n\n—La corrección intentaba ocultar esto —dices—. P-042 es la referencia del pago. 300€ cada trimestre.\n\n—Y 2147 —dices, casi en voz alta— es el código de un par de facturas. Una real y otra inflada.\n\nRosa te mira sin entender.\n\n—Alguien coge una factura real —explicas—, digamos de 100€. Le aplica un recargo del 10% y crea una gemela de 110€. Paga la de 110. Registra la de 100. Los 10€ de diferencia... desaparecen.\n\nRosa frunce el ceño.\n\n—Pero el recibo de tu abuelo era de 120€, no de 110.\n\n—Sí. —Señalas la factura—. El 2147 pagó 120€ por 100€ reales. Eso son veinte euros. Es una tasa del 16,7%, no del 10%. Mi abuelo lo detectó porque era anómalo. Alguien se equivocó al calcular el recargo.\n\nRosa se queda pálida.\n\n—Y P-042 —continúas— es el pago que cubre la factura inflada. Cada trimestre. Como un engranaje.\n\n«No preguntes», dice el mensaje oculto. La tinta azul encima — la que intentó taparlo — es la misma que corrigió el recibo de Don Emilio.\n\n—Demasiado tarde —murmuras.",
				"choices": [
					{"text": "Esto es un sistema de doble facturación.",
					"result": "Rosa apoya los codos en la mesa.\n\n—Mi abuelo era contable —dices—. Y siempre decía que el fraude más difícil de detectar no es el que se esconde. Es el que se parece a una factura real.\n\n—¿Y esto qué es? —pregunta Rosa, señalando la factura.\n\n—Es el diccionario. La clave que dice qué pago corresponde a qué factura inflada. Alguien lo escribió para no perderse. Y alguien lo puso aquí para que lo encontráramos.",
					"speaker": "",
					"add_clue": "espejo_2147",
					"add_clue_text": "Descubrimiento: 2147 no es un recibo. Es la clave de un PAR de facturas espejo: una real (100€) y otra inflada (110€, con recargo del 10%). La de 100€ se registra. La de 110€ se paga. La diferencia (10€) se embolsa. P-042 es la orden de pago que financia la factura inflada. El 2147 original tenía 120€ — una anomalía del 16,7% que mi abuelo detectó por ser irregular.",
					"add_relation": {"npc": "rosa", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "Guardamos esto para las autoridades.",
					"result": "Rosa asiente, pero hay dudas en sus ojos.\n\n—¿Y si las autoridades están dentro también? —pregunta en voz baja—. Perdona, pero después de tres años viendo salir dinero de mi cuenta sin que el banco mueva un dedo... ya no sé quién es quién.",
					"speaker": "Rosa",
					"add_relation": {"npc": "rosa", "delta": 1},
					"peligro_points": 0},
					{"text": "No podemos probar nada aún.",
					"result": "Rosa resopla.\n\n—Pues alguien está probando algo. Alguien que deja mensajes ocultos entre mis papeles. \n—Guarda la factura en el sobre—. Si no es para que lo encontremos, ¿para qué lo dejan?",
					"speaker": "Rosa",
					"peligro_points": 1}
				]},
				{"speaker": "Rosa",
				"text": "Guardas la factura marcada en tu bolsillo junto con una copia del extracto bancario. Rosa te acompaña a la puerta, secándose las manos en el delantal aunque ya están secas.\n\n—Tu abuelo vino a verme tres días antes de desaparecer —dice—. Me enseñó el extracto. Le dije que no sabía nada del pago.\n\n—¿Y qué hizo?\n\n—Sonrió. Dijo: «Las cuentas guardan memoria, Rosa. Y a veces la memoria pesa.» Luego se fue. —Abre la puerta—. Esa factura apareció una semana después. Alguien quiere que sigas sus pasos."},
				{"speaker": "",
				"text": "Camino de vuelta con la factura marcada en el bolsillo. P-042 = 2147. Una ecuación que lo cambia todo.\n\n2147 no es un recibo. Es un par: la factura A (100€) y su espejo B (120€). La A se registra en los libros. La B se paga con el fondo común. Los 20€ de diferencia desaparecen en el bolsillo de alguien.\n\nCada pista que encuentro me recuerda que él ya las encontró primero. La factura, el recibo, la nota en la carpeta de Antonio. Él recorrió este camino antes que yo. Y llegó hasta el final. Solo.\n\nLa pregunta es: ¿quién diseñó este sistema? Porque fabricar facturas espejo no lo hace cualquiera. Hace falta acceso a los libros, a los proveedores, a los bancos. Y hace falta saber de contabilidad.\n\nY la tinta azul... el mismo pigmento que encontré en los surcos de la factura de Rosa es el mismo que corrigió el recibo de Don Emilio. Alguien está dejando pistas desde dentro del sistema.\n\nMañana iré a la pastelería. Sara dice que ha encontrado algo en sus facturas. Algo que no cuadra."}
			],
			"clue": "Rosa encontró una factura con escritura indentada: al frotarla con un lápiz apareció «P-042 = 2147. No preguntes.» 2147 no es un recibo suelto — es un PAR de facturas espejo (real A + inflada B). P-042 es el lote de pago del fondo común que cubre la inflada. Los surcos del papel conservaban restos de tinta azul — la misma que corrigió el recibo de Don Emilio. Alguien diseñó un sistema de doble facturación y alguien, después de que el abuelo desapareciera, dejó la clave para que la encontraran. El destinatario de los 300€ trimestrales empieza por P04. No es un nombre — es un código. Pero apunta a alguien del polígono.",
			"tipo": "documento"
		},
		4: {
			"npc_id": "sara",
			"scenes": [
				{"speaker": "Narrador",
				"text": "La pastelería está cerrada. El cartel cuelga torcido. Llamas al cristal y Sara aparece tras la cortina, con una libreta en la mano y ojeras que no estaban allí la semana pasada.\n\n—Pasa —dice, descorriendo el pestillo—. Siento el desorden.\n\nEl interior huele a azúcar, como siempre, pero las bandejas están vacías. Sara no ha horneado hoy. En la mesa, en lugar de pasteles, hay una carpeta abierta y una libreta llena de anotaciones apretadas."},
				{"speaker": "Sara",
				"text": "Se sienta y te pasa la libreta. Las páginas están divididas en columnas: nombre del comercio, fecha de la transferencia, importe, banco destino.\n\n—Son ocho —dice Sara—. He hablado con todos los comercios del pueblo. Panadería, cafetería, gimnasio, pastelería, granja, tienda de música, museo y ferretería. —Pasa el dedo por la lista—. Todos tienen la misma transferencia de 300€ cada trimestre. Todos con destino a la misma cuenta: P04. —Levanta la vista—. He calculado. Son 2.400€ al trimestre. Casi 10.000€ al año. Del pueblo entero.",
				"choices": [
					{"text": "Ocho comercios. Todos pierden el mismo dinero.",
					"result": "Sara asiente lentamente.\n\n—Eso no es un error. Es un patrón. Ocho comercios, misma cantidad, misma fecha, mismo destino. —Pasa una página—. Pero he cruzado los pagos con las compras reales de cada uno. Todos registran pérdidas por 300€. Y sin embargo... los libros de cada comercio cuadran. Como si alguien hubiera ajustado las cuentas para que el dinero que falta no se note.\n\n—¿Ajustado?\n\n—Sí. —Cierra la libreta—. Alguien está maquillando los números. Y lo hace bien.\n\nLa gravedad de la afirmación se posa sobre la mesa como el polvo de harina.",
					"speaker": "Sara",
					"add_clue": "sara_patron",
					"add_clue_text": "Sara ha confirmado ocho transferencias idénticas de 300€ a la cuenta P04. Todos los comercios del pueblo pierden la misma cantidad. Pero los libros de cada uno han sido ajustados para que el dinero que falta no se note. Alguien está maquillando los números.",
					"add_relation": {"npc": "sara", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "¿Denunciaste al banco?",
					"result": "Sara niega con la cabeza.\n\n—Ya lo intenté. Dicen que las transferencias están autorizadas con mi firma electrónica. Que si no fui yo, demuéstrelo. —Aprieta la libreta—. ¿Cómo demuestras que NO hiciste algo?\n\nNo tienes respuesta.",
					"speaker": "Sara",
					"add_relation": {"npc": "sara", "delta": 1}},
					{"text": "Ocho comercios es mucho pueblo. Quizá es un impuesto municipal.",
					"result": "Sara te mira fijamente.\n\n—¿Te parece bien que alguien entre en ocho cuentas distintas y saque dinero sin preguntar? —Cierra la libreta—. Da igual a dónde vaya. La forma en que lo consiguen es robando.",
					"speaker": "Sara",
					"peligro_points": 2}
				]},
				{"speaker": "Sara",
				"text": "Abre la libreta por otra página.\n\n—Y luego está esto. —Señala una lista de importes—. 200€ al mes que salen de P04 hacia otra cuenta. «Suministros», pone. No especifica qué suministros. —Pasa el dedo—. Y desde esa cuenta, salen pagos a un almacén del polígono: Puerto 04.\n\n—¿Puerto 04?\n\n—Sí. Sin factura. Sin IVA. Sin rastro. —Dibuja un círculo en el aire con el dedo—. El dinero del pueblo entra en P04, pasa por una cuenta intermedia, y sale por Puerto 04. Sin que nadie sepa a dónde va.\n\n—Es un circuito cerrado. Todo el dinero del pueblo entra, da una vuelta, y sale por un sitio que nadie controla."},
				{"speaker": "Sara",
				"text": "—He hablado con todos. Sandra, Rosa, Don Emilio, Roberto, Julia. Todos están al tanto. Todos esperan. —Te mira—. Cuando tengas todas las piezas, vamos a actuar. Todos juntos.\n\nTe tiende la mano.\n\n—No estás solo en esto. Somos todo el pueblo.",
				"choices": [
					{"text": "Gracias. Contaré con todos vosotros.",
					"result": "Sara asiente.\n\n—Pues venga. Termina lo que empezaste. —Te da una bolsa de pasteles—. Y si necesitas algo, silba.\n\nLa sonrisa vuelve. Pequeña, pero real.",
					"speaker": "Sara",
					"add_relation": {"npc": "sara", "delta": 2},
					"peligro_points": 0},
					{"text": "Todavía faltan piezas. No podemos precipitaros.",
					"result": "Sara frunce el ceño, pero asiente.\n\n—Vale. Pero no esperes demasiado. —Pausa—. Tu abuelo esperó.",
					"speaker": "Sara",
					"add_relation": {"npc": "sara", "delta": 1},
					"peligro_points": 0},
					{"text": "Preferiría que no te implicaras tanto.",
					"result": "Sara te sostiene la mirada.\n\n—Peligroso es callarse. —Coge un pastel y le da un mordisco—. Y yo ya he callado bastante.",
					"speaker": "Sara",
"peligro_points": 0}
			]},
			{"speaker": "Sara",
				"text": "Te despides en la puerta. Sara se queda en el umbral, la libreta apretada contra el pecho.\n\n—Sara. ¿Por qué haces todo esto? No es tu abuelo el que ha desaparecido.\n\nElla sonríe.\n\n—Porque tu abuelo me enseñó que las cuentas no mienten. Y que a veces la verdad hay que buscarla. —Abre la puerta—. Yo solo estoy siguiendo sus pasos."},
				{"speaker": "",
				"text": "Salgo de la pastelería con la libreta de Sara grabada en la memoria y una certeza que crece.\n\nSara ha unido los puntos: ocho comercios pierden 300€ cada trimestre a la misma cuenta: P04. El dinero que entra sale después hacia una cuenta intermedia, y de ahí a Puerto 04 sin facturar. Todo es el mismo circuito.\n\nY las correcciones en azul que he ido encontrando — en el recibo de Don Emilio, en la factura de Rosa — están en los documentos de todos los comercios afectados. No aclaran los números. Los cambian. Alguien está reescribiendo la historia contable del pueblo, pieza por pieza.\n\nPero sé que mi abuelo no se equivocaba con los números. Cada pista que encuentro me lo confirma.\n\nLa última vez que hablamos, le dije que estaba perdiendo el tiempo con sus números raros. Que era paranoia de viejo. Tenía razón. Y él lo sabía. Pero no me lo recriminó. Solo siguió. Solo.\n\nAhora entiendo por qué me dejó el puzzle. No era un desafío. Era una forma de decirme: «Mira. Tenía razón. Y no te lo eché en cara.»\n\nMañana iré a la ferretería. Carlos quiere verme. Dice que tiene papeles que «prefiere enseñarme en persona». Me pregunto si él también tiene la transferencia."}
			],
			"clue": "Sara ha dado con el patrón: ocho comercios pierden 300€/trimestre a la cuenta P04. El dinero que entra en P04 sale después a una cuenta intermedia, y de ahí a Puerto 04 sin facturar. Es un circuito cerrado. Todos los comercios son víctimas. Sara está organizando a los comerciantes en una red de resistencia. Quién está al otro lado del circuito aún no tiene nombre.",
			"tipo": "testigo"
		},
		5: 		{
			"npc_id": "carlos",
			"scenes": [
				{"speaker": "Narrador",
				"text": "La ferretería de Carlos huele a metal, a aceite y a cartón. Estanterías hasta el techo, cajas apiladas, un bullicio ordenado de negocio que funciona. Detrás del mostrador, un hombre grande, de manos callosas y sonrisa amplia, te saluda con una palmada en el hombro.\n\n—¡Hombre, por fin! —dice, dejando una caja de tornillos—. Carlos, el de la ferretería. Me han dicho que eres el nieto del contable. —Ríe—. Casi toda mi contabilidad es cosa tuya ahora.\n\nSu energía es contagiosa. Parece genuinamente contento de verte."},
				{"speaker": "Carlos",
				"text": "Se sienta en una silla junto al mostrador y te invita a hacer lo mismo.\\n\\n—Voy al grano, que el tiempo es dinero. Llevo veinte años aquí y los papeles me superan. —Señala una pila de carpetas—. Quiero formalizar la cesión de los registros de la ferretería. Que seas tú quien lleve los números.\\n\\nSonríe abiertamente.\\n\\n—Además, así tengo a alguien de confianza mirando las cuentas. Tu abuelo era de fiar. Tú serás igual.\\n\\n—¿Y el museo? Tu hermano lleva los suyos con Antonio.\\n\\n—El museo —repite, y su tono cambia ligeramente—. El museo es... otra historia. Mi hermano ha dedicado la vida a mantenerlo abierto. Y mira que cuesta, eh. —Niega con la cabeza, pero sonríe—. Pero bueno, cada uno con lo suyo.",
				"choices": [
					{"text": "Acepto. ¿Qué volumen manejas?",
					"result": "—Bastante. Vendo a media provincia. —Señala las estanterías—. Pero últimamente noto que faltan cosas. O sobran. No sé si es error mío o de los sistemas.\n\n—¿Sistemas?\n\n—Pues sí, los pedidos, los albaranes... a veces llega material que no pedí. Serán errores de proveedores.",
					"speaker": "Carlos",
					"add_relation": {"npc": "carlos", "delta": 1}},
					{"text": "Tu hermano Antonio ya me cedió sus registros.",
					"result": "—Ah, el museo. —Se recuesta. La sonrisa se mantiene, pero los ojos se le vuelven serios un instante—. Ese museo es lo mejor que le ha pasado a este pueblo. Mi hermano ha sudado sangre para mantenerlo abierto. Y mira que cuesta, eh. —Pausa—. Pero él no se rinde nunca.\\n\\nHay orgullo en su voz. No hay culpa. Solo admiración.",
					"speaker": "Carlos",
					"add_relation": {"npc": "carlos", "delta": 0},
					"advance_quest_stage": true},
					{"text": "Sandra y Rosa tienen transferencias raras en sus cuentas. ¿Tú también?",
					"result": "Carlos frunce el ceño. Parece genuinamente sorprendido.\n\n—¿Transferencias? —Se rasca la barbilla—. Pues... no sé. Llevo las cuentas al día, pero no las reviso una por una. Si tú ves algo raro, dímelo. —Sonríe—. Para eso estás, ¿no?",
					"speaker": "Carlos",
					"add_relation": {"npc": "carlos", "delta": -1},
					"peligro_points": 1}
				]},
				{"speaker": "Carlos",
				"text": "Firmáis un acuerdo simple. Carlos lo guarda en un cajón sin mirarlo.\n\n—Bueno, pues ya está. —Se levanta y va a la trastienda. Vuelve con una carpeta gruesa—. Aquí están los libros. —La deja sobre el mostrador—. Y mira, ya que estás... —La abre por una página marcada—. El número 2147 aparece en albaranes antiguos. ¿Te suena?\n\nEl corazón te da un vuelco. Otra vez 2147."},
				{"speaker": "Carlos",
				"text": "Señala la página. En el margen, alguien escribió «2147 — Especial».\n\n—Tu abuelo me preguntó por esto una vez —dice Carlos, con naturalidad—. No supe qué decirle. ¿Tú sabes qué es?\n\n—¿Te preguntó?\n\n—Sí. —Se encoge de hombros—. Tu abuelo era muy desconfiado con los números, ¿sabes? Cualquier cosa que no cuadrara, ya estaba mirando. —Sonríe—. A veces buscamos problemas donde no los hay.\n\nPasas la página. Dentro hay albaranes de material de embalaje, etiquetas, cajas. Y en todos, una anotación: «Puerto 04».\n\n—¿Puerto 04?\n\n—Ah, un cliente del polígono. —Se encoge de hombros—. Nada especial.\n\nAl final, una nota suelta: «Puerto 04 — Próximo envío: 15 del mes. Referencia M-309-07. No facturar.»\n\n«No facturar.»\n\n—¿Carlos?\n\n—¿Mmm?\n\n—¿Qué quiere decir «no facturar»?\n\nÉl mira la nota. Por un instante, su expresión cambia. Luego vuelve la sonrisa.\n\n—Pues eso. Que no se factura. —Cierra la carpeta—. Será un cliente que paga en efectivo. Pasa más de lo que crees.",
				"choices": [
					{"text": "Eso no es muy legal, ¿no?",
					"result": "Carlos suelta una carcajada.\n\n—¡No me digas que eres de los que llevan la contabilidad al pie de la letra! —Te da una palmada en la espalda—. Mira, en el pueblo todo el mundo se conoce. A veces un cliente necesita un favor. Sin papeles. Sin IVA. Sin historias. —Se encoge de hombros—. No pasa nada.\n\nSu naturalidad te desarma.",
					"speaker": "Carlos",
					"add_clue": "puerto04_nofacturar",
					"add_clue_text": "Carlos tiene una carpeta «2147 — Especial» con material de embalaje etiquetado como «Puerto 04» y la instrucción «No facturar». Dice que es un cliente del polígono que paga en efectivo. Puede ser verdad. Puede que no. Pero el 2147 aparece otra vez.",
					"add_relation": {"npc": "carlos", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "Mi abuelo te preguntó por esto. ¿Qué le dijiste?",
					"result": "Carlos se queda en silencio un momento. La sonrisa se borra. Sólo un momento. Luego vuelve, pero más pequeña.\n\n—Le dije lo mismo que a ti. Que no lo sabía. —Cierra la carpeta—. Y no le mentía. No sabía qué era entonces. —Pausa—. Y sigo sin saberlo.\n\nPero la forma en que lo dice... no es la misma que cuando habla de tornillos.",
					"speaker": "Carlos",
					"add_clue": "abuelo_pregunto_2147",
					"add_clue_text": "Carlos dice que el abuelo ya le preguntó por el 2147. Y que no supo qué decirle entonces. Su tono fue natural, pero durante un segundo la sonrisa desapareció.",
					"add_relation": {"npc": "carlos", "delta": 1}},
					{"text": "Bueno, tú sigue como siempre. Ya lo revisaré.",
					"result": "—¡Eso me gusta! —Carlos te da otra palmada—. Sin preocupaciones. Todo legal, todo bien. —Te guiña un ojo—. Para eso estás tú, para que yo no tenga que pensar en números.",
					"speaker": "Carlos",
					"peligro_points": 1}
				]},
				{"speaker": "Narrador",
				"text": "Carlos se excusa un momento para atender a un cliente. Te quedas solo con la carpeta abierta sobre el mostrador.\n\nPasas las páginas despacio. Albaranes, facturas, notas manuscritas. Todo el material de Puerto 04. Y entre dos páginas, un papel doblado de manera diferente. No es un albarán. Es una hoja arrancada de un cuaderno, con los bordes desiguales.\n\nLa abres. La letra es inconfundible. La de tu abuelo. Rápida, precisa, como si escribiera mientras pensaba.\n\n«Noche del 14. Vuelvo a vigilar el almacén del polígono. Luces encendidas pasada la medianoche. Entran y salen con cajas. He visto al menos dos personas — pero sé que hay más detrás. El clan que controla esto no se mueve solo. Se protegen. Llevo semanas anotando matrículas, horarios, movimientos. Cada pieza encaja en un sitio que aún no veo entero.\n\nSi estoy leyendo esto en el futuro y alguien lo ha encontrado: no he perdido el juicio. He encontrado algo que no debía. Y lo he puesto por escrito para que no desaparezca conmigo.\n\nMirad los números. Todo está en los números.»\n\nLa página tiembla en tus manos. Mi abuelo no estaba paranoico. Estaba vigilando. Durante semanas. Anotando matrículas. Horarios. Movimientos. El almacén del polígono era su obsesión — y ahora sé por qué.\n\nAlguien —él mismo, probablemente— guardó esta página entre los papeles de la ferretería. Para que alguien la encontrara. Para que yo la encontrara.\n\nLa doblas despacio y la guardas en el bolsillo interior de la chaqueta."},
				{"speaker": "Carlos",
				"text": "Se levanta y te acompaña a la puerta.\n\n—En serio, cualquier cosa que necesites, aquí estoy. —Te tiende la mano—. Y si encuentras algo raro en los números... bueno, ya sabes. Tú eres el que entiende de esto.\n\nSu apretón es firme. Cálido. Sales a la calle con la carpeta bajo el brazo. La puerta se cierra a tu espalda."},
				{"speaker": "Sara",
				"text": "—Menos mal que te veo. —Saca algo del bolsillo del delantal—. Esto apareció en la puerta de la pastelería esta mañana. Dentro de un sobre, sin nombre. No sé quién lo dejó.\n\nTe tiende el reloj. La correa de piel gastada. Una mancha oscura en la correa que no parece tierra. Las agujas paradas: las tres y cuarenta y siete. Lo reconoces al instante. El de tu abuelo. El que llevaba siempre.\n\n—¿Qué pasa? —pregunta Sara al ver tu cara.\n\nLe das la vuelta al reloj. En la parte trasera, una nota doblada sujeta con una goma elástica. La abres. Dos palabras escritas con bolígrafo azul:\n\n«Lo siento.»\n\nNo dices nada. Guardas el reloj en el bolsillo."},
				{"speaker": "",
				"text": "Salgo de la ferretería con la carpeta bajo el brazo y el reloj de mi abuelo en el bolsillo. El peso del metal me golpea el muslo a cada paso.\n\nEncontré las notas de mi abuelo escondidas entre los papeles de Carlos. Su cuaderno de vigilancia. Semanas anotando movimientos en el almacén del polígono. Él sabía que algo pasaba allí. Lo olió. Lo persiguió. Y lo escribió todo, sabiendo que quizá no estaría para contarlo.\n\nNo era paranoia. Ninguno de los números que anotó era una coincidencia.\n\nPero hay algo que no encaja. Las correcciones en azul que encontré en el recibo de Don Emilio, en la factura de Rosa... mi abuelo no las menciona aquí. No son su letra. Y hay una fecha: las correcciones son de meses después de que él escribiera esto. Alguien llegó después — y está borrando su rastro.\n\nY luego el reloj. Parado a las 3:47. Con una mancha oscura en la correa. Apareció en la puerta de la pastelería de Sara. Alguien lo dejó allí para que ella me lo diera. La nota: «Lo siento.» Su letra. Mi abuelo nunca se quitaba ese reloj.\n\nRasco un poco de la mancha con el borde de la uña y la envuelvo en un papel. También paso un paño limpio por la correa, por si hay algo más que mis ojos no ven. Lo meto todo en un sobre y lo dirijo a un laboratorio de la capital. Conozco a alguien allí que hace análisis forenses para casos pequeños. Le pediré que busque sangre, huellas, lo que sea.\n\nNo sé si está vivo. No sé si he encontrado una prueba o una despedida. Pero sé que mi abuelo tenía razón. Y que todo esto es más grande de lo que imaginaba.\n\nMañana iré al gimnasio. Sandra asegura que tiene algo importante — las mismas transferencias sin autorizar. Si ella también está en el patrón, el círculo se cierra."}
			],
			"clue": "Carlos tiene una carpeta «2147 — Especial» con material de embalaje y la instrucción «No facturar» con destino a Puerto 04. Dice que es un cliente del polígono que paga en efectivo. Pero además, entre los papeles, encontré las notas de vigilancia de mi abuelo. Semanas anotando movimientos en el almacén del polígono.\n\nY el reloj apareció en la puerta de la pastelería de Sara. Parado a las 3:47. Con una mancha oscura en la correa. Una nota: «Lo siento.» Su letra.\n\nNo sé si está vivo. No sé si ha muerto. Solo sé que alguien lo dejó para que yo lo encontrara.",
			"tipo": "documento"
		},
		6: {
			"npc_id": "sandra",
			"scenes": [
				{"speaker": "Narrador",
				"text": "El gimnasio huele a desinfectante y a suelo limpio. Las colchonetas están enrolladas, las pesas alineadas. Todo en su sitio. Sandra está en la recepción, pasando un paño por el mostrador. Es una mujer de movimientos precisos, ninguno gratuito.\n\n—Pasa —dice sin dejar de limpiar—. Rosa me dijo que vendrías.\n\nDeja el paño y te mira directamente. Sin rodeos.\n\n—Necesito que lleves mis cuentas. Pero no es por la contabilidad. Es por esto.\n\nDesliza un extracto bancario sobre el mostrador."},
				{"speaker": "Sandra",
				"text": "Señala una línea del extracto con el dedo.\n\n—Cada trimestre, desde hace dos años, sale una transferencia de 300€ que yo no autoricé. El concepto pone «fondo común». El destinatario empieza por P04.\n\n—¿Y el banco?\n\n—Autorizada con mi firma electrónica. —Se cruza de brazos—. Pero yo no la firmé.\n\nTe quedas mirando la cifra. 300€. Cada trimestre. Como un reloj.\n\n—No soy la única —dice Sandra—. He hablado con Rosa. Con Don Emilio. Con Sara, la pastelera. Todos tenemos la misma transferencia. Misma cantidad. Misma fecha. Mismo destinatario.\n\n—¿Todos?\n\n—Todos. Alguien está usando el pueblo entero como cajero automático.",
				"choices": [
					{"text": "Esto es un desvío sistemático.",
					"result": "Sandra asiente. Una sola vez.\n\n—Exacto. No es un error. Es un patrón. 300€ de cada comercio. Cada trimestre. Si multiplicas...\n\n—...es un sueldo.\n\n—Exacto. El sueldo de alguien.",
					"speaker": "Sandra",
					"add_clue": "sandra_fondo_comun",
					"add_clue_text": "Sandra descubrió transferencias trimestrales de 300€ no autorizadas desde su gimnasio. Misma cantidad en todos los comercios. Mismo destinatario: P04. El patrón es claro: alguien está usando sus cuentas como fuente de ingresos paralelos.",
					"add_relation": {"npc": "sandra", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "Déjame ver todos los extractos.",
					"result": "Sandra abre un cajón y saca una carpeta con los últimos dos años de extractos. Hoja por hoja, la misma transferencia aparece cada tres meses, como un latido.\n\n—Llevo dos años queriendo saber quién. —Cierra la carpeta—. Y por qué.",
					"speaker": "Sandra",
					"add_relation": {"npc": "sandra", "delta": 1}},
					{"text": "Puede ser un error del banco.",
					"result": "Sandra te mira sin parpadear.\n\n—¿Transferencias idénticas durante dos años, en ocho cuentas distintas, todas con el mismo concepto y el mismo destinatario? —Pausa—. Eso no es un error. Es una nómina.",
					"speaker": "Sandra",
					"peligro_points": 1}
				]},
				{"speaker": "Sandra",
				"text": "Guardas el extracto en tu bolsillo. Sandra se apoya en el mostrador.\n\n—He estado hablando con Sara, la pastelera. —Baja la voz—. Ella está coordinando a los comerciantes. Anotando nombres, fechas, cantidades. Dice que si alguien puede seguir el rastro, eres tú.\n\n—¿Por qué ella?\n\n—Porque es metódica. Y porque no tiene miedo. —Pausa—. Todavía.

Se recoge el pelo en una coleta. Un gesto seco, de quien toma una decisión.

—Mira. Sara quiere quemar el polígono. Y yo la entiendo. Pero si hacemos ruido antes de tiempo, el banco corta las líneas de crédito y mi gimnasio quiebra antes de que la policía mueva un dedo. —Te mira—. Dame números fríos. No mítines."},
				{"speaker": "Sandra",
				"text": "Te despides en la puerta del gimnasio. Sandra se queda mirando el extracto, como si las cifras pudieran reordenarse con la fuerza de su mirada.\n\n—¿Sabes lo que me dijo tu abuelo la última vez que vino? —pregunta de repente.\n\nNiega.\n\n—«Sandra, si alguna vez ves algo que no cuadre, no lo ignores. Las cuentas no mienten. Las personas, a veces. Los números, nunca.»\n\nSe vuelve hacia el interior del gimnasio.\n\n—No los ignoré."},
				{"speaker": "",
				"text": "Salgo del gimnasio con el extracto en el bolsillo. 300€ de cada comercio. Cada trimestre. Como un peaje que alguien cobra sin pedir permiso.\n\nRosa tenía P-042. Sandra tiene la misma transferencia. Don Emilio también. Todos pagando al mismo destino: P04.\n\nEl patrón ya no es una sospecha. Es un mapa. Cada comercio es un punto. Y todos los puntos llevan al mismo sitio.\n\nEl análisis del reloj de mi abuelo sigue en proceso. Estos estudios llevan tiempo. Pero mientras espero, sigo con lo que tengo delante.\n\nLa pregunta ya no es «quién». La pregunta es «cómo». Cómo acceden a las cuentas. Cómo autorizan las transferencias. Cómo llevan dos años sin que nadie lo note.\n\nSara está coordinando a los comerciantes. Dice que se están organizando. Eso significa que la investigación ya no es solo mía.\n\nMañana iré a la granja. Roberto ha dejado dicho que su sistema fue manipulado desde fuera. Una IP externa. Quiere que la vea."}
			],
			"clue": "Sandra descubrió transferencias trimestrales de 300€ que nadie autorizó. Todos los comercios tienen la misma: mismo importe, misma fecha, mismo destinatario (P04). Ella ya ha hablado con Sara, que está coordinando a los comerciantes. El patrón ya no es una sospecha: es un mapa. Alguien está usando el pueblo entero como fuente de ingresos paralelos.",
			"tipo": "testigo"
		},
		7: 		{
			"npc_id": "roberto",
			"scenes": [
				{"speaker": "Narrador",
				"text": "La granja huele a heno y a gasoil, pero la oficina de Roberto es una burbuja de orden: pantallas alineadas, archivadores etiquetados, una pizarra blanca con anotaciones de cosecha. Roberto está sentado frente a dos monitores, comparando columnas de números.\n\n—Pasa —dice sin mirarte—. Dame un segundo.\n\nSigue tecleando un momento, luego gira la silla.\n\n—Sandra me habló de ti. Y Sara también. Dicen que encuentras lo que otros no ven. —Señala la pantalla—. Pues tengo algo que no veo yo."},
				{"speaker": "Roberto",
				"text": "Gira el monitor para que veas la pantalla.\n\n—Llevo veinticinco años modernizando esta granja. Tengo registro digital y manual. Todo debería coincidir. —Pasa una hoja impresa—. Pero desde hace un año, los lotes tienen fechas de salida anteriores a la fecha de entrada. En digital. Y en papel.\n\n—¿Los dos sistemas?\n\n—Los dos. —Te mira—. Y yo nunca cometo el mismo error dos veces. Y menos en dos sistemas distintos.",
				"choices": [
					{"text": "Enséñame los registros completos.",
					"result": "Roberto abre el programa de gestión y te muestra el histórico. Lote tras lote, el patrón es el mismo: las salidas aparecen registradas antes que las entradas. Como si el tiempo hubiera ido al revés.\n\n—Esto no es un error —dice—. Es una manipulación. Alguien entró en el sistema y cambió las fechas. La pregunta es quién.",
					"speaker": "Roberto",
					"add_clue": "roberto_manipulacion",
					"add_clue_text": "Roberto tiene registro digital y manual. Ambos muestran fechas de salida anteriores a las de entrada. No es un error — es una manipulación externa. Alguien entró en su sistema y alteró los registros.",
					"add_relation": {"npc": "roberto", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "¿Seguro que no es un fallo del programa?",
					"result": "Roberto te mira con una paciencia que parece ensayada.\n\n—¿Un fallo que modifica las fechas exactas que coinciden con pedidos a la ferretería? —Pausa—. ¿Durante un año, siempre los mismos lotes? —Niega con la cabeza—. Eso no es un fallo. Es una intención.",
					"speaker": "Roberto",
					"add_relation": {"npc": "roberto", "delta": 1}},
					{"text": "Bueno, son solo fechas. No parece grave.",
					"result": "Roberto se queda callado. Luego abre un cajón y saca una libreta.\n\n—¿Sabes cuánto vale un lote de producto que sale antes de entrar? —Pasa las páginas—. Nada. Porque no existe. Y si no existe, no se paga. Y si no se paga, alguien se lo ha llevado gratis.\n\nCierra la libreta.\n\n—A mí me roban. Y no sé quién.",
					"speaker": "Roberto",
					"peligro_points": 1}
				]},
				{"speaker": "Roberto",
				"text": "Firmáis la cesión. Roberto se levanta y señala un albarán en la pantalla.\n\n—Esto es lo que me hizo empezar a mirar. —Amplía la imagen—. Una anotación de «ajuste de inventario». La hizo Carlos, el de la ferretería, cuando vino a recoger un pedido.\n\n—¿Carlos?\n\n—Sí. Dijo que era rutina. Un ajuste menor. —Pausa—. Desde ese día, las fechas dejaron de coincidir.\n\n—¿Y no le preguntaste?\n\n—Le pregunté. Dijo que era un error del sistema. —Señala la pantalla—. Le creí. Porque ¿quién no confía en Carlos?"},
				{"speaker": "Roberto",
				"text": "Abre un programa de registros del sistema.\n\n—Después de aquel ajuste, empecé a rastrear los accesos remotos. —Señala una dirección IP—. Esta IP aparece en los logs desde la semana en que tu abuelo desapareció. Accediendo a mis servidores desde fuera.\n\n—¿Desde fuera?\n\n—Desde fuera. —Gira la pantalla—. No es un ordenador de la granja. Es una conexión externa. Y ha estado entrando en mi sistema durante un año, modificando registros, reescribiendo fechas. —Pausa—. Sin que yo lo supiera.",
				"choices": [
					{"text": "¿Podemos rastrear esa IP?",
					"result": "Roberto asiente.\n\n—Ya lo intenté. La IP es de un servidor virtual. Alquilado con una tarjeta prepago. —Señala la pantalla—. Pero el servidor físico está en el polígono. A dos calles del almacén de... —Se detiene.\n\n—¿De quién?\n\n—De Gestión Comercial 309 S.L. —Te mira—. Una empresa del polígono. No sé quién está detrás.",
					"speaker": "Roberto",
					"add_clue": "roberto_ip_gomez",
					"add_clue_text": "Roberto rastreó la IP externa que manipuló su sistema. El servidor físico está en el polígono, cerca de un almacén de Gestión Comercial 309 S.L. La IP aparece en los logs desde la semana en que mi abuelo desapareció. Alguien entró en el sistema de Roberto desde allí.",
					"add_relation": {"npc": "roberto", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "Podemos denunciarlo a la policía.",
					"result": "Roberto resopla.\n\n—¿Con qué pruebas? Una IP de un servidor alquilado. Sin nombre. Sin dirección. —Cierra el programa—. La policía de pueblo no va a investigar un servidor en el polígono por unos kilos de producto mal fechados.\n\nTiene razón.",
					"speaker": "Roberto",
					"add_relation": {"npc": "roberto", "delta": 1}},
{"text": "Déjame los logs. Y mira esto.",
"result": "Roberto te pasa un USB. Sacáis el informe del laboratorio de la capital. Roberto lo abre y lo lee en silencio.\n\n—El laboratorio lo confirma —dice—. Es sangre humana. No sé de quién. —Pausa—. Pero si tu abuelo llevaba esto cuando desapareció...\n\nNo termina la frase.\n\n—Y ten cuidado. Si esto tiene que ver con su desaparición... quien lo hizo no va a querer que lo descubras.",
"speaker": "Roberto",
"add_clue": "reloj_tierra_poligono",
"add_clue_text": "Enseñé el reloj de mi abuelo a Roberto. La mancha en la correa es sangre. No sabe de quién. Pero el reloj no estaba en el polígono por casualidad.",
"peligro_points": 1}
				]},
				{"speaker": "Roberto",
				"text": "Te despides en la puerta de la oficina. Roberto se queda mirando la pantalla, los registros abiertos.\n\n—Roberto —dices—. No es culpa tuya.\n\nÉl sonríe. Una sonrisa triste.\n\n—Lo sé. Pero llevo veinticinco años diciendo que mi sistema es a prueba de errores. —Señala la pantalla—. Y resulta que no lo era. Que alguien estuvo dentro durante un año sin que me diera cuenta.\n\n—No podías saberlo.\n\n—No. —Pausa—. Pero debí haberlo sabido."},				{"speaker": "",
				"text": "Cuelgo. Cojo el coche y vuelvo. Quince minutos de carretera vacía, con el teléfono mudo.\n\nLlego. La oficina de Roberto está a oscuras, solo los monitores encendidos. Él sigue ahí, inmóvil frente a la pantalla.\n\n—Se fueron —dice sin volverse—. En cuanto oí tu coche, la conexión se cayó.\n\nRevisamos los registros juntos. El archivo sigue ahí: «Deja de mirar.» Creado hace cuarenta minutos, cuando me fui la primera vez.\n\n—Sabían que estabas conmigo —dice Roberto—. Esperaron a que te fueras.\n\nMe quedo mirando la pantalla. El mensaje no es para él.\n\nEs para mí."},

				{"speaker": "",
				"text": "Salgo de la granja con el USB en el bolsillo. Son casi las tres de la madrugada. El cielo está despejado. Demasiado. Las estrellas se ven como no deberían.\n\nEl sistema de Roberto fue manipulado desde una IP externa. Esa IP aparece en los logs desde la semana en que mi abuelo desapareció. Y el servidor físico está en el polígono, a dos calles de un almacén de Gestión Comercial 309 S.L.\n\nPero hay algo más. Roberto lo confirmó: la IP sigue activa. Alguien sigue entrando en el sistema. ¿Él? ¿O quien lo retiene? ¿O un tercero que ni sabe que esa conexión existe? No tengo ni idea.\n\nEl reloj que apareció en la puerta de Sara no era una despedida. Alguien lo dejó allí para que yo lo encontrara. Para que tuviera miedo. «Lo siento» no era un adiós. Era un aviso de que esto es más grande de lo que imaginaba.\n\nMañana iré a la tienda de música. Julia dice que encontró algo entre las partituras. Algo de mi abuelo."}
			],
			"clue": "Roberto lo ha demostrado con datos: su sistema fue manipulado desde una IP externa. El servidor físico de esa IP está en el polígono, cerca de un almacén de Gestión Comercial 309 S.L. La misma IP aparece en los logs desde la semana en que mi abuelo desapareció. Alguien hizo un «ajuste de inventario» el mismo día en que las fechas empezaron a fallar. Puede que fuera una coincidencia. O puede que no.",
			"tipo": "digital"
		},
		8: {
			"npc_id": "julia",
			"scenes": [
				{"speaker": "Narrador",
				"text": "La tienda de música huele a madera vieja y a papel pautado. Las paredes están llenas de instrumentos: guitarras colgadas, un piano vertical en la esquina, estanterías de partituras ordenadas por género. Julia está en el taller, ajustando el puente de un violín. Cuando entras, levanta la vista y sonríe.\n\n—Pasa, pasa —dice, dejando el violín—. Roberto me habló de ti. Y Sara también. Dice que estás encontrando cosas que llevaban años escondidas."},
				{"speaker": "Julia",
				"text": "Se limpia las manos en un paño y te lleva a la trastienda. Allí, entre cajas de cuerdas y libros de solfeo, hay un montón de sobres y papeles.\n\n—No solo vendo instrumentos —dice—. La gente me deja cosas. Cartas, partituras, cuadernos. Como si la música fuera una excusa para confiarme lo que no se atreven a decir en voz alta.\n\nRebusca entre los papeles y saca un sobre amarillento.\n\n—Esto apareció hace meses. Sin remitente. —Te lo tiende—. Dentro pone: «Para el contable.»",
				"choices": [
					{"text": "Ábrelo. Vamos a ver qué dice.",
					"result": "Julia abre el sobre. Dentro hay una hoja doblada, escrita a mano. Pero no es una carta — es una nota corta: «07-2147-309 = M-309-07. Puerto 04. Reexpedir.»\n\nLas cifras te golpean. 2147. 309. Puerto 04. Todas las piezas que has ido encontrando, escritas en una sola línea.\n\n—¿Reconoces la letra? —pregunta Julia.\n\nY entonces lo ves. Es la caligrafía de tu abuelo.",
					"speaker": "Julia",
					"add_clue": "julia_nota_abuelo",
					"add_clue_text": "Julia encontró una nota de mi abuelo escondida en una partitura de Chopin: «07-2147-309 = M-309-07. Puerto 04. Reexpedir.» Es la ecuación completa del sistema espejo. Mi abuelo descifró el código antes de desaparecer y lo escondió donde sabía que alguien lo encontraría.",
					"add_relation": {"npc": "julia", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "¿Por qué me lo das a mí?",
					"result": "—Porque está dirigida al contable. —Pausa—. Y porque Roberto me dijo que estás encontrando cosas que otros no ven. —Te mira—. Además... tu abuelo venía mucho aquí. Compraba partituras. Hablábamos de música. De números. Decía que la música y la contabilidad eran lo mismo: ritmo y armonía.",
					"speaker": "Julia",
					"add_relation": {"npc": "julia", "delta": 1}},
					{"text": "Esto no demuestra nada.",
					"result": "Julia guarda la nota en el sobre, despacio.\n\n—Puede. —Cierra el sobre—. Pero tu abuelo no la escondió para que nadie la encontrara. La escondió para que alguien la encontrara en el momento adecuado. —Te devuelve el sobre—. Ese momento es ahora.",
					"speaker": "Julia",
					"peligro_points": 1}
				]},
				{"speaker": "Julia",
				"text": "Te quedas mirando la nota. 07-2147-309 = M-309-07. El abuelo descifró el código antes de desaparecer. Todo el sistema espejo, resumido en una línea, escrito de su puño y letra.\n\n—¿Dónde la encontraste? —preguntas.\n\nJulia señala una estantería.\n\n—Dentro de una partitura de Chopin. La Balada núm. 1. —Sonríe—. Tu abuelo la compró una semana antes de desaparecer. Dijo que era para un regalo. Nunca supe para quién era. —Pausa—. Aunque ahora que lo pienso... tu abuelo decía que la Balada núm. 1 tenía un motivo que se repetía como un espejo. Un tema, su eco, y un retorno. Como las facturas que dices que investigas. —Sonríe—. Creo que sabía lo que hacía al esconderla ahí."},
				{"speaker": "Julia",
				"text": "—Hay algo más —dice Julia, bajando la voz—. Carlos vino a la tienda hace unos días. Preguntó si había visto cartas o papeles raros. Dijo que era por un cliente. —Pausa—. Pero nunca antes había preguntado por mis papeles.",
				"choices": [
					{"text": "¿Carlos preguntó por esto?",
"result": "Julia asiente.\n\n—Sí. Y se puso nervioso cuando le dije que no había visto nada. —Se encoge de hombros—. Puede que fuera casualidad. Pero no creo en las casualidades desde que empecé a encontrar cosas raras en las cuentas de la tienda.\n\n—Antes de irme, saco el papel de la nota del reloj. Julia lo examina con atención. —Este papel es de una libreta que vendo. No muchas. Hace un par de semanas vendí una. —Me devuelve el papel—. No recuerdo a quién.",
"speaker": "Julia",
"add_clue": "julia_carlos_pregunta",
"add_clue_text": "Carlos preguntó en la tienda de Julia por cartas y papeles raros. Dijo que era por un cliente. Pero Julia nunca le había visto interesado por su correspondencia. El papel de la nota del reloj es de una libreta que Julia vende. Hace un par de semanas vendió una, pero no recuerda a quién.",
"add_relation": {"npc": "julia", "delta": 2},
"peligro_points": 0,
"advance_quest_stage": true},
					{"text": "No le des importancia. Será casualidad.",
					"result": "Julia te mira.\n\n—Como quieras. —Guarda la nota—. Pero si Carlos está preguntando por lo mismo que encontró tu abuelo... no creo que sea para devolverlo a su dueño.",
					"speaker": "Julia",
					"peligro_points": 1},
					{"text": "Gracias por guardarla. Ha sido clave.",
					"result": "Julia sonríe. Por primera vez en la conversación, parece relajada.\n\n—No sabía qué era cuando la encontré. Pero algo me dijo que no la tirara. —Señala la estantería de partituras—. La música enseña a esperar el momento adecuado.",
					"speaker": "Julia",
					"add_relation": {"npc": "julia", "delta": 1}}
				]},
				{"speaker": "Julia",
				"text": "Guardas la nota en tu bolsillo, junto con las demás piezas del puzzle. Julia te acompaña a la puerta.\n\n—He perdido clientes esta semana —dice de repente—. La gente tiene miedo. No saben de qué, pero lo notan. —Se apoya en el marco—. Pero contigo... contigo siento que alguien está haciendo lo que hay que hacer.\n\n—Gracias, Julia.\n\n—Gracias a ti. —Sonríe—. Por seguir el ritmo."},
				{"speaker": "",
				"text": "Salgo de la tienda con la nota del abuelo en el bolsillo. 07-2147-309 = M-309-07. Puerto 04. Reexpedir.\n\nTodo el sistema, escrito de su puño y letra. Él descifró el código. Vio cómo las facturas espejo (2147), las cuentas puente (309) y la ruta física (Puerto 04) se conectaban. Y escribió la ecuación para que alguien más la encontrara.\n\nCarlos preguntó por ella. Quiere recuperarla. Eso significa que sabe que existe. Y que sabe que alguien la encontró.\n\nMañana iré al restaurante japonés. Laura dijo que recibe pagos del fondo común. Y que alguien le ofreció «protección» a cambio de silencio."}
			],
			"clue": "Julia encontró una nota de mi abuelo escondida en una partitura de Chopin: «07-2147-309 = M-309-07. Puerto 04. Reexpedir.» Es la ecuación completa del fraude: las facturas espejo (2147), las cuentas puente (309) y la ruta física (Puerto 04). Mi abuelo descifró el código antes de desaparecer y lo escondió para que alguien lo encontrara. Además, Carlos ha estado preguntando por esa nota.",
			"tipo": "documento"
		},
		9: {
			"npc_id": "laura",
			"scenes": [
				{"speaker": "Narrador",
				"text": "El restaurante japonés está en una calle tranquila. Dentro huele a miso y a salsa de soja. Laura está detrás de la barra, enrollando makis con movimientos precisos. Es joven, tendrá treinta y pocos. Lleva un delantal blanco y una sonrisa que llega a los ojos.\n\n—Moshi moshi —dice al verte entrar—. Pasa, siéntate. Te he preparado algo.\n\nTe sirve un plato de sushi y se sienta frente a ti.\n\n—Llevo cinco años aquí. Soy mitad japonesa, mitad española. Llegué buscando un hogar. Y lo encontré. —Pausa—. Pero hay algo que no entiendo de mis cuentas."},
				{"speaker": "Laura",
				"text": "Saca una carpeta de debajo de la barra.\n\n—Julia me dijo que habías encontrado una carta de tu abuelo. Y Sara, que estás siguiendo un rastro. —Abre la carpeta—. Creo que este rastro pasa por aquí.\n\nTe pasa un extracto bancario.\n\n—Cada mes recibo 200€ de una «Asociación Cultural Puerto 04». No los pedí. Pero si no los gasto, desaparecen. Como si el dinero no fuera mío.\n\n—¿Puerto 04? —preguntas, con el corazón latiendo más rápido.\n\n—Sí. —Te mira—. Lo conoces, ¿verdad?",
				"choices": [
					{"text": "Puerto 04 no existe. Es una tapadera.",
					"result": "Laura asiente lentamente.\n\n—Eso me temía. —Cierra la carpeta—. La asociación no tiene web, no tiene sede, no tiene actividad cultural. Solo una cuenta bancaria. Y esa cuenta me paga el alquiler cada mes.\n\n—¿Y quién la gestiona?\n\n—No lo sé. Pero hace unos días vino un hombre. Dijo que podía «protegerme» si no hablaba de ciertos pagos. —Pausa—. Le dije que no necesitaba protección.",
					"speaker": "Laura",
					"add_clue": "laura_asociacion_puerto04",
					"add_clue_text": "Laura recibe 200€/mes de la «Asociación Cultural Puerto 04», que no existe. Es una cuenta bancaria fantasma que paga su alquiler. Un hombre le ofreció «protección» a cambio de silencio.",
					"add_relation": {"npc": "laura", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "Ese dinero es del fondo común. Está lavado.",
					"result": "Laura frunce el ceño.\n\n—¿Lavado? —Repite la palabra como si la probara—. ¿Quieres decir que el dinero que paga mi alquiler es robado?\n\n—No robado. Desviado. De los comercios del pueblo. Y lo están haciendo pasar por donaciones culturales para que parezca legal.\n\nLaura se queda en silencio un largo rato. Luego asiente.\n\n—Eso explica por qué querían que me callara.",
					"speaker": "Laura",
					"add_relation": {"npc": "laura", "delta": 1}},
					{"text": "Si dejas de recibirlo, pierdes el restaurante.",
					"result": "Laura te mira fijamente.\n\n—Lo sé. —Se levanta y va a la cocina. Vuelve con más sushi—. Pero si me callo, pierdo algo más importante. —Te sirve—. Mi tranquilidad.",
					"speaker": "Laura",
					"peligro_points": 2}
				]},
				{"speaker": "Laura",
				"text": "Cenáis en silencio durante un rato. El restaurante está vacío. Laura mira por la ventana.\n\n—Lo peor no es que me paguen con dinero sucio —dice de repente—. Lo peor es que necesito ese dinero. Si deja de llegar, no puedo pagar el alquiler. Y si cierro, Takeshi y Yuki se quedan sin trabajo.\n\n—¿Y ellos lo saben?\n\n—No. —Niega con la cabeza—. Pero lo intuyen. El pueblo entero lo intuye."},
				{"speaker": "Laura",
				"text": "—Hay algo más —dice Laura, bajando la voz—. La semana pasada vino un repartidor. —Pausa—. Dejó un sobre sin remitente. Preguntó por la Sra. Chen, la del bazar. Dijo que si había visto paquetes raros en su tienda.\n\n—¿Y qué le dijiste?\n\n—Que no había visto nada. —Te mira—. Mentí. Porque la Sra. Chen me enseñó unas cajas que había recibido. Con etiquetas EXPORT. Y con un código: 07-2147-A.",
				"choices": [
					{"text": "Alguien está cubriendo sus huellas.",
					"result": "Laura asiente.\n\n—Eso creo yo también. —Aprieta los palillos—. Y si preguntan por la Sra. Chen, significa que alguien más está a punto de descubrirlo.",
					"speaker": "Laura",
					"add_clue": "laura_repartidor_chen",
					"add_clue_text": "Un repartidor preguntó a Laura por la Sra. Chen y por paquetes con etiquetas EXPORT. No sabemos de parte de quién va. Quiere saber quién ha visto las cajas con el código 07-2147-A.",
					"add_relation": {"npc": "laura", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "No te metas. Deja que la investigación siga su curso.",
					"result": "Laura te sostiene la mirada.\n\n—Demasiado tarde. Ya estoy metida. —Sonríe, pero la sonrisa es triste—. Desde que recibí el primer pago de la asociación fantasma.",
					"speaker": "Laura",
					"peligro_points": 1},
					{"text": "Si alguien te presiona, avísame.",
					"result": "Laura asiente despacio.\n\n—Lo haré. —Pausa—. Takeshi y Yuki no saben nada de esto. Si pasa algo, quiero que ellos estén fuera.",
					"speaker": "Laura",
					"add_relation": {"npc": "laura", "delta": 1}}
				]},
				{"speaker": "Laura",
				"text": "Termináis de cenar. Laura recoge los platos con movimientos lentos, como si quisiera alargar el momento.\n\n—Llegué aquí sin conocer a nadie —dice—. Y ahora tengo a todo el pueblo mirándome. —Te sonríe—. Pero también tengo a todo el pueblo cuidándome. —Pausa—. Eso es más de lo que tenía antes."},
				{"speaker": "",
				"text": "Salgo del restaurante con el estómago lleno y la cabeza a punto de estallar.\n\nLa «Asociación Cultural Puerto 04» es una fachada. Una cuenta bancaria que recibe dinero del fondo común y lo distribuye como «subvenciones culturales». El dinero entra sucio y sale limpio.\n\nHe visto los carteles clavados en las farolas del pueblo desde que llegué. «Exposición de Acuarela», «Taller de Teatro para Adultos», «Jornadas de Historia Local». Todos con el mismo logotipo, la misma tipografía, el mismo aire de cosa oficial que nadie cuestiona. Pero nunca he visto a nadie entrar en esas exposiciones. Nunca he oído a nadie hablar de los talleres. Los carteles aparecen una semana antes, cuelgan el tiempo justo, y desaparecen como si alguien los retirara en cuanto oscurece. Como si lo importante no fuera que la gente fuera, sino que hubiera un gasto que justificar.\n\nLaura es una beneficiaria sin saberlo. Y alguien está preguntando por la Sra. Chen. Quiere saber quién ha visto las cajas con etiquetas EXPORT.\n\nEl dinero sale de los comercios, pasa por una cuenta intermedia, se convierte en mercancía en Puerto 04, y vuelve como subvención cultural. Todo conectado. Todo diseñado. Pero aún no veo el rostro del que mueve los hilos.\n\nY en el centro de todo, el 2147. El código que mi abuelo descifró.\n\nMañana iré al bazar. La Sra. Chen dice que ha recibido mercancía que no pidió. Con etiquetas EXPORT. Y con el mismo código."}
			],
			"clue": "Laura recibe 200€/mes de la «Asociación Cultural Puerto 04», una cuenta fantasma que lava el dinero del fondo común y lo distribuye como subvenciones. Un hombre le ofreció «protección» a cambio de silencio. Alguien ha estado preguntando por la Sra. Chen y por cajas con etiquetas EXPORT, pero Laura no sabe quién. El dinero de los comercios entra en Puerto 04, se lava, y vuelve como donaciones. El rastro se borra en la misma puerta.",
			"tipo": "testigo"
		},
		10: {
			"npc_id": "sra_chen",
			"scenes": [
				{"speaker": "Narrador",
				"text": "El bazar de la Sra. Chen es un laberinto de estanterías: desde linternas hasta fideos instantáneos. Todo ordenado con una precisión que solo treinta años de oficio pueden dar.\n\nLa Sra. Chen está en la trastienda, abriendo cajas con un cúter. Cuando entras, levanta la vista.\n\n—Así que tú eres el nieto del contable. —Deja el cúter—. Laura me habló de ti."},
				{"speaker": "Sra. Chen",
				"text": "Se seca las manos en el delantal y te señala una silla.\n\n—Treinta años en este negocio. Treinta años importando. Nunca un problema. —Abre un cajón y saca una carpeta—. Hasta ahora.\n\nAbre la carpeta. Hay facturas de material de embalaje a su nombre que ella no pidió.\n\n—Mira el código —dice—. 07-2147-A.",
				"choices": [
					{"text": "Ese código aparece en todas las piezas.",
					"result": "La Sra. Chen asiente con calma.\n\n—Lo sé. He hablado con Laura y con Sara. Alguien está usando mi nombre para traer material que no llega a mi tienda. Llega, se reetiqueta, y se va.",
					"speaker": "Sra. Chen",
					"add_clue": "chen_etiquetas_export",
					"add_clue_text": "La Sra. Chen recibe mercancía que no pidió con código 07-2147-A: etiquetas EXPORT y material de embalaje que entran a su nombre pero nunca llegan a la tienda.",
					"add_relation": {"npc": "sra_chen", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "¿Ha visto a alguien sospechoso?",
					"result": "Viene un repartidor. Cada mes. Deja cajas y se va. Siempre en efectivo. No sé de parte de quién viene.",
					"speaker": "Sra. Chen",
					"add_relation": {"npc": "sra_chen", "delta": 1}},
					{"text": "Esto es grave. Debería denunciarlo.",
					"result": "Mi familia en China depende del dinero que envío cada mes. Si esto me cuesta el negocio, ellos pagan las consecuencias.",
					"speaker": "Sra. Chen",
					"peligro_points": 1}
				]},
				{"speaker": "Sra. Chen",
				"text": "Saca un albar\u00e1n con un sello rojo.\n\n\u2014Lleva un sello EXPORT. Pero esta mercanc\u00eda nunca sali\u00f3 del pa\u00eds. \u2014Pausa\u2014. Es falso.\n\n\u2014\u00bfQui\u00e9n tiene acceso a sus facturas?\n\n\u2014Tu abuelo. \u2014Pausa\u2014. \u00c9l llevaba mis cuentas desde que abr\u00ed el bazar. Treinta a\u00f1os. Nunca un error, nunca un retraso.\n\n\u2014Unos meses antes de que tu abuelo desapareciera, lleg\u00f3 un hombre diciendo que era inspector de Hacienda. Destinado a revisar las subvenciones del pol\u00edgono. Mostr\u00f3 una placa y todo. \u2014Pausa\u2014. Tu abuelo se puso tenso. No dijo nada, pero yo lo vi.\n\n\u2014Me dijo que esas facturas eran \u00abgastos de gesti\u00f3n\u00bb. Que no me preocupara.\n\n\u2014Cuando tu abuelo desapareci\u00f3, el inspector sigui\u00f3 viniendo unos d\u00edas. Luego dej\u00f3 de venir, justo cuando empezaste a hacer preguntas por el pueblo. No volv\u00ed a verlo. No s\u00e9 qui\u00e9n era. No s\u00e9 si era de Hacienda de verdad. Solo s\u00e9 que mientras estuvo, tuve miedo de preguntar. —Baja la voz, casi un susurro—. Y una vez me dijo: «Señora Chen, su familia en China depende de que las cuentas estén en orden. Sería una pena que un error de comunicación cortara el envío este mes.»"},
				{"speaker": "Sra. Chen",
				"text": "—Toma. Llevátelo todo. —Te tiende la carpeta—. Tu abuelo no se merecía esto.",
				"choices": [
					{"text": "Lo encontraré. Se lo debo.",
					"result": "Buena respuesta. Cuando lo encuentres, diles que la Sra. Chen no olvida. Treinta años enseñan más que los números.",
					"speaker": "Sra. Chen",
					"add_relation": {"npc": "sra_chen", "delta": 2}},
					{"text": "No prometo nada. Pero lo intentaré.",
					"result": "Eso es más de lo que la mayoría promete. Buena suerte.",
					"speaker": "Sra. Chen",
					"peligro_points": 1},
					{"text": "Su familia está a salvo si usted no calla.",
					"result": "La Sra. Chen te mira un largo rato.\n\n—Treinta años mandando dinero a casa. —Se toca el pecho—. Ellos no saben nada de esto. Y prefiero que siga así.",
					"speaker": "Sra. Chen",
					"add_relation": {"npc": "sra_chen", "delta": 1}}
				]},
				{"speaker": "",
				"text": "Salgo del bazar con la carpeta bajo el brazo. El material de embalaje llega al bazar con código 07-2147-A, se etiqueta como EXPORT con un sello falso, y se reexpide. La mercancía nunca sale del país. Y la gestoría que llevaba sus cuentas era la misma que llevaba las de mi abuelo.\n\nLa Sra. Chen le creyó. Pero un inspector de Hacienda no corrige facturas para ocultar fraudes. Ese hombre no era de Hacienda. Tenía una placa falsa y acceso a todo. Llegó antes de que mi abuelo desapareciera. Y mi abuelo lo supo.\n\nY si la gestoría tuvo acceso a las cuentas de la Sra. Chen... también tuvo acceso a las mías.\n\nLlego a casa. La oficina está en silencio. Pero algo no encaja. Paso la mano por la lámpara del escritorio — el metal está caliente. Alguien la encendió hace poco. Miro la silla: no está encajada bajo la mesa como la dejé. Está girada, como si se hubieran levantado con prisas.\n\nReviso el escritorio. Nada fuera de lugar. Los cajones, cerrados. Los documentos, en su sitio. Pero entonces lo veo: en el blíster, junto al tintero, una gota de tinta azul. Fresca. Paso el dedo y se embarra. No es una corrección — es una gota que cayó al cerrar el bolígrafo.\n\nPaso la mano por el marco de la ventana de la cocina. La madera está marcada. Pequeñas hendiduras repetidas en el mismo sitio. Como si alguien hubiera estado entrando así durante meses.\n\nMe agacho para abrir el cajón secreto del escritorio — el que el abuelo me enseñó la primera semana. Está entreabierto. Dentro, solo el hueco. El Libro Diario original de 2019 no está. El del recibo 2147.\n\nMeto la mano hasta el fondo del cajón — más adentro de lo que nunca había llegado. Siempre había sacado el libro sin explorar el final. Mis dedos rozan algo. Papel.\n\nUn sobre. Encajado al fondo, donde el libro lo ocultaba todo este tiempo. El ladrón lo robó a oscuras y no lo vio.\n\nLa letra del sobre es la de mi abuelo.\n\nVuelvo a leer la carta dos veces. Habla de un envío, de un amigo fuera del pueblo, de un seguro que dejó preparado. Necesito ayuda para entenderlo. Mañana iré a ver a Héctor y Natalia. Ellos entienden de datos y de rastrear señales."}
			],
			"clue": "La Sra. Chen recibió mercancía no solicitada con código 07-2147-A: etiquetas EXPORT falsas y material de embalaje. Alguien usó su bazar para reetiquetar productos. Alguien se hizo pasar por inspector de Hacienda para acceder a las cuentas del polígono. Llegó meses antes de la desaparición del abuelo. La Sra. Chen le creyó. Treinta años de negocio impecable, manchados por un fraude que no es suyo.",
			"tipo": "documento"
		},
		11: {
			"npc_id": "hector_laura",
			"scenes": [
				{"speaker": "Narrador",
				"text": "La huerta de Héctor y Natalia no es una granja tradicional — es una nave con oficina, pantallas y estanterías de servidores. Héctor está frente a un monitor, Natalia revisa una tablet. Los dos son jóvenes, treinta y tantos, y se nota que trabajan juntos: se pasan los datos sin mirar, como un equipo que lleva años sincronizado.\n\n—Pasa —dice Héctor sin apartar la vista de la pantalla—. La Sra. Chen nos dijo que llegabas.\n\nNatalia levanta la tablet.\n\n—Y tenemos algo que creo que estabas esperando."},
				{"speaker": "Héctor",
				"text": "Gira el monitor para que veas un gráfico de rutas.\n\n—Todo nuestro negocio son datos. Cada envío tiene un código, una ruta, un destino. —Amplía el gráfico—. Y los datos muestran algo que no nos gusta.\n\nSeñala la pantalla. Una línea roja marca la ruta de un envío: sale de la huerta, pasa por un punto intermedio, y llega al destino. El punto intermedio está marcado como «Almacén — Ferretería Local».\n\n—Nuestros envíos pasan por la ferretería sin nuestro consentimiento. —Te mira—. Y llevan así más de un año.",
				"choices": [
					{"text": "Esa ruta la conozco. Acaba en Puerto 04.",
					"result": "Héctor y Natalia se miran.\n\n—Exacto —dice Natalia—. Todos los envíos desviados acaban en Puerto 04. Allí se reetiquetan y vuelven a entrar como importación. —Pasa la tablet—. Hemos rastreado los códigos. El 07-2147-A aparece en cada uno.",
					"speaker": "Héctor",
					"add_clue": "hector_ruta_completa",
					"add_clue_text": "Héctor y Natalia han rastreado cada envío desviado. Ruta completa: salen de la huerta, se redirigen a la ferretería de Carlos, se reetiquetan como M-309-07, salen por Puerto 04 y vuelven como importación con sello 07-2147-A. El código 07-2147-A aparece en cada envío.",
					"add_relation": {"npc": "hector_laura", "delta": 2},
					"peligro_points": 0,
					"advance_quest_stage": true},
					{"text": "¿Habéis hablado con Carlos?",
					"result": "—Sí —dice Héctor, con un dejo de frustración—. Dice que es error del transportista. —Abre otro gráfico—. Pero el transportista dice que las órdenes vinieron de la ferretería. —Se encoge de hombros—. Alguien miente.",
					"speaker": "Natalia",
					"add_relation": {"npc": "hector_laura", "delta": 1}},
					{"text": "Podríais iros a la ciudad con estos datos.",
					"result": "Natalia resopla.\n\n—Podríamos. —Mira a Héctor—. Pero no vamos a hacerlo. —Te mira—. Este es nuestro pueblo ahora. Hemos construido esto aquí. Si nos vamos, ellos ganan. Y nosotros perdemos algo más que un negocio.",
					"speaker": "Natalia",
					"peligro_points": 1}
				]},
				{"speaker": "Héctor",
				"text": "Héctor abre un archivo con la línea temporal completa.\n\n—Mira esto. —Señala una fecha—. El primer desvío ocurrió el mismo día en que tu abuelo desapareció. —Pausa—. No es una coincidencia. Alguien esperó a que él no estuviera para empezar a mover mercancía a gran escala.\n\n—¿Y Carlos?\n\n—Carlos no para de llamar al transportista. —Abre otro registro—. He visto las facturas. Paga más por las rutas desviadas que por las normales. Como si quisiera que el dinero extra se viera."},
				{"speaker": "Natalia",
				"text": "—Hay una cosa más —dice Natalia, pasando la tablet—. Entre todos los envíos desviados, hay uno que no sigue el patrón. —Amplía un punto en el gráfico—. Este fue directo a Puerto 04. Sin pasar por la ferretería.\n\n—¿Directo?\n\n—Directo. Y la etiqueta del envío no es 07-2147-A. —Te pasa la tablet—. Es otra cosa.\n\nMiras la pantalla. La etiqueta dice: «ABUELO — URGENTE».\n\n—¿Qué es esto? —preguntas.\n\n—No lo sabemos. —Natalia niega con la cabeza—. Pero salió de aquí tres días antes de su desaparición. El paquete llegó a su destino, pero venía cifrado. No pudimos abrirlo.",
				"choices": [
					{"text": "Mi abuelo envió algo fuera antes de desaparecer.",
"result": "Héctor asiente.\n\n—Eso parece. —Señala el gráfico—. El paquete llegó cifrado. No pudimos abrirlo. —Pausa—. Pero luego vimos estos accesos raros a tu gestoría. No son tu abuelo. Son otro. Alguien ha estado husmeando tus archivos desde dentro después de que él desapareciera.\n\n—Al cruzar las fechas de esos accesos con el paquete de tu abuelo, el candado se rompió. —Sonríe—. Mira lo que encontramos dentro.\n\nSaca un papel. Un código: L-0-0-0-0-N.\n\n—Y además, el registro de acceso a Puerto 04 la noche del envío marca las 3:47 AM. La misma hora que tu reloj.",
"speaker": "Héctor",
"add_clue": "abuelo_envio_urgente",
"add_clue_text": "Héctor y Natalia descubrieron un envío etiquetado «ABUELO — URGENTE» que salió directo a Puerto 04 tres días antes de la desaparición. El paquete llegó cifrado. Al cruzar los accesos intrusivos a la gestoría con el paquete, Héctor descifró el código L-0-0-0-0-N. Además, el registro de acceso a Puerto 04 muestra una entrada a las 3:47 AM la noche del envío — la misma hora del reloj.",
"add_relation": {"npc": "hector_laura", "delta": 2},
"peligro_points": 0,
"advance_quest_stage": true},
					{"text": "¿Podemos recuperar ese envío?",
					"result": "Natalia niega.\n\n—No. Puerto 04 no tiene registro de salida. Es un almacén fantasma. —Cierra la tablet—. Pero al menos sabemos que existe. Y que tu abuelo lo usó antes de desaparecer.",
					"speaker": "Natalia",
					"add_relation": {"npc": "hector_laura", "delta": 1}},
					{"text": "Si llega el momento, ¿contaré con vosotros?",
					"result": "Héctor y Natalia se miran. Él asiente primero. Luego ella.\n\n—Hemos llegado hasta aquí —dice Natalia—. Sería una lástima no ver el final.",
					"speaker": "Natalia",
					"add_relation": {"npc": "hector_laura", "delta": 1}}
				]},
				{"speaker": "Héctor",
				"text": "Te pasan un USB con todos los datos.\n\n—Aquí tienes la ruta completa —dice Héctor—. Cada envío, cada fecha, cada código. —Te mira—. Es todo lo que tenemos.\n\n—¿Y vosotros? ¿Qué vais a hacer?\n\n—Quedarnos —dice Natalia—. Y esperar. —Sonríe—. Cuando decidas mover ficha, estaremos aquí."},
				{"speaker": "",
				"text": "Salgo de la huerta con el USB en el bolsillo y todas las piezas del puzzle en la cabeza.\n\nEl falso inspector de Hacienda. No era un funcionario. Era el mismo que ha estado entrando en mi oficina durante meses.\n\nHéctor y Natalia han confirmado la ruta completa: los envíos salen, se redirigen a la ferretería de Carlos, se reetiquetan como M-309-07, salen por Puerto 04 y vuelven como importación con sello 07-2147-A. El código que el abuelo descifró en su nota.\n\nY hay algo más. La firma 'F-309' que apareció en varios libros — Héctor dice que intentó seguir el rastro, pero se pierde. Como si alguien dentro de la gestoría hubiera estado ajustando los márgenes para otra persona.\n\nPero también hay otro envío. Uno etiquetado «ABUELO — URGENTE» que salió directo a Puerto 04 tres días antes de su desaparición. Algo que él mismo envió fuera. No sabemos qué es.\n\nY Héctor confirmó algo más: el registro de acceso a Puerto 04 la noche de ese envío marca las 3:47 AM. La misma hora que encontré en el reloj. No sé si es casualidad. Pero las casualidades se están acabando.\n\nPero las casualidades se están acabando.\n\nLa carta de mi abuelo sigue en mi bolsillo. La he leído tantas veces que me la sé de memoria. Habla de una pensión, de alguien que le ayudó, del envío ABUELO — URGENTE. Ese envío es el que Héctor y Natalia han descifrado. El código L-0-0-0-0-N. Todo encaja.\n\nEl falso inspector. El hombre de la placa. Es el mismo que ha estado entrando en mi oficina durante meses. La misma noche que hablé con la Sra. Chen, él entró y se llevó el libro. Y yo estaba a dos calles, sin saberlo.\n\nTodo encaja. La carta de mi abuelo, el código L-0-0-0-0-N, el allanamiento. No se fue lejos. Estuvo en un pueblo vecino, a menos de una hora de aquí. Pero la sangre del reloj y el forcejeo del motel demuestran que no estaba en un retiro pacífico. Estaba huyendo. El Tinta Azul le pisaba los talones. No se escondía para ponerme a prueba. Se escondía para sobrevivir mientras yo descifraba el rastro.Mañana es la semana 12. La última. Tengo todas las piezas. Y ahora sé que él confiaba en mí. No para que las encontrara. Para que hiciera algo con ellas.",
				"add_clue": "libro_diario_robado",
				"add_clue_text": "Alguien entró en la oficina mientras no estaba. La lámpara caliente, la silla girada, una gota de tinta azul fresca. Y el cajón secreto del escritorio, abierto. El Libro Diario original de 2019 —el del recibo 2147— ha desaparecido. No vinieron a trabajar. Vinieron a llevarse lo único que no podían borrar desde su pantalla."},
			],
			"clue": "Héctor y Natalia han rastreado la ruta completa de cada envío desviado durante más de un año. La ruta: salen de la huerta, se redirigen a la ferretería de Carlos, se reetiquetan como M-309-07 en Puerto 04, y se reimportan con sello 07-2147-A. Además, descubrieron un envío etiquetado «ABUELO — URGENTE» con candado digital. Al cruzar los accesos intrusivos a la gestoría con el paquete, descifraron el código L-0-0-0-0-N. La firma 'F-309' aparece en los márgenes de varios libros — el rastro se pierde. Alguien dentro de la gestoría estuvo ajustando cuentas. Ese hilo no se cierra aquí.",
			"tipo": "digital"
		},
		12: {
			"npc_id": null,
			"scenes": [
				{"speaker": "Sistema", "text": "Has llegado a la semana 12. Todas las piezas están sobre la mesa. Es hora de la mesa de trabajo."},
				{"speaker": "Sistema", "text": "Revisa las evidencias que has acumulado durante once semanas. Cada negocio que absorbiste, cada libro contable que revisaste, cada pista que encontraste."},
				{"speaker": "Sistema", "text": "Sabes quién está detrás de Gestión Comercial 309 S.L. Sabes cómo opera el esquema desde 2011. Y sabes que tu abuelo desapareció por decisión propia — te dejó el puzzle para que lo resolveras tú.\n\nAhora tienes que decidir qué haces con lo que has encontrado."}
			],
			"clue": "El esquema de Gestión Comercial 309 S.L. está documentado desde 2011. Tu abuelo lo descubrió en 2019, cosió cada pieza en el sobre 2147, y desapareció para que alguien siguiera su rastro. Ese alguien fui yo. Ahora sé quién está detrás. Y sé que él confió en que llegaría hasta aquí. La decisión es mía.",
			"tipo": "testigo"
		}
	}
	var fallback = {
		"npc_id": null,
		"scenes": [
			{"speaker": "Teléfono", "text": "El teléfono suena... nadie contesta."}
		],
		"clue": ""
	}
	return events.get(week, fallback)

static func get_sunday_data(week: int) -> Dictionary:
	var data = {
		1: {
			"npc_id": "don_emilio",
			"title": "El recibo 2147",
			"pages": [
				{"text": "[i]Abres el cuaderno de contabilidad de la panadería. Es de tapa dura, de esos que ya no se fabrican. Las páginas están amarillas por el tiempo, pero la escritura es firme, clara, casi perfecta — tu abuelo ponía el mismo cuidado en sus números que en sus palabras.[/i]\n\nEn la primera página, una nota pegada con celo, escrita con bolígrafo azul: [i]«Para el que venga. Cada página cuenta una historia. No todas son verdad.»[/i]\n\nLa fecha es de tres meses antes de que desapareciera. Sabía que alguien vendría."},
				{"text": "Revisas el libro de proveedores. La ferretería aparece religiosamente cada mes: harina, levadura, sal, manteca. Compras normales de una panadería. Todo en orden.\n\nPero una entrada te detiene. Es de las últimas que anotó tu abuelo antes de irse.\n\n[i]«Recibo 2147 — Ferretería Local — 120€ — Entrega a El Horno.»[/i]\n\nEl número está subrayado tres veces. Al lado, una anotación: [i]«Pagado: 120€. Registrado: 100€. ¿Dónde van los otros 20?»[/i]\n\nTu abuelo no escribía preguntas retóricas en los libros. Si lo anotó, era porque ya sabía la respuesta."},
				{"text": "Pasas el dedo por la anotación. La tinta está ligeramente hundida en el papel — apretó el bolígrafo con fuerza cuando escribió esto. No era una nota al margen. Era una acusación contenida.\n\nBuscas la factura original. Está en una carpeta aparte, marcada con una pegatina roja donde pone [i]«PENDIENTE»[/i]. Dentro, la factura es simple: [i]«Venta de suministros — 100€»[/i]. Pero alguien la ha manipulado: la cifra original, [i]«120€»[/i], está tachada con una línea fina de bolígrafo azul. Encima, escrita con otra letra —más cuadrada, más firme—, pone [i]«100€»[/i].\n\nDebajo, a lápiz, casi borrado: [i]«07-2147»[/i]."},
				{"text": "El lápiz es de tu abuelo. Conoces esa caligrafía — la [i]B[/i] de «Bajo», la raya que siempre se le iba hacia arriba al final de los números.\n\n[i]«07-2147»[/i]. No es un número de factura. No sigue el patrón del proveedor. Es otro sistema. Otra contabilidad.\n\nEncuentras una nota suelta, doblada cuatro veces, metida entre las páginas finales. La extiendes sobre la mesa con cuidado:\n\n[i]«Don Emilio no me dijo toda la verdad. O no la sabe. Preguntar por qué esta factura tiene dos números: el de la ferretería y otro: 07-2147. Si alguien pregunta, la respuesta está en la ferretería.»[/i]\n\nTu abuelo escribió esto antes de desaparecer. No era una hipótesis. Era una certeza disfrazada de pregunta."}
			],
			"keyword": "2147",
			"options": ["ERROR ADMINISTRATIVO", "FACTURA INFLADA", "DESCUENTO COMERCIAL", "IVA MAL APLICADO"],
			"correct_index": 1,
			"resolution": "El recibo 2147 de la panadería tiene dos referencias: la oficial de la ferretería (100€) y la cifra real pagada (120€). Veinte euros de diferencia que tu abuelo detectó, anotó y persiguió. El código [i]«07-2147»[/i] aparece por primera vez — no es una factura, es un identificador de otro sistema. Tu abuelo lo sabía. Lo anotó a lápiz, como si quisiera poder borrarlo después. Pero no lo borró. Quería que alguien lo encontrara. Don Emilio, cuñado de tu abuelo, guardó el recibo sin entender su importancia. «Las cuentas guardan memoria», decía el abuelo. Esta cuenta recuerda algo que alguien prefiere olvidar."
		},
		2: {
			"npc_id": "antonio",
			"title": "Los libros del museo",
			"pages": [
				{"text": "[i]Abres la carpeta del museo. Antonio lleva los registros con precisión quirúrgica: cada entrada mecanografiada, cada cifra alineada, cada saldo cuadrado hasta el céntimo.[/i] Demasiado perfecto. Los libros de verdad tienen borrones, tachaduras, números que no salen a la primera. Esto parece más una declaración jurada que un libro contable.\n\nPero la perfección también es una pista: cuando alguien borra todas las huellas, es porque no quiere que se sepa dónde ha puesto los pies."},
				{"text": "El museo declara ingresos por [i]«donaciones»[/i] que coinciden exactamente con las fechas de las transferencias del fondo común. 300€. Cada trimestre. Como un reloj suizo.\n\nLas donaciones tienen nombre de asociaciones: [i]«Amigos del Museo»[/i], [i]«Fundación Cultural Local»[/i]. Entras los nombres en el registro mercantil. Las dos están disueltas desde 2015. Llevan nueve años recibiendo dinero de entidades que ya no existen."},
				{"text": "En la columna de gastos, una partida recurrente: [i]«Suministros — 200€»[/i]. Sin nombre de proveedor. Sin factura adjunta. Sin IVA desglosado. El concepto es tan vago que parece deliberado: lo justo para que nadie pregunte, lo bastante para que no cuadre si alguien mira dos veces.\n\nDoscientos euros al mes. Durante doce años. Son 28.800€ que han salido del museo sin que nadie haya pedido un suministro que lo justifique."},
				{"text": "Al final del libro, una nota garabateada a lápiz, como si quien la escribió quisiera poder borrarla después: [i]«C. — 2147 — 309 — Hablar mañana.»[/i]\n\nLas mismas iniciales. Los mismos números. Pero hay algo más que no habías visto antes: debajo, la misma letra anotó: [i]«P-042. No abrir sin él.»[/i]\n\nP-042. Como en la factura marcada de la cafetería que aún no has visto. Antonio escribió esto antes de saber que alguien lo leería.\n\nCuando mencioné a mi abuelo, no se sorprendió. Lleva semanas esperando esta conversación. Y en su cara, cuando habló del préstamo, vi algo que no esperaba: no era culpa. Era alivio. Como si al contármelo se hubiera quitado un peso que llevaba doce años cargando."}
			],
			"keyword": "309",
			"options": ["REFERENCIA BANCARIA", "CUENTA CONTABLE", "CÓDIGO POSTAL", "FECHA DE CADUCIDAD"],
			"correct_index": 1,
			"resolution": "Antonio recibe donaciones trimestrales de 300€ de asociaciones que ya no existen. Paga 200€/mes a otra cuenta sin justificación aparente. La nota 'C. — 2147 — 309 — P-042' enlaza los tres códigos que aparecerán en las próximas semanas: el de la panadería (2147), una inicial sin confirmar (C.), y el de la factura marcada de Rosa (P-042). Antonio sabe más de lo que dice. Pero al hablar del préstamo de tu abuelo, su voz tembló. No era miedo. Era algo peor: esperanza."
		},
		3: {
			"npc_id": "rosa",
			"title": "La factura marcada",
			"pages": [
				{"text": "Los libros de la cafetería son exactamente como Rosa: cálidos, sinceros, un poco caóticos. Todo anotado en servilletas y post-its. Pero los números son correctos."},
				{"text": "Encuentras la partida 'fondo común — P-042'. Es una transferencia de 300€ cada trimestre. Justo el día después de que Sandra recibe la suya. Hay un orden. Alguien programa estas salidas."},
				{"text": "El destinatario son las siglas 'P04'. No es un nombre — es un código. Pero alguien del pueblo ha de saber a qué cuenta pertenece."},
				{"text": "Al frotar suavemente la factura 2147 con un lápiz, aparecieron palabras ocultas: 'P-042 = 2147. No preguntes.' Los surcos del papel conservaban restos de tinta azul — la misma de las correcciones en las facturas de Sara. Alguien dejó esta marca a propósito."}
			],
			"keyword": "P04",
			"options": ["ERROR CONTABLE", "PAGO FANTASMA", "AJUSTE DE IVA", "RECIBO DUPLICADO"],
			"correct_index": 1,
			"resolution": "Las transferencias del fondo común van a una cuenta cuyo titular empieza por 'P04'. La factura marcada confirma P-042 = 2147. Los restos de tinta azul en los surcos del papel no son una pista — son el residuo de una corrección que intentó ocultar el mensaje original. Alguien está borrando pruebas desde dentro del sistema."
		},
		4: {
			"npc_id": "sara",
			"title": "El circuito del dinero",
			"pages": [
				{"text": "Los extractos bancarios confirman lo que Sara descubrió. Transferencias trimestrales de 300€. Todas con el mismo concepto: 'fondo común'."},
				{"text": "Rastreas el IBAN de destino. La cuenta está a nombre de 'Gestión Comercial 309 S.L.' La dirección fiscal es una calle del centro del pueblo. La misma 'P04' de la factura marcada de Rosa."},
				{"text": "Compruebas las fechas: las transferencias de Sara, Sandra y Rosa salen el mismo día. La de Don Emilio, un día después. Hay un orden. Un calendario. Alguien programa estos movimientos."},
				{"text": "El total recaudado cada trimestre: 2400€. De P04 salen pagos a proveedores por 1600€. El resto —800€— desaparece sin dejar rastro.\n\nAdemás, veo varios canales de salida: los 200€ de «Suministros» a Puerto 04, los 200€ de la asociación cultural al restaurante de Laura... cantidades parecidas, mismos importes, pero cuentas distintas. P04 mueve dinero por varios conductos simultáneos, y los importes se parecen para que parezcan el mismo pago si alguien mira deprisa."}
			],
			"keyword": "P04",
			"options": ["CADENA DE SUMINISTRO", "CIRCUITO DE LAVADO", "RED DE TRANSPORTE", "COOPERATIVA LOCAL"],
			"correct_index": 1,
			"resolution": "El fondo común es una cuenta de 'Gestión Comercial 309 S.L.' con sede en el polígono. Recauda 2400€ trimestrales de ocho comercios. Paga 1600€ a proveedores. 800€ desaparecen cada trimestre sin dejar rastro contable."
		},
		5: {
			"npc_id": "carlos",
			"title": "El almacén de Puerto 04",
			"pages": [
				{"text": "[i]Abres los libros de la ferretería. Carlos lleva un sistema mixto: informático para el día a día, papel para las operaciones «especiales». El orden informático es perfecto — demasiado perfecto, como si alguien lo hubiera limpiado antes de entregártelo.[/i] Pero el papel guarda las huellas que el ordenador no puede borrar.\n\nLa carpeta «2147 — Especial» no estaba en los archivos. Estaba en un cajón aparte, debajo de unos albaranes viejos. Como si alguien hubiera querido esconderla. O como si alguien hubiera querido que la encontraras."},
				{"text": "Dentro de la carpeta: albaranes de material de embalaje, etiquetas adhesivas, cajas de cartón, precintos de seguridad. [i]Cien unidades de cada.[/i] Facturadas a nombre de Carlos pero con destino anotado a mano: [i]«Museo — 50 uds.» «Pastelería — 50 uds.»[/i]\n\nCincuenta unidades a cada uno. Justo la mitad. Pero Sara nunca recibió sus 50 unidades de embalaje. Él las anotó a su nombre, las pagó con su dinero... y las desvió a otro sitio."},
				{"text": "Las etiquetas adhesivas son el detalle que te hiela. No son etiquetas de ferretería — son etiquetas [i]«EXPORT»[/i], con espacios para fecha, destino y código de producto. Las mismas que la Sra. Chen recibirá sin haberlas pedido.\n\nAlguien está comprando etiquetas de exportación falsas a través de la ferretería. Las mercancías entran, se reetiquetan con códigos nuevos, y salen por la puerta de atrás con otra identidad."},
				{"text": "Al final de la carpeta, una nota manuscrita en una hoja de bloc arrancada: [i]«Puerto 04 — Próximo envío: 15 del mes. Referencia M-309-07. No facturar.»[/i]\n\n[i]«No facturar.»[/i] Esa es la última fase del sistema espejo. Las mercancías entran en Puerto 04, se reetiquetan con la referencia M-309-07, y salen de la contabilidad oficial. No hay factura. No hay IVA. No hay rastro.\n\nLo que no se registra no existe. Y lo que no existe, no puede ser investigado."}
			],
			"keyword": "Puerto 04",
			"options": ["ERROR DE CAJA", "EVASIÓN FISCAL", "PAGO EN EFECTIVO", "DESCUENTO COMERCIAL"],
			"correct_index": 1,
			"resolution": "La carpeta «2147 — Especial» contiene material de embalaje y etiquetas con destino a Puerto 04 y la instrucción [i]«No facturar»[/i]. Las mercancías entran en Puerto 04, se reetiquetan con la referencia M-309-07, y salen de la contabilidad oficial. Alguien está comprando material a nombre de otros comercios y desviándolo a un almacén del polígono. Quién firma esas órdenes aún no tiene nombre — pero la letra azul que corrigió el recibo 2147 es la misma que aparece en los albaranes de Puerto 04."
		},
		6: {
			"npc_id": "sandra",
			"title": "Las transferencias del gimnasio",
			"pages": [
				{"text": "[i]Los extractos bancarios del gimnasio son un reflejo de Sandra: ordenados, claros, sin concesiones. Cada mes tiene su carpeta, cada ingreso su etiqueta, cada gasto su justificante.[/i] Durante dos años, todo cuadra. Hasta que llegas al tercer mes de cada trimestre.\n\nAhí, como un latido, aparece la misma transferencia: [i]300€ — Concepto: FONDO COMÚN — Destino: P04****[/i]. Ni una más, ni una menos. Como un impuesto fantasma."},
				{"text": "El destinatario completo no aparece en el extracto — el banco solo muestra las primeras letras: [i]P04[/i]. Pero cuando cruzas los datos con los de Rosa (P-042), con los de Don Emilio (2147) y con los del museo (C. — 2147 — 309), el patrón se vuelve inconfundible.\n\nTodas las transferencias tienen la misma cantidad, la misma periodicidad, el mismo destinatario truncado. Alguien está usando una plantilla. Como si hubiera programado un sistema de domiciliaciones silenciosas."},
				{"text": "Lo interesante no es solo que haya una transferencia no autorizada. Es que haya [i]ocho[/i] idénticas, en ocho cuentas distintas, con la misma fecha de salida. Eso no es un error informático. Eso es un proceso. Alguien tiene acceso a los sistemas de pago de todos los comercios del pueblo.\n\nSandra lo descubrió porque ella revisa sus extractos línea por línea. «Si no miras, no ves», dijo. «Y si no ves, no preguntas.»"},
				{"text": "Sandra ya ha hablado con Sara. Y Sara está haciendo algo que Sandra no se esperaba: en lugar de asustarse, está organizando. Anotando nombres, fechas, cantidades. Hablando con cada comerciante. [i]Tejiendo una red.[/i]\n\n«Yo soy de hechos, no de palabras —dijo Sandra—. Pero si Sara dice que hay que actuar, yo actúo.»\n\nEl gimnasio huele a desinfectante y a determinación. Sandra no va a rendirse. Y Sara tampoco."}
			],
			"keyword": "P04",
			"options": ["AHORRO COLECTIVO", "FONDO COMÚN", "CUOTA ASOCIACIÓN", "IMPUESTO MUNICIPAL"],
			"correct_index": 1,
			"resolution": "Sandra descubrió la transferencia de 300€ del fondo común revisando sus extractos línea por línea. El destinatario truncado P04 apunta a una empresa del polígono. El patrón es idéntico en ocho comercios: mismo importe, misma fecha, mismo concepto. Alguien tiene acceso a los sistemas de pago de todo el pueblo. Sandra ya se lo ha contado a Sara, que está organizando a los comerciantes. La red se está tejiendo."
		},
		7: {
			"npc_id": "roberto",
			"title": "La IP del polígono",
			"pages": [
				{"text": "Revisas los libros de Roberto. Dos formatos: digital y manual. Deberían ser idénticos. No lo son."},
				{"text": "Tres lotes tienen salidas en el digital que no existen en el manual. 'Ajuste solicitado por proveedor' — sin firma. Sin autorización."},
				{"text": "La IP que registró esos cambios no es de la granja. Pertenece a una dirección del polígono industrial. Roberto lo ha comprobado tres veces. 'No soy de cometer errores', dijo. Le creo."},
				{"text": "Esa IP aparece en los logs desde la semana en que mi abuelo desapareció. Sigue activa. Alguien sigue operando el sistema desde fuera."}
			],
			"keyword": "IP",
			"options": ["UN ERROR DEL SISTEMA", "EL FRAUDE CONTINÚA", "EL ABUELO VOLVIÓ", "LA GRANJA ESTÁ INFECTADA"],
			"correct_index": 1,
			"resolution": "Los cambios en los lotes de Roberto se hicieron desde una IP externa a la granja. Esa IP sigue activa — la operación no se detuvo. Alguien sigue moviendo los hilos desde las sombras."
		},
		8: {
			"npc_id": "julia",
			"title": "La partitura de Chopin",
			"pages": [
				{"text": "Los libros de la tienda de música son peculiares. Ingresos por clases, ventas de instrumentos, alquiler de partituras. Todo normal. Salvo una entrada: 'Donación anónima — 200€ — Efectivo.' Sin factura, sin nombre."},
				{"text": "Cada donación coincide con una visita de Carlos. Julia lo ha anotado todo. 'Carlos vino. Habló por teléfono. Dejó un sobre.' No hizo preguntas. Pero no olvidó."},
				{"text": "Entre las partituras, Julia encontró una carta sin remitente. Referencia: 07-2147. Dirigida 'al contable'. Llegó después de que mi abuelo desapareciera."},
				{"text": "Pero lo más importante estaba en una partitura de Chopin. Una nota de mi abuelo: '07-2147-309 = M-309-07. Puerto 04. Reexpedir.' Mi abuelo descifró el código. Y la escondió donde sabía que alguien la encontraría."}
			],
			"keyword": "reexpedir",
			"options": ["07-309-2147", "07-2147-309", "2147-07-309", "309-07-2147"],
			"correct_index": 1,
			"resolution": "Julia guardó sin saberlo la nota que tu abuelo escondió en una partitura de Chopin: '07-2147-309 = M-309-07. Puerto 04. Reexpedir.' Él descifró el código antes de desaparecer. Ella lo encontró después."
		},
		9: {
			"npc_id": "laura",
			"title": "La subvención fantasma",
			"pages": [
				{"text": "Revisas los libros del restaurante. Laura los lleva en dos idiomas: japonés y español. Es mestiza — mitad japonesa, mitad española — y sus cuentas reflejan esa doble vida."},
				{"text": "El fondo común aparece como ingreso. 200€ mensuales. Concepto: 'Subvención cultural — Fomento de la diversidad'. El pagador es una asociación que no existe en ningún registro oficial."},
				{"text": "La cuenta bancaria de la asociación es la misma que la de 'Gestión Comercial 309 S.L.' El dinero sale de los comercios, se lava como subvención cultural y vuelve etiquetado como ayuda oficial."},
				{"text": "Entre los papeles, encuentras una nota manuscrita con una firma que se repite: [i]«F-309»[/i] al margen de varias páginas. No es la letra de Laura. No es la de tu abuelo. Es otra persona. Alguien que revisó estos libros antes que tú."}
			],
			"keyword": "subvención",
			"options": ["UN EMPLEADO", "UN SOCIO", "ALGUIEN DE DENTRO", "UN CLIENTE"],
			"correct_index": 2,
			"resolution": "El fondo común se recicla como 'subvención cultural' de la asociación fantasma 'Puerto 04'. La firma 'F-309' aparece en documentos de varios comercios. Alguien dentro de la gestoría del abuelo ha estado ajustando los libros para otra persona. El rastro se pierde antes de llegar a un nombre."
		},
		10: {
			"npc_id": "sra_chen",
			"title": "Las etiquetas EXPORT",
			"pages": [
				{"text": "Los libros del bazar son un atlas de rutas comerciales. La señora Chen importa de media docena de países. Treinta años sin un problema."},
				{"text": "Las facturas no solicitadas son fáciles de identificar: todas tienen el código '07-2147-A'. Todas son de material de embalaje. Todas las pagó 'Gestión Comercial 309'."},
				{"text": "El material entra como importación pero nunca se vende. En aduanas aparece como 'en tránsito — Puerto 04 — reexportación'. Nunca está en la tienda. Solo en los papeles."},
				{"text": "El producto entra, se etiqueta con códigos nuevos en el almacén de Carlos, y se reexporta como mercancía local. El sello EXPORT es falso. Su familia en China depende de lo que envía cada mes. Si esto sale a la luz, ellos pagan."}
			],
			"keyword": "reexportación",
			"options": ["ERROR DE ADUANAS", "REETIQUETADO SISTEMÁTICO", "MERCADO NEGRO", "PRODUCTO CADUCADO"],
			"correct_index": 1,
			"resolution": "El bazar de la Sra. Chen canaliza material de embalaje que se reetiqueta y reexporta. El sello EXPORT es falso. Su familia en China depende de este negocio. No es una fachada — es una trampa para una mujer inocente."
		},
		11: {
			"npc_id": "hector_laura",
			"title": "La ruta completa",
			"pages": [
				{"text": "Los datos digitales de la huerta son la prueba definitiva. Héctor me enseña la línea temporal. Es quirúrgica."},
				{"text": "Nodo 1 — Origen: El envío sale del almacén. Nodo 2 — Desvío: El transportista recibe una orden de redirección a un almacén del polígono. Falsa. Pero pagada."},
				{"text": "Nodo 3 — Almacén intermedio: El paquete se reetiqueta con código M-309-07. Nodo 4 — Puerto 04: Sale del país. Nodo 5 — Reimportación: Vuelve con sello EXPORT y código 07-2147-A."},
				{"text": "Podrían haberse ido a la ciudad con estos datos. Dejarlo todo. Empezar de cero. Pero no lo han hecho. 'Este es nuestro pueblo ahora', dijeron. La próxima generación ya no se va. Se queda y planta cara."}
			],
			"keyword": "M-309-07",
			"options": ["LOGÍSTICA INTERNACIONAL", "EXPORTACIÓN FANTASMA", "RED DE CONTRABANDO", "ENVÍO EQUIVOCADO"],
			"correct_index": 1,
			"resolution": "La ruta completa: producto local se desvía, se reetiqueta, se exporta a Puerto 04, se reimporta. Héctor y Natalia tenían los datos para irse. Eligieron quedarse y luchar.\n\nEntre los registros digitales, encuentras una última conexión que no habías visto: la firma 'F-309' aparece en documentos de varios comercios. Héctor quiso seguir el rastro — pero se pierde antes de llegar a un nombre. Como si alguien dentro de la gestoría hubiera estado ajustando las cuentas para alguien que no está en el pueblo."
		},
		12: {
			"npc_id": null,
			"pages": [
				{"text": "Es domingo de la semana 12. [i]Todas las piezas están sobre la mesa.[/i] Has seguido el rastro desde el recibo 2147 hasta la ruta internacional de Puerto 04. No es el dinero lo que te ha traído hasta aquí. Es la pregunta que te hizo cruzar la puerta del despacho el primer día: [i]«¿Dónde estás?»[/i]"},
				{"text": "El registro mercantil confirma el nombre detrás de Gestión Comercial 309 S.L. Dos personas figuran como apoderadas. Una dirección en el polígono. Una cuenta corriente que recibe 1.800€ cada trimestre y paga 600€ a la ferretería. Los números no mienten. [i]Solo callan hasta que alguien los lee.[/i]"},
				{"text": "El esquema está documentado desde 2011: fondo común, facturas espejo, reetiquetado en Puerto 04, reimportación con sello falso. Tu abuelo lo descubrió en 2019 y durante seis años cosió cada pieza en el sobre 2147. No para detenerlo. [i]Para que alguien pudiera terminarlo.[/i]"},
				{"text": "Y entonces desapareció. Sin aviso, sin nota. Te dejó el puzzle. El recibo. La carta. [i]Todo lo que necesitabas para llegar hasta aquí.[/i]\n\nNo fue una improvisación. Meses antes preparó contactos, sobres sellados, instrucciones con alguien de fuera. Cada pieza estaba medida para que alguien —tú— las encontrara en el orden exacto.\n\nAhora tienes todas las piezas. Sabes quién está detrás del esquema. Sabes que tu abuelo confió en que llegarías. Y sabes que no estuvo retenido — [i]estuvo esperando.[/i]\n\nLa decisión no es sobre él. La decisión es sobre ti. Lo que hagas con lo que has encontrado dice más de ti que de él. ¿Expones la verdad? ¿Negocias con los que están detrás? ¿O miras hacia otro lado? Cierras el sobre. La mañana entra por la ventana. [i]Es hora de decidir.[/i]"}
			],
			"keyword": "2147",
			"resolution": "Has llegado al final del camino. El esquema está documentado. Gestión Comercial 309 S.L. opera desde 2011. Tu abuelo lo descubrió, lo cosió en el sobre 2147 y desapareció para que siguieras su rastro. No fue retenido. No fue silenciado. Dejó que el caso te encontrara a ti. Ahora la decisión es tuya: exponer, negociar o callar. Pero sea lo que sea, ya no es su historia. Es la tuya."
		}
	}
	var fallback = {
		"npc_id": null,
		"pages": [],
		"keyword": "",
		"resolution": ""
	}
	return data.get(week, fallback)
