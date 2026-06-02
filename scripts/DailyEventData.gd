extends Node

static func has_event(week: int, day: int) -> bool:
	return _data.has(week) and _data[week].has(day)

static func get_event(week: int, day: int) -> Dictionary:
	return _data.get(week, {}).get(day, {})

static func get_event_scenes(week: int, day: int) -> Array:
	var ev = _data.get(week, {}).get(day, {})
	if ev.is_empty():
		return []
	if ev.has("scenes"):
		return ev["scenes"]
	if ev.has("scene"):
		return [ev["scene"]]
	return []

static func get_npc_for_week(week: int) -> String:
	return _week_npcs.get(week, "")

static var _week_npcs = {
	1: "don_emilio",
	2: "antonio",
	3: "rosa",
	4: "sara",
	5: "carlos",
	6: "sandra",
	7: "roberto",
	8: "julia",
	9: "laura",
	10: "sra_chen",
	11: "hector_laura",
	12: ""
}

static var _data = {
	1: {
		0: {
			"npc_id": "don_emilio",
			"visit_type": "physical",
			"framing_entry": "La campanilla de la puerta suena al entrar. El olor a pan recién horneado te envuelve. Don Emilio levanta la vista del mostrador y te sonríe.",
			"scenes": [
				{
		"speaker": "Don Emilio",
				"text": "—Don Emilio limpia sus manos en el delantal y te tiende la mano. Bienvenido de nuevo. Tu abuelo me habló mucho de ti. Si necesitas algo, pan caliente y buena conversación. ¿Qué tal tu primera mañana?",
					"choices": [
						{"text": "Bien, pero hay muchos papeles.", "result": "¿Claro! Tu abuelo guardaba hasta las listas de la compra. Pero no te agobies. Aqué todo el mundo se conoce. Cuando quieras, baja al horno y te enseño el oficio.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}},
						{"text": "Estoy conociendo el pueblo.", "result": "Es pequeño pero acogedor. Tenemos de todo: panadería, cafetería, ferretería. Y gente buena. Bueno, la mayoría.", "speaker": "Don Emilio"}
					]
				}
			]
		},
		1: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Oye, una cosa. Tu abuelo venía todas las mañanas por un café con leche y un cruasín. Se sentaba en la mesa del fondo y leña sus papeles sin prisas. Era su momento.",
					"choices": [
						{"text": "¿Qué leña exactamente?", "result": "Facturas, sobre todo. Las extendía como si fueran cartas del tarot. Decía que los números siempre dicen la verdad, aunque la gente intente maquillarlos.", "speaker": "Don Emilio"},
						{"text": "Parece que lo apreciabas.", "result": "Era de los míos. Callado, trabajador. No se metía con nadie. Pero ultimamente estaba inquieto. Como si hubiera encontrado algo que no le gustara. No quiso contarme qué.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}}
					]
				}
			]
		},
		2: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — ¿Sabes qué¿ Hoy ha venido Mercedes, mi ayudante, con un disgusto. Su hijo pequeño está malo y no ha podido ir a la escuela. Le he dicho que se fuera a casa y yo cubría el turno. Para eso están los jefes, ¿no?",
					"choices": [
						{"text": "Eso fue muy humano por tu parte.", "result": "Bah, ella hace lo mismo por mí cuando me duele la espalda. Aqué nos cuidamos. O por lo menos lo intentamos.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}},
						{"text": "Espero que el niño se mejore.", "result": "Gracias. No es nada grave, solo un catarro de esos que pasan. Pero ya sabes cómo son las madres. Y Mercedes es más madre que panadera.", "speaker": "Don Emilio"}
					]
				}
			]
		},
		3: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Otra cosa. Estaba limpiando el almacén y he encontrado una caja con papeles de tu abuelo. No sé cómo llegó allí. Hay facturas de hace años, de cuando la panadería era solo un horno de leña.",
					"choices": [
						{"text": "¿Puedo verlas?", "result": "Claro, te las guardo. Son reliquias. La más antigua es de 1998. Algunas tienen anotaciones de tu abuelo al margen. Una pone: 'preguntar sobre el número 2147.' No sé a quién iba dirigido.", "speaker": "Don Emilio"},
						{"text": "Debe ser interesante ver la historia del pueblo.", "result": "Lo es. He visto cambiar medio pueblo. Negocios que abren, negocios que cierran. Hay comercios que ya no están y otros que siguen desde antes de que nacieras.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}}
					]
				}
			]
		},
		4: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Feliz viernes. Primera semana superada. No ha sido tan mala, ¿eh¿ Mañana es síbado. Si quieres, pasa por la panadería por la mañana, que hago bollería reción horneada. Y de paso te presento a más gente del pueblo.",
					"choices": [
						{"text": "Me apunto. ¿A qué hora?", "result": "A las ocho ya hay movimiento. Vienen Rosa a por café, Carlos a por pan, y algún madrugador más. Te va a gustar.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}},
						{"text": "Necesito ponerme al día con los papeles.", "result": "No te esclavices. El trabajo siempre está, pero la vida pasa una vez. Y la bollería reción hecha solo espera hasta que se enfría.", "speaker": "Don Emilio"}
					]
				}
			]
		}
	},
	2: {
		0: {
			"npc_id": "don_emilio",
			"visit_type": "physical",
			"framing_entry": "La panadería está en calma. Don Emilio limpia el mostrador con un paño. Al verte, lo deja y se acerca, bajando la voz.",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Buenos días. Oye, baja la voz un momento. Antonio estuvo en la panadería otra vez. Preguntó por ti directamente. Quiere saber qué haces, con quién hablas. No me gusta, la verdad.",
					"choices": [
						{"text": "¿Crees que debería preocuparme?", "result": "Pues mira, desde que Antonio abri¿ el museo, han cerrado dos negocios en esta calle. La floristería y la tienda de telas. Nadie supo bien por qué. ¿él siempre cerca. Y ahora te pregunta a ti.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 2}},
						{"text": "Sabr¿ manejarlo.", "result": "Seguro que sí. Pero ten cuidado. Antonio hizo un favor grande a mucha gente cuando llegó. Prestá dinero, ayud¿ con papeleos. La gente le debe cosas. Y las deudas se cobran.", "speaker": "Don Emilio"}
					]
				}
			]
		},
		1: {
			"npc_id": "carlos",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. — ¿Buenas! Soy Carlos, el de la ferretería. —Suena nerviosoo—. Oye, quería presentarme. Mi hermano Antonio me dijo que andas por aquí. No sabía que habíais hablado ya.",
					"choices": [
						{"text": "Todavía no he hablado con Antonio.", "result": "Ah, ¿no¿ Bueno, ya lo haré. Siempre lo hace. Escucha, si necesitas algo de material, avísame. Y si ves algo raro en los papeles... ya sabes, dímelo.", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": 1}},
						{"text": "¿Antonio y tú trabajáis juntos?", "result": "Digamos que nos ayudamos. ¿él tiene el museo, yo la ferretería. A veces los negocios se mezclan. Pero todo legal, eh. Todo legal.", "speaker": "Carlos", "add_clue": "carlos_nerviosoo_sem2", "add_clue_text": "Carlos se apresura a decir 'todo legal'. Podría ser tranquilizarse a sí mismo."}
					]
				},
				{
					"speaker": "Antonio",
					"text": "Suena el teléfono de nuevo. — Soy Antonio Gómez, del museo. Perdona que llame tan pronto. Quería presentarme formalmente. Tu abuelo y yo trabajábamos juntos. Era meticuloso. Espero que tú también lo seas. El museo está abierto para ti.",
					"choices": [
						{"text": "Gracias, Antonio. He oído hablar de ti.", "result": "¿Bueno o malo¿ —ríe—. No respondas. El pueblo es pequeño, las opiniones muchas. Lo importante es que los números hablen por sí solos. —Pausa—. Por cierto, ¿vas viendo algo raro en los papeles de Don Emilio¿ Será mi curiosidad.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 1}},
						{"text": "¿Conocías bien a mi abuelo?", "result": "Trabajamos juntos varios años. Él llevaba mis cuentas. Era un hombre íntegro. Y muy observador. De repente, un día, desapareció. Si sabes algo de él... me gustaría saberlo también.", "speaker": "Antonio"}
					]
				}
			]
		},
		2: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Soy yo otra vez. Escucha, hoy vino una mujer a la panadería. Preguntó por la floristería que cerró. Dijo que trabajaba allí y que no le pagaron el último mes. Le di tu número, espero que no te importe.",
					"choices": [
						{"text": "No importa. ¿Qué pasó con la floristería?", "result": "No sé. Un día cerró y ya. El dueño se fue del pueblo. Se rumorea que le ofrecieron dinero por el local. Que Antonio lo compró. Pero son habladurías.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}},
						{"text": "No deberías desviar casos a mi oficina.", "result": "Perdona, pero la mujer estaba desesperada. Y yo no entiendo de números. T¿ sí. Si puedes ayudarla...", "speaker": "Don Emilio"}
					]
				}
			]
		},
		3: {
			"npc_id": "sara",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — ¿Hola! Soy Sara, la de la pastelería. Vengo de la cafetería de Rosa. Todo el mundo habla de ti. Dice que has llegado y ya estás liado con los papeles del pueblo. Me encanta.",
					"choices": [
						{"text": "S?, estoy conociendo a la gente.", "result": "Pues cuando quieras endulzarte la vida, pósate por la pastelería. Hago una tarta de zanahoria que quita el sentío. Y de paso te cuento los chismes del pueblo.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 1}},
						{"text": "¿Has oído algo de la floristería que cerró?", "result": "—Baja la voz—. S?. La dueña se fue de un día para otro. Dijo que no aguantaba más presión. Nunca quiso decir de quién. Pero todos sabemos que Antonio le había hecho una oferta.", "speaker": "Sara"}
					]
				}
			]
		},
		4: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Bueno, primer finde. Quiero decirte una cosa seria. Mi mujer, que en paz descanse, y yo abrimos la panadería juntos. Ella confiaba en la gente. Y luego llegó Antonio, con sus sonrisas y sus favores. Y tu abuelo se fue. No quiero que a ti te pase lo mismo.",
					"choices": [
						{"text": "¿Tu mujer conocía a Antonio?", "result": "Lo conocía de antes de que abriera el museo. Decía que era un hombre con prisa por llegar. Y que la prisa, en los negocios, siempre deja cadíveres. Nunca entend¿ qué quiso decir hasta ahora.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 2}},
						{"text": "Yo solo hago mi trabajo.", "result": "Hazlo bien. Pero con los ojos abiertos. Este pueblo es pequeño, pero los secretos son grandes. Que tengas buen síbado.", "speaker": "Don Emilio"}
					]
				}
			]
		}
	},
	3: {
		0: {
			"npc_id": "rosa",
			"scenes": [
				{
					"speaker": "Rosa",
					"text": "Suena el teléfono. — ¿Buenos días, guapo! Soy Rosa, la de la cafetería. Don Emilio me habló maravillas de ti. Que si eres ordenado, que si trabajas bien. He pensado: este chico me viene al pelo.",
					"choices": [
						{"text": "Me alegra que Don Emilio hable bien de mí.", "result": "Don Emilio es un sol. Y un cotilla. Pero un sol. Si él confía en ti, yo también. Ven cuando quieras a la cafetería que te preparo algo especial.", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}},
						{"text": "¿Necesitas ayuda con las cuentas?", "result": "Más que ayuda. Necesito un milagro. Llevo tres años con papeles sin ordenar. Pero contigo al mando, seguro que lo ponemos al día.", "speaker": "Rosa"}
					]
				}
			]
		},
		1: {
			"npc_id": "rosa",
			"scenes": [
				{
					"speaker": "Rosa",
					"text": "Suena el teléfono. — Hola de nuevo. Oye, Javier, mi camarero, está contento desde que llegaste. Dice que el pueblo tiene más movimiento. Pero también está preocupado: su hermana perdi¿ el trabajo en la ferretería la semana pasada.",
					"choices": [
						{"text": "¿La ferretería despidi¿ a alguien?", "result": "S?, a la hermana de Javier. Llevaba dos años allí. Carlos dijo que era por ajustes. Pero yo vi a alguien saliendo de la ferretería de noche, la semana pasada. No vi la cara, pero la hora era rara para ser un cliente.", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}},
						{"text": "Puede ser un recorte normal.", "result": "Puede. Pero en un pueblo pequeño, los recortes no son normales. Aqué la gente se conoce y se ayuda. Que alguien pierda el trabajo es un síntoma de algo más gordo.", "speaker": "Rosa"}
					]
				}
			]
		},
		2: {
			"npc_id": "rosa",
			"scenes": [
				{
					"speaker": "Rosa",
					"text": "Suena el teléfono. — ¿Ay, hola! ¿Sabes qué¿ Un cliente dejó una propina de veinte euros en la mesa. Y una nota que dice: 'para el próximo café, de parte de un amigo'. No sé quién es, pero me llegó al alma.",
					"choices": [
						{"text": "El pueblo tiene gente generosa.", "result": "Algunos sí. Aunque también tengo clientes que se van sin pagar. Pero prefiero pensar en los buenos. La vida es mejor cuando te fijas en lo bonito.", "speaker": "Rosa"},
						{"text": "¿La nota tenía alguna firma?", "result": "No. Solo eso. Pero la caligrafía me sonaba a algo que había visto antes. En algún albarán. No sé de quién será.", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}}
					]
				},
				{
					"speaker": "Antonio",
					"text": "Suena el teléfono. — Soy Antonio. Oigo cosas buenas de ti en el pueblo. Te estás adaptando bien. No todo el mundo lo consigue tan rápido. Si necesitas algo, aquí estoy.",
					"choices": [
						{"text": "Agradezco el ofrecimiento.", "result": "El pueblo es pequeño. Aquí todos nos ayudamos. Y tú eres familia de Don Emilio, al fin y al cabo. Eso te da crédito. —Pausa—. ¿Has hablado ya con algún otro comercio¿ Por saber cómo te organizas.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 1}},
						{"text": "¿Conociste bien a Don Emilio?", "result": "Don Emilio y tu abuelo eran uña y carne. Se casó con la hermana de tu abuela. Eso os hace familia política. Y la familia, en este pueblo, importa.", "speaker": "Antonio"}
					]
				}
			]
		},
		3: {
			"npc_id": "rosa",
			"visit_type": "physical",
			"framing_entry": "El aroma a café recién molido te recibe antes de cruzar la puerta. Rosa está secando una taza detrás de la barra. Al verte, sonríe y te hace un gesto para que te acerques.",
			"scenes": [
				{
					"speaker": "Rosa",
					"text": "Suena el teléfono. — Oye, ¿sabes qué ha pasado hoy¿ Ha venido Sara, la pastelera, a tomar un café y me ha contado que ha encontrado facturas raras en su trastienda. Facturas de material que ella no compró.",
					"choices": [
						{"text": "¿Qué tipo de material?", "result": "Cajas, etiquetas, plástico de embalar. Cosas de ferretería. Dice que no sabe cómo llegaron allí. Le he dicho que hable contigo. A ver si tú le encuentras explicación.", "speaker": "Rosa"},
						{"text": "Puede que sea un error de proveedor.", "result": "Eso le dije yo. Pero Sara es muy desconfiada. Y con razón. ¿últimamente pasan cosas raras en el pueblo. Como si alguien estuviera moviendo los hilos.", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}}
					]
				}
			]
		},
		4: {
			"npc_id": "rosa",
			"scenes": [
				{
					"speaker": "Rosa",
					"text": "Suena el teléfono. — Viernes de café caliente. ¿Sabes qué he pensado¿ Que desde que llegaste, el pueblo está más despierto. La gente habla más, se preocupa más. Y todo porque alguien mira los números con atención.",
					"choices": [
						{"text": "Es mi trabajo, Rosa.", "result": "No es solo trabajo. Es cuidado. Y se nota. Si todos hicieran su trabajo como tú, el pueblo sería otro. Buen fin de semana, y no trabajes demasiado.", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}},
						{"text": "Todavía queda mucho por hacer.", "result": "Siempre queda. Pero se hace camino al andar. Y tú ya has empezado. Ten paciencia. Las cosas claras llegan con el tiempo.", "speaker": "Rosa"}
					]
				}
			]
		},
		5: {
			"npc_id": "carlos",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. — Oye, quería comentarte una cosa. Estuve mirando unos papeles y vi que alguien menciona el polígono industrial. —Ríe—. No he pisado yo eso en meses. Todo lo que necesito me llega a la ferretería.",
					"choices": [
						{"text": "¿Por qué te interesa el polígono?", "result": "Por nada. Es que en los papeles de Roberto salía una dirección allí. Y como no tengo nada que ver con el polígono... pues quería decírtelo, no sé. Para que no pienses que estoy metido en algo raro.", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": 1}},
						{"text": "No te preocupes, son cosas de la burocracia.", "result": "Seguro, seguro. Cosas de papeles. Bueno, seguiré a lo mío. Si necesitas algo, ya sabes.", "speaker": "Carlos"}
					]
				}
			]
		}
	},
	4: {
		0: {
			"npc_id": "sara",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — ¿Buenos días! Soy Sara. Ayer estuve hablando con Rosa y me dijo que estabas ayudóndole con los papeles. Me alegra que estás en el pueblo, de verdad. La gente como tú hace falta.",
					"choices": [
						{"text": "Gracias, Sara. Rosa es muy agradable.", "result": "Lo es. Hace el mejor café del pueblo. Y la mejor compa¿a. Cuando tengo un mal día, me siento en su barra y se me pasa.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 1}},
						{"text": "¿Tú  también necesitas ayuda?", "result": "Bueno, la verdad es que sí. Tengo las facturas de la pastelería hechas un lío. Y he encontrado unas cositas que no entiendo. Pero podemos hablarlo con calma.", "speaker": "Sara"}
					]
				}
			]
		},
		1: {
			"npc_id": "sara",
			"visit_type": "physical",
			"framing_entry": "El escaparate está lleno de tartas. Sara coloca macarons en una bandeja. Cuando entras, levanta la vista y te sonríe, dejando lo que hace.",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — Hola. Oye, una cosa: el pedido de harina que hago a Don Emilio ha llegado incompleto. La mitad de lo que pedí. Dice que el proveedor tuvo un problema. Pero antes no pasaba.",
					"choices": [
						{"text": "¿Qué proveedor es?", "result": "El de siempre, el que trae la harina a la panadería. Pero desde hace un par de meses los pedidos llegan mal. O incompletos, o con retraso. No sé si es el proveedor o alguien está metiendo mano.", "speaker": "Sara"},
						{"text": "Puedo hablar con Don Emilio si quieres.", "result": "¿Haras eso¿ No quisiera parecer una quejica, pero si los pedidos no llegan, no puedo trabajar. Y si alguien está cambiando las rutas a propósito, prefiero saberlo.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 1}}
					]
				},
				{
					"speaker": "Antonio",
					"text": "Suena el teléfono. — Hola de nuevo. Quería comentarte una cosa: he donado una colección de libros de arte al colegio. La cultura no es gasto, es inversión. —Pausa—. ¿Qué opinas?",
					"choices": [
						{"text": "Es una iniciativa loable.", "result": "Gracias. A veces la gente solo ve el museo como cuatro paredes. Pero el arte mueve más que cuadros. Mueve conciencias. Espero que los niños disfruten los libros.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 1}},
						{"text": "¿Por qué me lo cuentas a mí?", "result": "Porque eres el contable del pueblo. Porque quiero que conste en los registros del museo como donación oficial. Y porque —pausa— me gusta que alguien sepa lo que hago.", "speaker": "Antonio"}
					]
				}
			]
		},
		2: {
			"npc_id": "sara",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — ¿Hola! Mira lo que he encontrado: una caja con facturas viejas detrás del horno. Algunas son de hace dos años. Tienen manchas de chocolate, pero los números se leen bien. Y hay una que pone 'fondo común'.",
					"choices": [
						{"text": "¿Otra factura con 'fondo común'?", "result": "S?. Y esta es de la ferretería. Por material de embalaje. Pero yo no compro embalaje en la ferretería. Lo compro en la papelería.", "speaker": "Sara"},
						{"text": "Puedo revisarla cuando pase.", "result": "Te la guardo. Estú en la caja con las demás. La verdad, no sé cómo llegó allí. Pero si tiene que ver con ese número del que habla todo el mundo, igual es importante.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 1}}
					]
				}
			]
		},
		3: {
			"npc_id": "sara",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — Oye, hoy ha venido Roberto, el de la granja, a comprar pasteles para su mujer. Me ha dicho que anda preocupado porque los registros de sus lotes no cuadran. Le he dicho que hable contigo.",
					"choices": [
						{"text": "Har¿ lo que pueda por él.", "result": "Gracias. Roberto es buena gente. Trabaja como un mulo y nunca se queja. Si él dice que algo no cuadra, es que no cuadra de verdad.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 1}},
						{"text": "Todos tienen problemas con los papeles.", "result": "Parece que sí. Y yo empiezo a pensar que no son casualidad. Es demasíada gente con el mismo problema. Como si hubiera un error que se repite.", "speaker": "Sara"}
					]
				}
			]
		},
		4: {
			"npc_id": "sara",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — ¿Viernes! He hecho una tarta de chocolate nueva y he pensado en ti. Porque eres nuevo, porque trabajas mucho y porque el chocolate alegra la vida. ¿Te la llevo?",
					"choices": [
						{"text": "No hace falta que te molestes.", "result": "No es molestia. Es felicidad compartida. Además, así tengo excusa para verte y contarte los chismes del pueblo. Que son muchos y buenos.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 1}},
						{"text": "Me encantaría probarla.", "result": "Pues nada, esta tarde te la acerco. Y de paso me cuentas qué tal con los papeles de todos. Que en este pueblo, todo se sabe. Pero yo me entero antes.", "speaker": "Sara"}
					]
				}
			]
		},
		5: {
			"npc_id": "sara",
			"visit_type": "physical",
			"framing_entry": "Pasas por la pastelería y ves el cartel de \"CERRADO\" colgado en la puerta. Pero dentro hay luz. Llamas al cristal. Sara aparece tras la cortina con el teléfono en la mano y una libreta abierta sobre la encimera.",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Abre la puerta con el teléfono aún en la oreja.\n\n—Sí, Sandra, te llamo luego —cuelga—. Pasa, perdona el caos.\n\nLa pastelería está ordenada, pero la mesa del fondo está llena de papeles abiertos. Extractos bancarios, libretas, post-its con nombres y fechas.\n\n—Estaba hablando con Sandra. Y antes con Rosa. —Se sienta—. He estado mirando las cuentas de todos. No solo las mías. Las de Rosa, las de Don Emilio, las de Sandra. —Pausa—. Todas tienen la misma transferencia de 300€. Todas.\n\n—Eso no es normal —dices.\n\n—No. —Cierra la libreta—. Y voy a descubrir quién está detrás. Ya he hablado con cuatro comercios. Mañana llamo a los otros.",
					"choices": [
						{"text": "Cuenta conmigo. Revisaré todos los registros.", "result": "Sara sonríe. No es la sonrisa de la pastelera. Es otra.\n\n—Sabía que dirías eso. —Te pasa una lista—. Estos son los comercios. He anotado las fechas de cada transferencia. Cuando tengas los datos, los cruzamos.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 2}},
						{"text": "No te precipites. Aún no tenemos todas las piezas.", "result": "—No me precipito. Me organizo. —Coge la libreta—. Si espero a tener todas las piezas, el dinero seguirá moviéndose. Y yo ya he esperado demasiado.", "speaker": "Sara", "peligro_points": 1}
					]
				}
			]
		}
	},
	5: {
		0: {
			"npc_id": "carlos",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. — ¿Buenas! —Suena animado—. Soy Carlos. Oye, esta semana te paso los papeles de la ferretería. He estado hablando con Roberto, el de la granja. Qu¿ obseso con los números, ¿no¿ Dice que le faltan lotes. Yo creo que ese programa nuevo que se ha comprado le da problemas.",
					"choices": [
						{"text": "Roberto parece meticuloso.", "result": "Lo es. Demasíado, quizá. Pero bueno, cada uno con sus manías. Yo soy más de fiar en la gente que en los sistemas. Los sistemas se pueden hackear. La gente, también, pero al menos te mira a los ojos.", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": 1}},
						{"text": "Ya revisaré sus números cuando lleguen.", "result": "Hézlo. A lo mejor encuentras algo que él no ve. T¿ eres el de los números finos.", "speaker": "Carlos", "peligro_points": 1}
					]
				}
			]
		},
		1: {
			"npc_id": "carlos",
			"visit_type": "physical",
			"framing_entry": "La ferretería huele a metal y a cartón húmedo. Carlos está detrás del mostrador revisando papeles. Al verte, levanta uno y lo agita.",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. — Hola. Oye, una cosa curiosa. Estaba mirando papeles viejos en el almacén y he encontrado un albarán con un número raro: 2147. Aparece anotado al lado de unos lotes de Roberto de hace un par de años. Igual es un código suyo.",
					"choices": [
						{"text": "¿Tienes ese albarán?", "result": "S?, lo guard?. No sé si seré importante, pero como sale en los papeles de Roberto... penseñ que igual te servía. Más vale tenerlo que no.", "speaker": "Carlos", "add_clue": "carlos_roberto_2147", "add_clue_text": "Carlos encuentra un albarán con el número 2147 en papeles de Roberto de hace años. Podría ser un código antiguo de la granja."},
						{"text": "Puede ser un error sin importancia.", "result": "Seguro. Pero ya sabes, en este pueblo todo el mundo habla. Y si alguien pregunta, al menos tú tienes los papeles.", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": 1}}
					]
				}
			]
		},
		2: {
			"npc_id": "carlos",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. — Hola de nuevo. Ordenando el almacén he encontrado una libreta. No es mía. Tiene números, fechas, y un nombre: Puerto 04. La letra se parece a la de Roberto. —Ríe—. O a la de cualquiera, vete a saber.",
					"choices": [
						{"text": "¿Qué es Puerto 04?", "result": "Ni idea. Un sitio, supongo. No he ido nunca. La libreta estaba en una caja de transporte vieja. De cuando Roberto usaba mis rutas. Igual es suya.", "speaker": "Carlos", "add_clue": "carlos_libreta", "add_clue_text": "Carlos encuentra una libreta con referencias a Puerto 04 entre papeles de Roberto. Podría ser del transportista anterior."},
						{"text": "Dímela cuando firme la cesión.", "result": "Claro, sin problema. No sé si servir¿ de algo, pero allí tú. Cada uno con sus rarezas.", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": 1}}
					]
				}
			]
		},
		3: {
			"npc_id": "carlos",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. — ¿Buenas! —Sigue sonando animado—. Ayer vino Antonio a casa. Cenamos juntos, como siempre. Me dijo: 'no te fíes de los contables, Carlos.' —Se ríe—. Y yo le dije: 'tú no te fías de nadie, Antonio.'",
					"choices": [
						{"text": "Antonio parece desconfiado.", "result": "Es su carácter. Antonio lleva el museo en la sangre. A veces pienso que si el museo se quemara, él se quedaría dentro para salvar un cuadro. —Ríe—. Yo soy más de salvar a las personas. Cada uno con sus prioridades, ¿no?", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": 1}},
						{"text": "¿Crees que debería estar preocupado?", "result": "¿Tú¿ No. Tú solo mira los números. Y si ves algo raro, ya sabes dónde estoy. Pero no te dejes llevar por lo que dice la gente. En este pueblo, todos hablan de todos.", "speaker": "Carlos"}
					]
				}
			]
		},
		4: {
			"npc_id": "sandra",
			"scenes": [
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. — Hola, soy Sandra. Oye, ¿sabes qué he notado¿ Roberto está raro. Hoy vino al gimnasío y no salud?. Normalmente es más seco que una puerta, pero hoy parecía buscar algo. Le preguntó y dijo: 'revisando papeles viejos'. No sé, me dio mala espina.",
					"choices": [
						{"text": "Estú preocupado por sus lotes.", "result": "S?, pero no es solo eso. Me dijo: 'alguien ha estado en mis registros'. Como si sospechara de alguien. No sé si es paranoia o qué.", "speaker": "Sandra"},
						{"text": "Ir¿ a hablar con él.", "result": "Hazlo. A lo mejor necesita ayuda. O a lo mejor está viendo cosas que no existen. Pero con todo lo que está pasando, prefiero que alguien con cabeza lo mire.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 1}}
					]
				}
			]
		}
	},
	6: {
		0: {
			"npc_id": "sandra",
			"scenes": [
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. — Buenos días, soy Sandra, la del gimnasío. Sara me dio tu número con buenas referencias. Necesito que mires mis cuentas. Hay movimientos que no entiendo.",
					"choices": [
						{"text": "¿Qué tipo de movimientos?", "result": "Transferencias. De 300€. Cada tres meses. Con un concepto que no he puesto yo. El banco dice que están autorizadas con mi firma. Pero yo no las firmé.", "speaker": "Sandra"},
						{"text": "Puedo investigarlo.", "result": "Gracias. Es la primera vez que lo digo en voz alta. No sé si es un error del banco o algo peor. Pero prefiero saberlo.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 1}}
					]
				}
			]
		},
		1: {
			"npc_id": "sandra",
			"scenes": [
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. — Hola de nuevo. He estado hablando con Nuria, mi monitora. Lleva cinco años conmigo. Hoy me ha dicho que igual tiene que irse. No llega a fin de mes con el sueldo. La guardería de su hija le subi¿ la cuota.",
					"choices": [
						{"text": "¿Puedes subirle el sueldo?", "result": "Quiero. Pero si subo sueldos, no puedo renovar las máquinas. Y sin máquinas nuevas, perdemos clientes. Es un círculo del que no sé salir.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 1}},
						{"text": "Las máquinas pueden esperar.", "result": "No pueden. Las de cardio ya tienen diez años. Si se estropean, no tengo presupuesto para arreglarlas. Y si no tengo cardio, los clientes se van al gimnasío del pueblo de al lado.", "speaker": "Sandra"}
					]
				}
			]
		},
		2: {
			"npc_id": "sandra",
			"scenes": [
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. — Sandra otra vez. Oye, ando hecha un lío. Por un lado, Antonio ha donado equipamiento deportivo nuevo al colegio. Pistas de baloncesto, material de gimnasía. Los críos están contentúsimos. —Pausa—. Pero luego David, mi empleado, me ha dicho que Antonio le ha ofrecido trabajo. Más horas, mejor sueldo. No sé si es buena persona haciendo cosas malas o mala persona haciendo cosas buenas.",
					"choices": [
						{"text": "La donación no justifica que te quite personal.", "result": "Exacto. La pista de baloncesto es bonita, pero si se lleva a mi equipo, me hunde el negocio. Ya le pasó a la floristería. Ofertas de trabajo, los empleados se fueron, y la tienda cerró.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 1}},
						{"text": "Puede que ambas cosas sean sinceras.", "result": "Puede. O puede que la donación sea para que hablemos bien de él mientras vacía los comercios. No sé. Pero algo raro hay.", "speaker": "Sandra", "peligro_points": 1}
					]
				}
			]
		},
		3: {
			"npc_id": "sandra",
			"visit_type": "physical",
			"framing_entry": "El gimnasio está en silencio. Solo se oye el zumbido de las máquinas. Sandra está apoyada en el mostrador con los brazos cruzados. Al verte, asiente.",
			"scenes": [
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. —¿Tienes un momento? He investigado el 'fondo común'. Las transferencias de 300€ que salen de mi cuenta... he descubierto adónde van. Paga el tejado de la iglesia, el material escolar del colegio, y la factura del alquiler del restaurante de Laura.",
					"choices": [
						{"text": "El fondo común financia proyectos del pueblo.", "result": "S?. Y eso es lo peor. Si paro las transferencias, el colegio se queda sin material. La iglesia sin tejado. Y Laura, la del restaurante, sin local. Pero si no las paro, soy cómplice. He hablado con Sara. Ella está coordinando a los comerciantes.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 2}, "peligro_points": 2},
						{"text": "No sabías que tu dinero iba a eso.", "result": "Pero ahora lo sí. Y saber es una responsabilidad. No sé qué hacer. Necesito tiempo para pensarlo.", "speaker": "Sandra"}
					]
				},
				{
					"speaker": "Rosa",
					"text": "—Te pasan el teléfono—. Hola, soy Rosa. Estoy con Sandra en la cafetería. He mirado mis cuentas. La misma transferencia. 300€, mismo día, mismo destino. Y no sé si pararla. Si para Sandra, el colegio pierde material. Si paro yo, la iglesia se queda sin reparar. Estamos atadas."
				}
			]
		},
		4: {
			"npc_id": "sandra",
			"scenes": [
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. — Viernes. No he dormido bien. He estado toda la noche dóndole vueltas. He hablado con Sara. Ella cree que debemos esperar y reunir pruebas. Y tiene razón. No soy yo la que va a liderar esto, pero voy a apoyarla.",
					"choices": [
						{"text": "Sara está haciendo un gran trabajo.", "result": "Lo está. Está consiguiendo que todo el pueblo hable. Y eso, aquí, es más difícil que cuadrar un balance.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 2}},
						{"text": "Habla con un abogado antes.", "result": "Lo haré. Pero la decisión final es mía. Y voy a necesitar que tú estás ah?, con los números, para demostrar lo que está pasando.", "speaker": "Sandra"}
					]
				},
				{
					"speaker": "Antonio",
					"text": "Suena el teléfono. — He equipado el polideportivo del colegio. Pistas nuevas, material. —Suena orgulloso—. El deporte y la cultura son las dos alas del pueblo. Sin ellas, no vuela.",
					"choices": [
						{"text": "Otra donación. La gente lo notará.", "result": "Eso espero. No lo hago por reconocimiento. Lo hago porque si el museo puede servir para algo más que colgar cuadros, habrá valido la pena.", "speaker": "Antonio"},
						{"text": "También has ofrecido trabajo a David, el de Sandra.", "result": "—Silencio corto—. Es un buen empleado. Si Sandra no puede retenerlo, no es mi problema. Los negocios son así, ya lo sabes.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": -1}}
					]
				}
			]
		}
	},
	7: {
		0: {
			"npc_id": "roberto",
			"scenes": [
				{
					"speaker": "Roberto",
					"text": "Suena el teléfono. — Buenos días, soy Roberto, el de la Granja El Roble. Sandra me ha dado tu número. Dice que eres metódico. Eso me gusta. Necesito a alguien metódico para revisar mis registros.",
					"choices": [
						{"text": "Cuántame qué necesitas.", "result": "Llevo todo informatizado desde 2015. Digital y papel, como debe ser. Pero desde que Carlos gestiona mis transportes, hay lotes que aparecen y desaparecen sin dejar rastro. Quiero que revises el sistema.", "speaker": "Roberto", "add_relation": {"npc": "roberto", "delta": 1}},
						{"text": "Sandra me habló de tus problemas.", "result": "Sandra es eficiente. Me dijo que encuentras lo que otros no ven. Necesito eso. Mis números son perfectos... hasta que dejan de serlo.", "speaker": "Roberto"}
					]
				}
			]
		},
		1: {
			"npc_id": "roberto",
			"scenes": [
				{
					"speaker": "Roberto",
					"text": "Suena el teléfono. — Hola. He cotejado el inventario digital con el manual. Hay una diferencia de 500kg de pienso que el sistema da por salido pero que yo tengo aquí. En la pantalla pone 'desviado a ferretería'. En mi libro, no hay ninguna salida.",
					"choices": [
						{"text": "¿El sistema registra algo que tú no firmaste?", "result": "Exacto. Alguien entró en el programa y registr¿ una salida que yo no autoric?. La IP fue de fuera de la granja. He comprobado los logs.", "speaker": "Roberto", "add_clue": "roberto_logs", "add_clue_text": "Roberto revisí los logs del sistema. La salida no autorizada se registr¿ desde una IP externa a la granja."},
						{"text": "Puede ser un fallo del programa.", "result": "Lo comprob?. El sistema no tiene errores. Esto fue una manipulación manual.", "speaker": "Roberto", "add_relation": {"npc": "roberto", "delta": 1}, "peligro_points": 1}
					]
				}
			]
		},
		2: {
			"npc_id": "roberto",
			"scenes": [
				{
					"speaker": "Roberto",
					"text": "Suena el teléfono. — He hablado con Miguel. Le he enseñado los logs del sistema. Me ha dicho que una noche vio una furgoneta en el almacén, sin matrícula conocida. No le dio importancia. Pero la fecha coincide con la primera salida no registrada.",
					"choices": [
						{"text": "Alguien entró en tu almacén de noche.", "result": "Sí. Y no tengo constancia de ningún pedido nocturno. Nadie de mi equipo trabaja a esas horas. Alguien está usando mi almacén sin permiso.", "speaker": "Roberto"},
						{"text": "Están usando tu granja como almacén.", "result": "Eso parece. Y lo que no me gusta es que usen mi granja sin decérmelo. Si necesitan algo, que lo pidan. No que lo tomen.", "speaker": "Roberto", "add_relation": {"npc": "roberto", "delta": 2}}
					]
				}
			]
		},
		3: {
			"npc_id": "roberto",
			"visit_type": "physical",
			"framing_entry": "La oficina huele a papel y a café frío. Roberto está frente a la pantalla con los ojos fijos. Cuando entras, gira la silla despacio.",
			"scenes": [
				{
					"speaker": "Roberto",
					"text": "Suena el teléfono. — Oye, he estado rastreando todos los lotes problemíticos. Todos comparten un código en el sistema: 2147. No es un código mío. No es un código de proveedor. Alguien lo meti¿ en mi base de datos.",
					"choices": [
						{"text": "El 2147 aparece en todos los comercios.", "result": "—Silencio—. ¿En todos¿ Entonces no soy yo el objetivo. Soy solo un nodo. Mi granja es una pieza de algo más grande. Y eso, profesionalmente, me ofende.", "speaker": "Roberto"},
						{"text": "¿Tienes copia de los registros con ese código?", "result": "S?. La he exportado. Tambión tengo los logs de cuúndo se introdujo. A las 3 de la madrugada. Nadie de mi equipo trabaja a esa hora.", "speaker": "Roberto", "add_relation": {"npc": "roberto", "delta": 1}}
					]
				},
				{
					"speaker": "Sandra",
					"text": "Suena el teléfono. — Soy Sandra. —Suena frustrada—. He hablado con Roberto. Le he dicho que tenemos que actuar ya. Y él dice que necesita tres comprobaciones más. ¡Tres! Mientras él revisa datos, el dinero sigue moviéndose.",
					"choices": [
						{"text": "Roberto es precavido, pero tiene razón.", "result": "¿Tú también¿ —suspira—. Vale. Una semana más. Pero si no pasa nada, actúo yo sola.", "speaker": "Sandra"},
						{"text": "No podemos esperar para siempre.", "result": "—Eso digo yo—. Gracias. Hablaré con Sara. Ella sabe cómo presionar sin quemar puentes.", "speaker": "Sandra", "add_relation": {"npc": "sandra", "delta": 2}}
					]
				},
				{
					"speaker": "Roberto",
					"text": "Suena el teléfono de nuevo. — Roberto otra vez. —Su voz es diferente. Más tensa—. Han entrado en mi oficina.\n\n—¿Qué?\n\n—Esta mañana. La puerta estaba forzada. Los cajones, abiertos. —Pausa—. No robaron nada. El ordenador está. Los papeles están. Pero saben que sé. Han querido que sepa que saben.\n\n—¿Los papeles del sistema?\n\n—Siguen ahí. Pero revueltos. Como si hubieran buscado algo. O como si hubieran querido dejar una huella. —Otra pausa, más larga—. No sé si seguir.",
					"choices": [
						{"text": "No puedes parar ahora. Tienes los datos.", "result": "Lo sé. Pero una cosa es investigar y otra es poner en riesgo a mi familia. —Suspira—. Dame un día. Lo pienso.", "speaker": "Roberto"},
						{"text": "Si quieres parar, lo entiendo.", "result": "—Gracias. —Su voz suena aliviada, pero también derrotada—. No he tomado una decisión. Pero saber que tengo salida... ayuda.", "speaker": "Roberto", "peligro_points": 1}
					]
				}
			]
		},
		4: {
			"npc_id": "roberto",
			"scenes": [
				{
					"speaker": "Roberto",
					"text": "Suena el teléfono. — Viernes. He estado todo el día revisando la copia de seguridad del sistema. He encontrado algo: el código 2147 se introdujo por primera vez hace dos años. La misma semana que Carlos empezó a gestionar mis transportes.",
					"choices": [
						{"text": "Carlos lleva dos años en tu sistema.", "result": "S?. Y yo sin saberlo. No sé si es ingenuidad o que no quise verlo. Pero ahora que lo sí, no voy a callírmelo. El lunes hablamos.", "speaker": "Roberto", "add_relation": {"npc": "roberto", "delta": 2}},
						{"text": "Ten cuidado. No sabes cómo va a reaccionar.", "result": "No me gustan las medias tintas. Si alguien ha entrado en mi sistema, quiero saber quién y por qué. Y si es Carlos, que d¿ la cara.", "speaker": "Roberto"}
					]
				},
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Soy Don Emilio. Oye, quería pedirte un favor. Sara está muy metida en todo esto. Demasiado. Ella es como una hija para mí. No quiero que le pase nada malo.",
					"choices": [
						{"text": "Sara es más fuerte de lo que crees.", "result": "Lo sé. Pero una cosa es ser fuerte y otra es meterse en la boca del lobo. Si pudieras... no sé, mantenerla al margen...", "speaker": "Don Emilio"},
						{"text": "¿Has hablado con ella?", "result": "Intenté. Me dijo que no soy su padre. —Suspira—. Y tiene razón. Pero a un viejo le cuesta dejar de preocuparse.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 1}}
					]
				},
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — Soy Sara. Oye, Don Emilio te ha llamado, ¿verdad¿ —Se ríe—. No sé qué te habrá dicho, pero no soy una niña. Y no necesito que me proteja.",
					"choices": [
						{"text": "Solo se preocupa por ti.", "result": "Lo sé. Pero esto no es cosa de hombres protegiendo mujeres. Es cosa de todos. Y yo quiero estar donde tenga que estar.", "speaker": "Sara", "add_relation": {"npc": "sara", "delta": 2}},
						{"text": "Tiene razón en ser cauto.", "result": "Quizá. Pero la precaución no cambia las cosas. La acción, sí. Y yo estoy lista para actuar.", "speaker": "Sara"}
					]
				}
			]
		},

		5: {
			"npc_id": "rosa",
				"scenes": [
					{
						"speaker": "Rosa",
						"text": "Suena el teléfono. — Hola, guapo. Oye, te llamaba porque el otro día vi a Carlos, el de la ferretería, en el polígono. —Baja la voz—. Y la verdad, me chocó porque siempre dice que no va nunca para allá.",
						"choices": [
							{"text": "¿Seguro que era él?", "result": "Le conozco de toda la vida. Era él. Iba en su furgoneta, con cajas en la parte de atrás. No le di importancia, pero luego pensé: si siempre dice que no va al polígono, ¿qué hacía allí?", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}},
							{"text": "Sería un encargo.", "result": "Puede. Pero no me cuadra. Carlos es muy de no moverse de su tienda. Desde que abrió, casi no sale del pueblo. Y verlo en el polígono con cajas... me dio mala espina.", "speaker": "Rosa"}
						]
					}
				]
		}
	},
	8: {
		0: {
			"npc_id": "julia",
			"scenes": [
				{
					"speaker": "Julia",
					"text": "Suena el teléfono. — Buenos días. Soy Julia, la de la tienda de música. Perdona que te llame sin conocerte, pero Roberto me ha dado tu número. Dice que eres un hacha con los números. Y yo necesito un hacha.",
					"choices": [
						{"text": "¿Qué necesitas?", "result": "Llevo años guardando facturas de partituras importadas. Es un lío con el IVA y los aranceles. Y además, he encontrado algo que creo que deberías ver.", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 1}},
						{"text": "Roberto es buena gente.", "result": "La mejor. Siempre me trae manzanas de su huerto. Dice que la música y las manzanas son lo ¿nico gratuito que queda. Y algo de razón tiene.", "speaker": "Julia"}
					]
				}
			]
		},
		2: {
			"npc_id": "julia",
			"scenes": [
				{
					"speaker": "Julia",
					"text": "Suena el teléfono. — Hola, soy Julia. —Su voz es más baja de lo normal—. Oye, ten cuidado con lo que dices por teléfono. No sé si soy yo, pero tengo la sensación de que alguien escucha.\n\n—¿Por qué dices eso?\n\n—He notado cosas. Clientes que llegan y se van sin hablar. Una furgoneta negra que aparca cerca de la tienda y se queda un rato. Puede ser paranoia mía. Pero después de lo de Roberto... prefiero no arriesgarme.\n\n—¿Qué pasó con Roberto?\n\n—Que entraron en su oficina. No robaron nada. Solo revolvieron papeles. Quienquiera que sea, quiere que sepamos que puede llegar hasta nosotros.\n\nHace una pausa.\n\n—Ten cuidado. Por favor.",
					"choices": [
						{"text": "Yo también lo he notado.", "result": "—Suspira—. No soy la única. Rosa me dijo ayer que la gente habla menos en la cafetería. Que antes se sentaban juntos y ahora cada uno en su mesa. El pueblo se está cerrando.", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 2}},
						{"text": "Quizá solo son nervioso.", "result": "—Silencio—. Ojalá. Pero nunca he visto a Rosa con menos gente en la cafetería. La gente tiene miedo. Y cuando la gente tiene miedo, se calla. Y cuando se calla, los malos ganan.", "speaker": "Julia", "peligro_points": 1}
					]
				}
			]
		},
		1: {
			"npc_id": "julia",
			"visit_type": "physical",
			"framing_entry": "Al entrar en la tienda de música, ves a Carlos detrás del mostrador, con el teléfono en la mano. Julia está a su lado, con los brazos cruzados y mala cara. Al verte, Carlos cuelga rápido y sonríe nerviosoo.",
			"scenes": [
				{
					"speaker": "Julia",
					"text": "Suena el teléfono. — Hola. ¿Conoces a Carlos, el de la ferretería¿ Viene a menudo a la tienda. Siempre pide que le preste el teléfono. Dice que el suyo no tiene cobertura en el almacén.",
					"choices": [
						{"text": "¿Y qué hace con el teléfono?", "result": "Habla. Siempre en voz baja. He oído números: 2147, 309, Puerto 04. Una vez dijo 'el próximo envío sale el jueves'. No sé si es legal, pero no parece normal.", "speaker": "Julia"},
						{"text": "Carlos parece tener muchos contactos.", "result": "Demasiados para ser ferretero. —Pausa—. Pero mira, te voy a decir una cosa: Carlos es cliente mío desde que abrí. Me compraba discos de vinilo. Venía con su hermano Antonio. Y ahora no sé si todo eso fue verdad o fue teatro. Mi abuela decía que la música no miente. Pero las personas, sí. Y yo no sé si quiero saber la verdad.", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 1}, "peligro_points": 1}
					]
				},
				{
					"speaker": "Antonio",
					"text": "Vuelve a sonar el teléfono. — Soy Antonio. —Su voz suena distinta, más cansada—. He estado en el taller de música que organicé para los niños. Los niños preguntaban por qué el museo no tiene escuela. No supe qué responder. —Pausa larga—. Mi padre construyó el museo con sus manos. Yo solo lo mantengo vivo. A veces pienso que él estaría decepcionado de lo que he hecho para mantenerlo abierto.",
					"choices": [
						{"text": "Todos hacemos lo que podemos.", "result": "—Ríe sin alegría—. ¿Tú crees¿ A veces pienso que 'poder' no es excusa. Pero gracias por decirlo. —Pausa—. Bueno, te dejo. Que tengas buen día.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 1}, "peligro_points": 1},
						{"text": "Suena a que tienes algo que contar.", "result": "—Silencio largo—. Todos tenemos algo que contar. La diferencia es si lo contamos a tiempo. —Cuelga sin despedirse—.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 2}},
						{"text": "El fin no justifica los medios.", "result": "—Voz fría—. Eso díselo al museo cuando cierre. Buenos días.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": -1}}
					]
				}
			]
		},
		3: {
			"npc_id": "julia",
			"scenes": [
				{
					"speaker": "Julia",
					"text": "Suena el teléfono. — Oye, cosas de Antonio. Vino a la tienda ayer. Preguntó por cartas 'interesantes', como si buscara algo. Pero antes de irse, me pag¿ un taller de música para niños del colegio. Dice que la cultura es importante. —Suspira—. No sé si es sincero o si quiere que hable bien de él para distraer.",
					"choices": [
						{"text": "Antonio busca algo, pero también hace cosas buenas.", "result": "Eso es lo que me desconcierta. Si fuera un villano de película, sería fícil. Pero luego hace cosas como lo del taller y piensas: igual no es tan malo. O igual es mejor villain.", "speaker": "Julia"},
						{"text": "El taller no borra lo demás.", "result": "No. Pero tampoco sí si lo demás existe o son imaginaciones mías. La carta que te ense?, las llamadas de Carlos... igual son casualidades. O igual no.", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 1}}
					]
				},
				{
					"speaker": "Antonio",
					"text": "Suena el teléfono. — Soy Antonio. —Su voz es distinta, más suave—. He estado en el taller de música que organicé para los niños. Julia tiene razón: la música salva. —Silencio—. ¿Tú tocabas algo de pequeño?",
					"choices": [
						{"text": "Sí, algo toqué.", "result": "—Sonríe—. Todo el mundo debería tocar algo. El museo tiene un piano de cola. Si algún día quieres venir a verlo... está afinado.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 2}},
						{"text": "No, nunca tuve tiempo.", "result": "Lástima. La música es lo único que no necesita justificación. Como el museo. O como este pueblo. —Pausa—. Bueno, te dejo. Que tengas buen día.", "speaker": "Antonio"}
					]
				}
			]
		},
		4: {
			"npc_id": "julia",
			"scenes": [
				{
					"speaker": "Julia",
					"text": "Suena el teléfono. — Viernes de música. ¿Sabes qué he pensado¿ He perdido clientes esta semana. Hasta los que venían siempre han dejado de asomarse. —Pausa—. El pueblo es como una orquesta. Cada uno toca su instrumento. Pero a veces el director desafina. Y todos lo notan.",
					"choices": [
						{"text": "Tú eres la que pone la melodía.", "result": "—Sonríe—. Intento poner armonía. Pero con tantos números raros, la partitura se complica. Menos mal que estás tú para leer las notas.", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 1}},
						{"text": "Entre todos haremos que suene bien.", "result": "Eso espero. La música siempre encuentra la manera de sanar. Incluso las cuentas mal hechas tienen solución. Buen fin de semana.", "speaker": "Julia"},
						{"text": "¿Quién se ha ido?", "result": "—Voz más baja—. Un cliente que llevaba diez años. Me dijo: 'No te metas, Julia. Esto es más grande que tú.' Y colgó. Diez años de partituras, de clases de piano, de ver a sus hijos crecer. Y ahora no viene porque hablé contigo. —Pausa—. Pero si no hablo, ¿quién lo hace?", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 2}}
					]
				},
				{
					"speaker": "Julia",
					"text": "—Antes de colgar—. Oye, Rosa me ha llamado esta mañana. Dice que Sara la ha contactado. Que está hablando con todos los comerciantes, organizando algo grande. No sé qué planea, pero tiene energía. La pastelera está moviendo el pueblo."
				}
			]
		}
	},
	9: {
		0: {
			"npc_id": "laura",
			"scenes": [
				{
					"speaker": "Laura",
					"text": "Suena el teléfono. — ¿Moshii moshi! —ríe—. Perdón, es la costumbre. Soy Laura, la del restaurante japonís. Julia me ha hablado de ti. Dice que eres la persona que necesito para mis papeles.",
					"choices": [
						{"text": "Encantado, Laura. ¿Cómo está el restaurante?", "result": "Lleno los fines de semana, tranquilo entre semana. Así está bien. Pero los impuestos son mi pesadilla. En Japón era diferente. Aqué no termino de entenderlo.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 1}},
						{"text":"Julia tiene buena opinión de ti.", "result": "Julia es una amiga. Cuando llegué, no conocía a nadie. Ella me prestó un libro de cocina japonesa que tenía. Desde entonces somos amigas.", "speaker": "Laura"}
					]
				}
			]
		},
		1: {
			"npc_id": "laura",
			"scenes": [
				{
					"speaker": "Laura",
					"text": "Suena el teléfono. — Hola. ¿Sabes qué¿ He estado mirando los pagos del restaurante y hay uno que no cuadra. Pago cada mes 200¿ a una 'Asociación Cultural'. Pero yo no sabía que pertenecía a ninguna asociación.",
					"choices": [
						{"text": "¿Qué asociación es?", "result": "Se llama 'Puerto 04'. No sé qué es. Takeshi, mi cocinero, dice que en Japón los puertos tienen números. Pero esto es España. No sé a qué viene.", "speaker": "Laura"},
						{"text": "Tus empleados saben algo.", "result": "—Suspira—. Takeshi me dice que acepte el dinero. Que es 'una ayuda del cielo'. Yuki me dice que huya. Que esto es una trampa. —Pausa—. Mi cocinero quiere que me quede callada. Mi ayudante quiere que grite. Y yo solo quiero pertenecer a algún sitio.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 2}}
					]
				}
			]
		},
		2: {
			"npc_id": "laura",
			"scenes": [
				{
					"speaker": "Laura",
					"text": "Suena el teléfono. — Oye, ¿conoces a la señora Chen, la del bazar¿ Vino a cenar anoche. Me dijo que le habían llegado cajas de etiquetas que no había pedido. Todas con el número 2147. Como el que sale en mis facturas.",
					"choices": [
						{"text": "El número 2147 aparece en todas partes.", "result": "Eso parece. La señora Chen está preocupada. Dice que si alguien está usando su negocio para pasar mercancía, puede tener problemas con aduanas.", "speaker": "Laura"},
						{"text": "Dile que hable conmigo.", "result": "—Duda—. Le di tu número. Y ahora tengo miedo de haberla puesto en peligro. Si a la señora Chen le pasa algo por mi culpa... ella tiene familia en China. Dependen de ella. —Pausa—. Pero no dar tu número también la dejaba sola. No sé qué es peor.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 2}}
					]
				}
			]
		},
		3: {
			"npc_id": "laura",
			"visit_type": "physical",
			"framing_entry": "El restaurante está vacío. Laura sale de la cocina secándose las manos con un paño. Te hace un gesto para que te sientes en la barra.",
			"scenes": [
				{
					"speaker": "Laura",
					"text": "Suena el teléfono. — Hola, soy Laura. ¿Tienes un momento¿ Antonio vino al restaurante hoy. Preguntó por la señora Chen. Quería saber si había venido a cenar y si había hablado conmigo. Le dije que no.",
					"choices": [
						{"text": "Antonio está muy interesado en la gente.", "result": "Demasíado. Como si supiera que estamos hablando. Como si quisiera controlar quién sabe qué. No me gusta.", "speaker": "Laura"},
						{"text": "Ten cuidado con lo que le dices.", "result": "No le digo nada. Solo hablo de comida. La cocina es mi refugio. Y si él quiere saber algo, que se gane mi confianza. Pero no seré preguntando.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 1}}
					]
				}
			]
		},
		4: {
			"npc_id": "laura",
			"scenes": [
				{
					"speaker": "Laura",
					"text": "Suena el teléfono. — Viernes de sushi. ¿Sabes qué he aprendido esta semana¿ Que la gente es buena cuando le das oportunidad. T¿ llegaste sin conocernos y ya eres parte del pueblo. Eso es raro y bonito a la vez.",
					"choices": [
						{"text": "Me alegra sentirme aceptado.", "result": "Lo estás. Y no solo por mí. Por todos. La señora Chen, Julia, Roberto... todos hablan bien de ti. Eso, en un pueblo, es más difícil que cuadrar un balance.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 1}},
						{"text": "Todavía queda mucho por hacer.", "result": "Pero se hace. Poco a poco. Como el buen sushi: con paciencia y buenos ingredientes.", "speaker": "Laura"}
					]
				},
				{
					"speaker": "Laura",
					"text": "—Antes de colgar—. Oye, una cosa. Alguien entró en el restaurante anoche. No forzaron la puerta. Revolvieron la trastienda, los papeles. —Pausa—. No falta nada. Solo querían que supiera que pueden entrar cuando quieran.",
					"choices": [
						{"text": "¿Llamaste a la policía?", "result": "¿Para qué¿ La puerta no está forzada. Dirán que fui yo. —Pausa—. Pero sé que no fui yo.", "speaker": "Laura"},
						{"text": "Alguien quiere asustarte.", "result": "Pues lo han conseguido. Pero no voy a parar. Si paro, habrán ganado.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 2}}
					]
				}
			]
		}
	},
	10: {
		0: {
			"npc_id": "sra_chen",
			"scenes": [
				{
					"speaker": "Sra. Chen",
					"text": "Suena el teléfono. — Buenos días. Soy la señora Chen, del bazar. Laura me ha recomendado que hable con usted. Dice que está ayudando a los comerciantes con sus cuentas. Yo necesito ayuda con las mías.",
					"choices": [
						{"text": "Cuánteme, señora Chen.", "result": "Llevo treinta años importando productos. Nunca había tenido problemas con aduanas. Pero este año he recibido mercancía que no pedí. Y las facturas tienen un número extraño.", "speaker": "Sra. Chen", "add_relation": {"npc": "sra_chen", "delta": 1}},
						{"text": "Laura me habló de usted.", "result": "Laura es una buena mujer. Su restaurante me recuerda a casa. Si ella confía en usted, yo también. ¿Puede venir al bazar?", "speaker": "Sra. Chen"}
					]
				}
			]
		},
		1: {
			"npc_id": "sra_chen",
			"scenes": [
				{
					"speaker": "Sra. Chen",
					"text": "Suena el teléfono. — He estado mirando mis facturas de importación. Hay un patrín: cada mes aparece una compra de etiquetas adhesivas que yo no hice. Siempre del mismo proveedor. Y siempre con el código 07-2147-A.",
					"choices": [
						{"text": "¿Sabe quién es el proveedor?", "result": "Una empresa llamada 'Gestión Comercial 309 S.L.' con sede en una calle del centro. He llamado y siempre salta un contestador. Nunca devuelven las llamadas.", "speaker": "Sra. Chen"},
						{"text": "Gestión Comercial 309 es una empresa del polígono.", "result": "¿Del polígono¿ Pues las facturas llegan con sellos culturales, como si fueran donaciones. Pero lo que entra no es cultura. Son etiquetas y cajas. Muchas cajas.", "speaker": "Sra. Chen", "add_relation": {"npc": "sra_chen", "delta": 1}}
					]
				}
			]
		},
		2: {
			"npc_id": "sra_chen",
			"scenes": [
				{
					"speaker": "Sra. Chen",
						"text": "Suena el teléfono. — Hoy ha sido interesante. Un transportista ha traído un paquete para mí. Pero en la etiqueta pone 'Almacén General — Att: Sra. Chen'. Alguien está usando mi nombre como tapadera.",
					"choices": [
						{"text": "¿Ha abierto el paquete?", "result": "No. Está aquí, sin abrir. Quiero que lo abra usted delante de mí. Por si acaso. No sé qué contiene, pero si alguien lo envi¿ a mi nombre, quiero testigos.", "speaker": "Sra. Chen"},
						{"text": "Puede ser un error.", "result": "En treinta años, nunca he recibido un paquete por error. Y menos con mi nombre y el de Antonio juntos. Alguien quiere que yo esté involucrada.", "speaker": "Sra. Chen", "add_relation": {"npc": "sra_chen", "delta": 2}, "peligro_points": 1}
					]
				}
			]
		},
		3: {
			"npc_id": "sra_chen",
			"visit_type": "physical",
			"framing_entry": "La trastienda del bazar está llena de cajas de cartón. La señora Chen deja el cúter sobre la mesa y te señala una silla.",
			"scenes": [
				{
					"speaker": "Sra. Chen",
					"text": "Suena el teléfono. — He abierto el paquete. Contiene etiquetas EXPORT en blanco. Cientos de ellas. Listas para ser rellenadas con cualquier código. Esto no es un error. Es una operación.",
					"choices": [
						{"text": "¿Alguien está falsificando exportaciones?", "result": "Eso parece. Las etiquetas EXPORT se usan para certificar que una mercancía ha salido del pañs. Si alguien las usa en productos que nunca salen, está cometiendo fraude.", "speaker": "Sra. Chen"},
						{"text": "Esto es muy grave.", "result": "Lo es. Y quien lo está haciendo usa mi bazar como fachada. No pienso quedarme callada. Pero primero quiero saber hasta dónde llega.", "speaker": "Sra. Chen", "add_relation": {"npc": "sra_chen", "delta": 2}}
					]
				}
			]
		},
		4: {
			"npc_id": "sra_chen",
			"scenes": [
				{
					"speaker": "Sra. Chen",
					"text": "Suena el teléfono. — Feliz viernes. ¿Sabe qué¿ En mi cultura, el número 7 es de buena suerte. El 2147 tiene tres sietes. Quiz¿ sea buena señal. O quizá sea solo un número que alguien usa para ocultar algo.",
					"choices": [
						{"text": "Ojal¿ sea buena suerte.", "result": "La suerte se busca. Y usted está buscando. Eso ya es medio camino andado. Buen fin de semana. Y gracias por ayudarme.", "speaker": "Sra. Chen", "add_relation": {"npc": "sra_chen", "delta": 1}},
						{"text": "Gracias a usted por confiar.", "result": "La confianza es como el jade: frígil pero valiosa. No la rompa.", "speaker": "Sra. Chen"}
					]
				},
				{
					"speaker": "Sra. Chen",
					"text": "—Antes de despedirse—. Una cosa más. Recibí una llamada de mi gestoría. Una revisión de oficio de mis últimas declaraciones de importación. Dicen que es rutina. —Pausa—. Pero las facturas que quieren ver son las que tienen el código 07-2147-A. Las que no pedí. Alguien quiere que sepa que está mirando.",
					"choices": [
						{"text": "Puede ser una inspección real.", "result": "Puede. Pero han pasado treinta años sin una sola revisión. Y ahora, justo cuando usted está mirando los papeles, aparece una. Las coincidencias no existen en los negocios.", "speaker": "Sra. Chen"},
						{"text": "Alguien está presionando para que dejes de colaborar.", "result": "—Asiente—. Eso mismo pensé. Pero si presionan, es que estamos en el camino correcto.", "speaker": "Sra. Chen", "add_relation": {"npc": "sra_chen", "delta": 1}}
					]
				}
			]
		}
	},
	11: {
		0: {
			"npc_id": "hector_laura",
			"scenes": [
				{
					"speaker": "Héctor",
					"text": "Suena el teléfono. — ¿Buenas! Somos Héctor y Natalia, de Huerta Fresca. La señora Chen nos ha dado tu contacto. Dice que eres la única persona del pueblo que entiende de números de verdad.",
					"choices": [
						{"text": "Me halagáis. ¿En qué puedo ayudaros?", "result": "Natalia: — Tenemos una tienda online. Todo son datos, envíos, seguimientos. Y hemos detectado que nuestros paquetes están siendo redirigidos sin nuestro permiso.", "speaker": "Héctor", "add_relation": {"npc": "hector_laura", "delta": 1}},
						{"text": "La señora Chen es muy amable.", "result": "Héctor: — Es una institución. Si ella confía en ti, nosotros también. Y mira, necesitamos a alguien que entienda de logéstica y cuentas.", "speaker": "Héctor"}
					]
				}
			]
		},
		1: {
			"npc_id": "hector_laura",
			"scenes": [
				{
					"speaker": "Natalia",
					"text": "Suena el teléfono. — Hola, soy Natalia, la socia de Héctor. Hemos estado rastreando las redirecciones. Todos nuestros envíos pasan por un almacén intermedio: el de una ferretería local.",
					"choices": [
						{"text": "¿Alguien está redirigiendo vuestros envíos?", "result": "Eso parece. Pero quien lo hace dice que no sabe nada. Que el transportista debe estar equivocado. Hemos hablado con el transportista y las órdenes de redirección vienen firmadas por esa ferretería.", "speaker": "Natalia"},
						{"text": "¿Por qué haría Carlos eso?", "result": "No lo sabemos. Pero todos los envíos redirigidos comparten un código: 07-2147-A. El mismo que aparece en los papeles de la señora Chen y en los de Laura, la del restaurante.", "speaker": "Natalia", "add_relation": {"npc": "hector_laura", "delta": 1}}
					]
				}
			]
		},
		2: {
			"npc_id": "hector_laura",
			"scenes": [
				{
					"speaker": "Héctor",
					"text": "Suena el teléfono. — Oye, hemos estado investigando más a fondo. Hemos encontrado una dirección IP asociada a las redirecciones. Es de un sistema local, pero no logramos identificar la dirección exacta.",
					"choices": [
						{"text": "¿Hay alguien coordinando todo esto?", "result": "Las IPs no mienten. Los envíos se redirigen desde un mismo origen, pasan por un punto intermedio y salen con nuevas etiquetas. Todo coordinado por la misma mano.", "speaker": "Héctor"},
						{"text": "Esto es una operación conjunta.", "result": "Exacto. Detrás de Gestión Comercial 309 S.L. hay más de una persona. Una organiza los fondos, otra ejecuta las redirecciones. Y usan nuestros envíos como parte de la cadena. Sin que nosotros lo sepamos.", "speaker": "Héctor", "add_relation": {"npc": "hector_laura", "delta": 1}}
					]
				}
			]
		},
		3: {
			"npc_id": "hector_laura",
			"scenes": [
				{
					"speaker": "Natalia",
					"text": "Suena el teléfono. — Hemos seguido el rastro hasta el final. Los envíos reetiquetados salen del país por Puerto 04. Allí los recibe una empresa fantasma y los reimporta como productos extranjeros. El beneficio está en el IVA.",
					"choices": [
						{"text": "¿Cómo habéis llegado hasta ahí?", "result": "Héctor es un mago con los datos. Cada etiqueta tiene un código de lote. Hemos rastreado los códigos hasta el puerto. Y luego hasta una cuenta bancaria en el extranjero.", "speaker": "Natalia"},
						{"text": "Tenéis pruebas sólidas.", "result": "Suficientes para presentar un informe. Pero queremos que lo veas primero. Eres el contable. Tú puedes darle validez a los números.", "speaker": "Natalia", "add_relation": {"npc": "hector_laura", "delta": 2}}
					]
				},
				{
					"speaker": "Natalia",
					"text": "—Su voz cambia, más íntima—. Y antes de que cuelgues... quería contarte algo que no está en los datos. Héctor quiere irse a la ciudad. Dice que esto es demasiado, que tenemos veintitantos años y una vida por delante. —Pausa—. Yo le digo que no. Que este es nuestro pueblo ahora. —Pausa—. Llevamos tres días sin hablarnos. Pero esta noche hemos decidido: nos quedamos. Juntos. El coste de irse era mayor que el de quedarse."
				}
			]
		},
		4: {
			"npc_id": "hector_laura",
			"visit_type": "physical",
			"framing_entry": "La nave huele a tierra húmeda y a servidores. Héctor gira el monitor para que veas la pantalla. Natalia deja la tablet sobre una caja de verduras y se acerca.",
			"scenes": [
				{
					"speaker": "Héctor",
					"text": "Suena el teléfono. — Viernes. Menuda semana. Natalia y yo lo tenemos claro: vamos a llegar al fondo. Hemos preparado un dossier con todo.",
					"choices": [
						{"text": "Contad conmigo.", "result": "Sabía que dirías eso. El dossier está casí listo. La semana que viene va a ser movida.", "speaker": "Héctor", "add_relation": {"npc": "hector_laura", "delta": 2}},
						{"text": "Tened cuidado.", "result": "Siempre. Pero a veces la verdad merece correr riesgos.", "speaker": "Héctor", "peligro_points": 1}
					]
				},
				{
					"speaker": "Natalia",
					"text": "—Héctor te pasa el teléfono—. Y yo quería decirte que, pase lo que pase, gracias. Llegaste sin conocernos y nos disteis voz. El pueblo entero te lo debe."
				}
			]
		}
	},
	12: {
		0: {
			"npc_id": "don_emilio",
			"scenes": [
				{
					"speaker": "Don Emilio",
					"text": "Suena el teléfono. — Buenos días, hijo. —Su voz tiembla—. No he dormido bien. He estado pensando en mi mujer. Ella so¿ con esta panadería. Yo solo la mantengo viva. Y he pensado... si hablar puede salvar el pueblo, hablar?. Lo que sepa, lo que haya visto. Todo.",
					"choices": [
						{"text": "No tienes que hacerlo si no quieres.", "result": "S¿ tengo. Mi mujer no se fue de este mundo para que yo viva con miedo. T¿ has hecho más en doce semanas que yo en doce años. Lo mínimo que puedo hacer es respaldarte.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 3}},
						{"text": "Tu testimonio puede ser clave.", "result": "Lo sí. Por eso lo hago. Antonio me ayud¿ una vez con un prástamo. Se lo agradec?. Pero eso no me da derecho a callar si está haciendo daño al pueblo.", "speaker": "Don Emilio"}
					]
				}
			]
		},
		1: {
			"npc_id": "rosa",
			"scenes": [
				{
					"speaker": "Rosa",
					"text": "Suena el teléfono. — Hola, cielo. Estoy con Don Emilio en la cafetería. Hemos estado hablando. Y queremos que sepas que estamos contigo, pase lo que pase.",
					"choices": [
						{"text": "Gracias a los dos. Significa mucho.", "result": "Don Emilio: — Claro, hijo. Has hecho más en doce semanas que nosotros en doce años. Ahora te toca a ti decidir, pero no estás solo.", "speaker": "Don Emilio", "add_relation": {"npc": "don_emilio", "delta": 2}},
						{"text": "Tengo miedo de lo que pueda pasar.", "result": "Rosa: — Es normal. Pero el miedo no te paraliza si sabes que hay gente detrás. Y aquí estamos. Don Emilio, Sandra, Julia, todos.", "speaker": "Rosa"}
					]
				},
				{
					"speaker": "Don Emilio",
					"text": "—Rosa te pasa el teléfono—. Escucha, hijo. Mi mujer decía que la verdad siempre encuentra un hueco para salir. T¿ has encontrado ese hueco. Ahora solo falta que tú quieras abrirlo."
				}
			]
		},
		2: {
			"npc_id": "sara",
			"visit_type": "physical",
			"framing_entry": "La cafetería está más tranquila de lo normal. Sara ocupa una mesa con papeles extendidos. Al verte, aparta una silla con el pie y te invita a sentarte.",
			"scenes": [
				{
					"speaker": "Sara",
					"text": "Suena el teléfono. — Soy Sara. Estoy en la cafetería con Rosa, Don Emilio, Julia y Sandra. Hemos estado organizándonos. Testimonios, documentos, fechas. Todo listo.",
					"choices": [
						{"text": "Has hecho un trabajo increíble, Sara.", "result": "Julia: —Sara te pasa el teléfono—. Cada uno ha puesto su granito. Yo tengo las anotaciones de las llamadas de Carlos. Don Emilio, el recibo original. Sandra, las transferencias. Y tú tienes los números.", "speaker": "Julia", "add_relation": {"npc": "julia", "delta": 1}},
						{"text": "¿Y si no funciona?", "result": "Rosa: —Funcione o no, ya no podemos seguir así. Sara nos ha unido a todos. Ahora toca hablar.", "speaker": "Rosa", "add_relation": {"npc": "rosa", "delta": 1}}
					]
				},
				{
					"speaker": "Sara",
					"text": "—Recupera el teléfono—. En fin, eso es todo. Solo queríamos que supieras que no vas a estar solo mañana. Pase lo que pase. Y gracias. Por todo."
				}
			]
		},
		3: {
			"npc_id": "carlos",
			"scenes": [
				{
					"speaker": "Carlos",
					"text": "Suena el teléfono. ... Hola. Soy Carlos. —Pausa—. Mira, solo quería decirte que hice lo que hice porque era lo mejor para mi hermano. Y para mí. No voy a dar más explicaciones. Cada uno tiene sus razones.",
					"choices": [
						{"text": "Carlos, las cosas se van a saber.", "result": "Ya lo sé. Y cuando se sepan, quiero que sepas que no me arrepiento de proteger a los míos. Tú harías lo mismo por los tuyos, ¿no?", "speaker": "Carlos", "add_relation": {"npc": "carlos", "delta": -1}},
						{"text": "¿No vas a dar la cara?", "result": "—Ríe sin ganas—. Siempre he dado la cara. Pero hay cosas que se hacen en silencio o no se hacen. Tú mismo lo sabrás cuando te vayas.", "speaker": "Carlos"}
					]
				},
				{
					"speaker": "Antonio",
					"text": "El teléfono vuelve a sonar. — Soy Antonio. —Silencio largo—. Mañana pasa algo. No sé qué has decidido. Solo quiero que sepas: el museo no es una tapadera. Es mi vida. Y a veces uno hace cosas que no debería por lo que ama.",
					"choices": [
						{"text": "Antonio, ¿dónde está mi abuelo?", "result": "—Silencio—. Está bien. No le ha pasado nada. Mañana lo sabrás todo.", "speaker": "Antonio", "add_relation": {"npc": "antonio", "delta": 2}},
						{"text": "No sé si puedo perdonar lo que habéis hecho.", "result": "No te pido perdón. Te pido que entiendas. El museo iba a cerrar. Tu abuelo lo entendió. Ojalá tú también.", "speaker": "Antonio"}
					]
				}
			]
		},
		4: {
			"npc_id": "laura",
			"scenes": [
				{
					"speaker": "Laura",
					"text": "Suena el teléfono. — Hola, soy Laura. ¿último día de la semana. ¿último día de todo. Pase lo que pase mañana, quiero que sepas que encontraste un hogar aquí. Mañana encuentras a tu abuelo. Y los hogares se reencuentran.",
					"choices": [
						{"text": "Gracias, Laura. Significa mucho.", "result": "Es verdad. Llegaste como contable y te has convertido en algo más. Mañana seré un día grande. Pase lo que pase, tienes una cena gratis aquí. De por vida.", "speaker": "Laura", "add_relation": {"npc": "laura", "delta": 1}},
						{"text": "Tengo miedo.", "result": "Es normal. El miedo te mantiene alerta. Y tú has estado alerta desde el primer día. Confía en ti. Llegaste hasta aquí por algo.", "speaker": "Laura"}
					]
				}
			]
		}
	}
}



