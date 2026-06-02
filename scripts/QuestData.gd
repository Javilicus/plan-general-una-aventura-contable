extends Node

static func get_quest(quest_id: String) -> Dictionary:
	var quests = {
		"semana_1": {
			"id": "semana_1",
			"title": "El recibo 2147",
			"week": 1,
			"npc_id": "don_emilio",
			"scene_path": "res://scenes/NPCs/Panaderia.tscn",
			"entry_excuse": {
				"source": "phone",
				"sender": "Don Emilio",
				"text": "—Hola, soy Don Emilio, el panadero. Perdona que moleste, pero... tu abuelo dejó algo aquí antes de irse. Un sobre con un número raro. No sé qué significa, pero creo que deberías verlo. ¿Puedes pasarte por la panadería?",
				"arrival_hint": "Panadería de Don Emilio — Calle Mayor"
			},
			"stages": [
				{
					"id": "enter_panaderia",
					"description": "Entra en la panadería y busca a Don Emilio.",
					"excuse": "El sobre que tu abuelo dejó está esperándote. Don Emilio dijo que 'las cuentas guardan memoria'.",
					"destination_hint": "Panadería — Calle Mayor",
					"trigger": {"type": "enter_scene", "scene": "Panaderia.tscn"}
				},
				{
					"id": "talk_to_emilio",
					"description": "Habla con Don Emilio sobre el sobre de tu abuelo.",
					"excuse": "Don Emilio está detrás del mostrador, con las manos manchadas de harina. El sobre está sobre la mesa.",
					"destination_hint": "Mostrador de la panadería",
					"trigger": {"type": "dialogue_choice", "choice_key": "accept_contract"}
				},
				{
					"id": "inspect_receipt",
					"description": "Examina el recibo 2147.",
					"excuse": "El recibo tiene dos cifras: 120€ pagados, 100€ registrados. Tu abuelo ya anotó la diferencia al margen.",
					"destination_hint": "Sobre la mesa de la panadería",
					"trigger": {"type": "area", "trigger_key": "receipt_2147"}
				},
				{
					"id": "ask_about_difference",
					"description": "Pregunta a Don Emilio sobre la diferencia de 20€.",
					"excuse": "Son solo 20€, pero tu abuelo no anotaba nada por casualidad. Alguien pagó más de lo que se registró.",
					"destination_hint": "Don Emilio — Panadería",
					"trigger": {"type": "dialogue_choice", "choice_key": "ask_difference"}
				}
			],
			"on_complete": {
				"clue": "Don Emilio me entregó un sobre con el recibo 2147. Hay 20€ de diferencia entre lo pagado (120€) y lo registrado (100€). Cuando le pregunté, evitó mi mirada. Dice que mi abuelo 'no anotaba nada por casualidad'. El recibo tiene una corrección en tinta azul — y esa letra no es de mi abuelo.",
				"evidence": "recibo_2147",
				"unlock_npc": "don_emilio",
				"extra_invoices": 3
			},
			"unlocks_quest": "semana_2"
		},
		"semana_2": {
			"id": "semana_2",
			"title": "El código 2147",
			"week": 2,
			"npc_id": "antonio",
			"scene_path": "res://scenes/NPCs/Museo.tscn",
			"entry_excuse": {
				"source": "reflection",
				"sender": "",
				"text": "Antonio fue socio de mi abuelo antes del museo. Fracasaron. Mi abuelo salió limpio. Antonio no. Ahora el 2147 está en su carpeta. Y sé que no es casualidad.",
				"arrival_hint": "Museo Local — Plaza del Pueblo"
			},
			"stages": [
				{
					"id": "enter_museo",
					"description": "Visita el museo y encara a Antonio.",
					"excuse": "Antonio fue algo más que un cliente de mi abuelo. Fueron socios. Y la sociedad se rompió. Necesito saber por qué.",
					"destination_hint": "Museo — Plaza del Pueblo",
					"trigger": {"type": "enter_scene", "scene": "Museo.tscn"}
				},
				{
					"id": "talk_to_antonio",
					"description": "Decide cómo encarar a Antonio. Puedes presionar, aceptar o mantener distancias.",
					"excuse": "Antonio se sienta sin invitación. Su sonrisa es un escudo. Pero cuando mencionas a tu abuelo, se afina una fracción de milímetro.",
					"destination_hint": "Despacho de Antonio",
					"trigger": {"type": "dialogue_choice", "choice_key": "press_antonio"}
				},
				{
					"id": "see_the_folder",
					"description": "Antonio muestra la carpeta con los registros del museo. Las cifras se repiten: C. — 2147 — 309.",
					"excuse": "La misma combinación que en la panadería. Antonio intenta restarle importancia, pero su mano tiembla al apartar la carpeta.",
					"destination_hint": "Sobre la mesa del despacho",
					"trigger": {"type": "dialogue_choice", "choice_key": "ask_carlos"}
				}
			],
			"requires_evidence": "recibo_2147",
			"on_complete": {
				"clue": "Antonio no se sorprendió al verme. Me estaba esperando. Doce años llevando la contabilidad del museo. Mi abuelo le ofreció un préstamo personal para salvar la institución. Antonio lo rechazó. Semanas después, el dinero apareció de otro sitio. En su carpeta, una nota: 'C. — 2147 — 309'. C. podría ser Carlos. Pero también podría ser 'cuenta'. O 'cómplice'. Antonio sabe más de lo que dice — y sabe que yo sé que él sabe.",
				"evidence": "carlos_2147_309",
				"unlock_npc": "antonio",
				"extra_invoices": 0
			},
			"unlocks_quest": "semana_3"
		},
		"semana_3": {
			"id": "semana_3",
			"title": "El fondo común",
			"week": 3,
			"npc_id": "rosa",
			"scene_path": "res://scenes/NPCs/Cafeteria.tscn",
			"requires_evidence": "carlos_2147_309",
			"entry_excuse": {
				"source": "phone",
				"sender": "Rosa",
				"text": "—¡Hola! Soy Rosa, la de la cafetería. Don Emilio me ha dicho que llevas la contabilidad de la panadería. ¿Podrías pasarte a tomar un café? Quiero hablarte de algo... raro que he encontrado en mis cuentas.",
				"arrival_hint": "Cafetería La Rosa — Calle Mayor"
			},
			"stages": [
				{
					"id": "enter_cafeteria",
					"description": "Visita la cafetería de Rosa.",
					"excuse": "Rosa encontró algo raro en sus cuentas. Una transferencia que no recuerda haber hecho. Dice que el café está puesto.",
					"destination_hint": "Cafetería La Rosa — Calle Mayor",
					"trigger": {"type": "enter_scene", "scene": "Cafeteria.tscn"}
				},
				{
					"id": "talk_to_rosa",
					"description": "Rosa te enseña la factura con escritura indentada.",
					"excuse": "Entre sus papeles apareció una factura con marcas de presión. Al frotarla con un lápiz reveló 'P-042 = 2147. No preguntes.' La misma tinta azul que corrigió el recibo de Don Emilio.",
					"destination_hint": "Mesa de la cafetería",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_napkin"}
				},
				{
					"id": "understand_equation",
					"description": "P-042 es la referencia del pago. 2147 es el recibo inflado. Son el mismo sistema.",
					"excuse": "300€ cada trimestre. P-042 financia el 2147. Alguien está moviendo dinero entre cuentas y cubriendo las huellas.",
					"destination_hint": "La factura sobre la mesa",
					"trigger": {"type": "dialogue_choice", "choice_key": "solve_equation"}
				}
			],
			"on_complete": {
				"clue": "Rosa me enseñó una factura marcada: al frotarla con un lápiz apareció 'P-042 = 2147. No preguntes.' P-042 es la referencia de un pago de 300€ que financia la factura inflada. Los surcos del papel tenían restos de tinta azul — la misma del recibo de Don Emilio. La corrección en azul intentó ocultar el mensaje original, no dejarlo. Alguien está borrando pruebas desde dentro del sistema.",
				"evidence": "factura_marcada_p042",
				"unlock_npc": "rosa",
				"extra_invoices": 3
			},
			"unlocks_quest": "semana_4"
		},
		"semana_4": {
			"id": "semana_4",
			"title": "Correcciones en tinta azul",
			"week": 4,
			"npc_id": "sara",
			"scene_path": "res://scenes/NPCs/Pasteleria.tscn",
			"requires_evidence": "factura_marcada_p042",
			"entry_excuse": {
				"source": "phone",
				"sender": "Sara",
				"text": "—Hola, soy Sara, la pastelera. Rosa me ha dicho que eres un cielo con los números. Verás, he encontrado correcciones raras en mis facturas... ¿puedes venir a echar un vistazo?",
				"arrival_hint": "Pastelería Delicias — Calle Sol"
			},
			"stages": [
				{
					"id": "enter_pasteleria",
					"description": "Visita la pastelería de Sara.",
					"excuse": "Sara encontró correcciones en sus facturas. No sabe quién las hizo. Y no es la única — Rosa y Sandra tienen las mismas.",
					"destination_hint": "Pastelería Delicias — Calle Sol",
					"trigger": {"type": "enter_scene", "scene": "Pasteleria.tscn"}
				},
				{
					"id": "see_the_pattern",
					"description": "Sara ha hablado con todos los comercios. Ocho transferencias idénticas de 300€ a la cuenta P04.",
					"excuse": "Todos pierden la misma cantidad. Todos los meses. Y los libros están ajustados para que no se note. Alguien está maquillando las cuentas.",
					"destination_hint": "Libreta de Sara",
					"trigger": {"type": "dialogue_choice", "choice_key": "sara_pattern"}
				},
				{
					"id": "track_the_money",
					"description": "El dinero sale de P04 hacia una cuenta intermedia, y de ahí a Puerto 04 sin facturar.",
					"excuse": "Es un circuito cerrado. Ocho comercios ponen el dinero, alguien lo mueve, y sale por un almacén del polígono sin dejar rastro fiscal.",
					"destination_hint": "Los papeles sobre la mesa",
					"trigger": {"type": "dialogue_choice", "choice_key": "circuit_complete"}
				}
			],
			"on_complete": {
				"clue": "Sara ha confirmado ocho transferencias idénticas de 300€ a la cuenta P04. Todos los comercios pierden la misma cantidad. El dinero sale hacia una cuenta intermedia y de ahí a Puerto 04. Alguien está maquillando los números para que no se note.",
				"evidence": "sara_patron",
				"unlock_npc": "sara",
				"extra_invoices": 2
			},
			"unlocks_quest": "semana_5"
		},
		"semana_5": {
			"id": "semana_5",
			"title": "La carpeta especial",
			"week": 5,
			"npc_id": "carlos",
			"scene_path": "res://scenes/NPCs/Ferreteria.tscn",
			"requires_evidence": "sara_patron",
			"entry_excuse": {
				"source": "phone",
				"sender": "Carlos",
				"text": "—¡Hombre! Soy Carlos. Tengo una carpeta con el número 2147. Y algo más. Algo que creo que te va a interesar. Ven cuando puedas.",
				"arrival_hint": "Ferretería Mendoza — Calle del Comercio"
			},
			"stages": [
				{
					"id": "enter_ferreteria",
					"description": "Visita la ferretería de Carlos.",
					"excuse": "Carlos tiene una carpeta marcada '2147 — Especial'. Dice que no sabe qué significa. Pero su tono cambia cuando habla de su hermano.",
					"destination_hint": "Ferretería Mendoza — Calle del Comercio",
					"trigger": {"type": "enter_scene", "scene": "Ferreteria.tscn"}
				},
				{
					"id": "inspect_folder",
					"description": "Examina la carpeta 2147. Albaranes, etiquetas EXPORT, y la instrucción 'No facturar'.",
					"excuse": "Alguien está comprando material de embalaje a nombre de otros comercios. Las etiquetas EXPORT apuntan a Puerto 04. Y la nota 'No facturar' lo saca de los libros.",
					"destination_hint": "Carpeta sobre el mostrador",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_folder"}
				},
				{
					"id": "find_diary_page",
					"description": "Entre los papeles aparecen las notas de vigilancia de tu abuelo.",
					"excuse": "Semana tras semana vigiló el almacén del polígono. Vio movimientos, anotó matrículas, horarios. El clan que controla el almacén se mueve de noche. Lo escribió todo y lo guardó aquí para que alguien lo encontrara.",
					"destination_hint": "Página doblada en la carpeta",
					"trigger": {"type": "area", "trigger_key": "diary_page"}
				},
				{
					"id": "the_watch",
					"description": "Al salir de la ferretería, Sara te espera en la puerta con el reloj de tu abuelo. Apareció en la puerta de la pastelería: parado a las 3:47, con una nota en tinta azul: «Lo siento».",
					"excuse": "Sara lo encontró en la puerta de la pastelería. Sin remitente. No sabe quién lo dejó. Las agujas están paradas a las 3:47 y la nota es en tinta azul. La misma tinta de las correcciones.",
					"destination_hint": "Puerta de la pastelería",
					"trigger": {"type": "area", "trigger_key": "grandfather_watch"}
				}
			],
			"on_complete": {
				"clue": "Carlos tiene una carpeta '2147 — Especial' con material a Puerto 04 y la instrucción 'No facturar'. Entre los papeles, encontré las notas de vigilancia de mi abuelo. Semanas anotando movimientos en el almacén del polígono. Él sabía. Al salir, Sara me esperaba con el reloj de mi abuelo: apareció en la puerta de la pastelería, parado a las 3:47, con una nota en tinta azul: «Lo siento.»",
				"evidence": "cuaderno_abuelo",
				"unlock_npc": "carlos",
				"extra_invoices": 3
			},
			"unlocks_quest": "semana_6"
		},
		"semana_6": {
			"id": "semana_6",
			"title": "Transferencias trimestrales",
			"week": 6,
			"npc_id": "sandra",
			"scene_path": "res://scenes/NPCs/Gimnasio.tscn",
			"requires_evidence": "cuaderno_abuelo",
			"entry_excuse": {
				"source": "phone",
				"sender": "Sandra",
				"text": "—Soy Sandra, del gimnasio. He encontrado transferencias que no autoricé. 300€ cada trimestre a una cuenta que no conozco. Sara me ha dicho que hable contigo. ¿Puedes venir?",
				"arrival_hint": "Gimnasio Fuerza Total — Calle Deporte"
			},
			"stages": [
				{
					"id": "enter_gimnasio",
					"description": "Visita el gimnasio de Sandra.",
					"excuse": "Sandra descubrió una transferencia de 300€ que no autorizó. Y no es la única — ha hablado con Rosa, Don Emilio y Sara. Todos tienen la misma.",
					"destination_hint": "Gimnasio Fuerza Total — Calle Deporte",
					"trigger": {"type": "enter_scene", "scene": "Gimnasio.tscn"}
				},
				{
					"id": "see_extract",
					"description": "El extracto bancario muestra la transferencia a P04. Misma cantidad, misma fecha que los demás.",
					"excuse": "Todas las transferencias son idénticas. Misma cantidad, misma fecha, mismo destinatario truncado: P04. Esto no es un error. Es una nómina.",
					"destination_hint": "Extracto sobre el mostrador",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_extract"}
				},
				{
					"id": "connect_the_dots",
					"description": "El patrón es sistemático. Alguien tiene acceso a los sistemas de pago de todos los comercios.",
					"excuse": "No es un error. Es un proceso programado. Alguien entró en los sistemas y autorizó transferencias sin permiso. Sandra ya ha hablado con Sara, que está organizando a los comerciantes.",
					"destination_hint": "Los extractos bancarios",
					"trigger": {"type": "dialogue_choice", "choice_key": "systematic_pattern"}
				}
			],
			"on_complete": {
				"clue": "Sandra descubrió transferencias de 300€ no autorizadas desde su gimnasio. Todos los comercios tienen la misma. Mismo destino: P04. Alguien tiene acceso a los sistemas de pago del pueblo. Sara ya está coordinando a los comerciantes.",
				"evidence": "sandra_fondo_comun",
				"unlock_npc": "sandra",
				"extra_invoices": 2
			},
			"unlocks_quest": "semana_7"
		},
		"semana_7": {
			"id": "semana_7",
			"title": "La IP fantasma",
			"week": 7,
			"npc_id": "roberto",
			"scene_path": "res://scenes/NPCs/Granja.tscn",
			"entry_excuse": {
				"source": "phone",
				"sender": "Roberto",
				"text": "—Soy Roberto, el de la Granja El Roble. Sandra me ha dicho que encuentras patrones raros. Yo también he encontrado uno, pero no logro resolverlo. ¿Puedes venir?",
				"arrival_hint": "Granja El Roble — Carretera Vieja"
			},
			"stages": [
				{
					"id": "enter_granja",
					"description": "Visita la granja de Roberto.",
					"excuse": "Roberto tiene registro digital y manual. Ambos muestran fechas de salida anteriores a las de entrada. Alguien manipuló sus sistemas.",
					"destination_hint": "Granja El Roble — Carretera Vieja",
					"trigger": {"type": "enter_scene", "scene": "Granja.tscn"}
				},
				{
					"id": "inspect_logs",
					"description": "Roberto muestra los logs. Una IP externa manipuló el sistema desde el polígono.",
					"excuse": "La IP pertenece a un servidor virtual, pero el servidor físico está en el polígono, cerca de Gestión Comercial 309 S.L. Alguien entró desde allí.",
					"destination_hint": "Pantalla de Roberto",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_logs"}
				},
				{
					"id": "ip_active",
					"description": "La IP sigue activa. El fraude continúa. Alguien sigue operando desde las sombras.",
					"excuse": "Roberto lo confirmó: la IP sigue entrando en el sistema. La operación no se detuvo. El reloj de la ferretería no era una despedida — era una advertencia.",
					"destination_hint": "Los registros del sistema",
					"trigger": {"type": "dialogue_choice", "choice_key": "ip_still_active"}
				}
			],
			"requires_evidence": "sandra_fondo_comun",
			"on_complete": {
				"clue": "El sistema de Roberto fue manipulado desde una IP externa en el polígono, cerca de Gestión Comercial 309 S.L. La IP sigue activa. El fraude no se detuvo. Alguien sigue moviendo los hilos desde las sombras.",
				"evidence": "roberto_ip_gomez",
				"unlock_npc": "roberto",
				"extra_invoices": 2
			},
			"unlocks_quest": "semana_8"
		},
		"semana_8": {
			"id": "semana_8",
			"title": "La nota en la partitura",
			"week": 8,
			"npc_id": "julia",
			"scene_path": "res://scenes/NPCs/TiendaMusica.tscn",
			"entry_excuse": {
				"source": "phone",
				"sender": "Julia",
				"text": "—¡Hola! Soy Julia, la de la tienda de música. Roberto me dijo que estás integrando contabilidades. Tengo algo que quiero que veas... llegó una carta sin remitente para el contable.",
				"arrival_hint": "Tienda Música y Acordes — Calle Nueva"
			},
			"stages": [
				{
					"id": "enter_tienda",
					"description": "Visita la tienda de música de Julia.",
					"excuse": "Julia encontró una carta sin remitente dirigida 'al contable'. Y escondida en una partitura de Chopin, una nota de tu abuelo con un código.",
					"destination_hint": "Tienda Música y Acordes — Calle Nueva",
					"trigger": {"type": "enter_scene", "scene": "TiendaMusica.tscn"}
				},
				{
					"id": "inspect_sheet_music",
					"description": "La nota del abuelo: 07-2147-309 = M-309-07. Puerto 04. Reexpedir.",
					"excuse": "Tu abuelo descifró el código antes de desaparecer. 07 + 2147 + 309 = M-309-07. Es la firma del movimiento contable que oculta todo el desvío.",
					"destination_hint": "Partitura de Chopin",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_code"}
				}
			],
			"requires_evidence": "roberto_ip_gomez",
			"on_complete": {
				"clue": "Julia guardó una nota de tu abuelo escondida en una partitura de Chopin: '07-2147-309 = M-309-07. Puerto 04. Reexpedir.' Él descifró el código antes de desaparecer. 07 + 2147 + 309 = el movimiento que lo oculta todo.",
				"evidence": "codigo_abuelo",
				"unlock_npc": "julia",
				"extra_invoices": 2
			},
			"unlocks_quest": "semana_9"
		},
		"semana_9": {
			"id": "semana_9",
			"title": "La subvención cultural",
			"week": 9,
			"npc_id": "laura",
			"scene_path": "res://scenes/NPCs/RestauranteJapones.tscn",
			"entry_excuse": {
				"source": "phone",
				"sender": "Laura",
				"text": "—Hola, soy Laura, del restaurante japonés. Julia me pasó tu contacto. Tengo unos pagos raros que no sé de dónde vienen... y un hombre vino a preguntar. ¿Puedes venir a cenar y miramos los papeles?",
				"arrival_hint": "Restaurante Sakura — Calle del Río"
			},
			"stages": [
				{
					"id": "enter_restaurante",
					"description": "Visita el restaurante de Laura.",
					"excuse": "Laura recibe 200€/mes de una 'Asociación Cultural Puerto 04' que no existe en ningún registro. El dinero se lava como subvención.",
					"destination_hint": "Restaurante Sakura — Calle del Río",
					"trigger": {"type": "enter_scene", "scene": "RestauranteJapones.tscn"}
				},
				{
					"id": "inspect_books",
					"description": "Los libros muestran pagos de la asociación fantasma. Una firma 'F-309' aparece en los márgenes.",
					"excuse": "Alguien revisó estos libros antes que tú. La firma 'F-309' aparece en las páginas de varios comercios. No es la letra de Laura ni la de tu abuelo. Es otra persona.",
					"destination_hint": "Libros del restaurante",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_f309"}
				},
				{
					"id": "inside_man",
					"description": "Hay un infiltrado en la gestoría del abuelo. Alguien con acceso a todos los libros.",
					"excuse": "La firma 'F-309' aparece en documentos del museo, la ferretería y la cafetería. Alguien dentro de la gestoría ha estado revisando estos libros antes que tú. Nadie sabe quién es.",
					"destination_hint": "Notas al margen de los libros",
					"trigger": {"type": "dialogue_choice", "choice_key": "inside_man"}
				}
			],
			"requires_evidence": "codigo_abuelo",
			"on_complete": {
				"clue": "Laura recibe 200€/mes de una asociación fantasma. En los márgenes de los libros aparece la firma 'F-309'. Alguien dentro de la gestoría del abuelo ha estado revisando los libros antes que yo. Solo sé que existe — no quién es.",
				"evidence": "firma_f309",
				"unlock_npc": "laura",
				"extra_invoices": 0
			},
			"unlocks_quest": "semana_10"
		},
		"semana_10": {
			"id": "semana_10",
			"title": "El sello EXPORT",
			"week": 10,
			"npc_id": "sra_chen",
			"scene_path": "res://scenes/NPCs/Bazar.tscn",
			"entry_excuse": {
				"source": "phone",
				"sender": "Sra. Chen",
				"text": "—Buenos días. Soy la señora Chen, del bazar. Laura me ha recomendado que hable con usted. Recibo mercancía que no pedí, y los papeles no cuadran. ¿Puede venir?",
				"arrival_hint": "Bazar Oriente Express — Calle Comercio"
			},
			"stages": [
				{
					"id": "enter_bazar",
					"description": "Visita el bazar de la señora Chen.",
					"excuse": "La señora Chen recibe etiquetas EXPORT que no pidió. Todas con el código 07-2147-A. Pagadas por Gestión Comercial 309.",
					"destination_hint": "Bazar Oriente Express — Calle Comercio",
					"trigger": {"type": "enter_scene", "scene": "Bazar.tscn"}
				},
				{
					"id": "inspect_labels",
					"description": "Las etiquetas EXPORT son falsas. El material entra, se reetiqueta y se reexporta sin dejar rastro.",
					"excuse": "El producto nunca está en la tienda. Solo en los papeles. Entra como importación, se reetiqueta en el almacén de Carlos, y se reexporta como mercancía local con sello falso.",
					"destination_hint": "Caja de etiquetas",
					"trigger": {"type": "dialogue_choice", "choice_key": "fake_export"}
				},
				{
					"id": "family_at_risk",
					"description": "La familia de la señora Chen en China depende de este negocio. No es una fachada — es una trampa.",
					"excuse": "Ella no sabía nada. Usaron su negocio sin que lo supiera. Y ahora, si la investigación sale a la luz, su familia paga las consecuencias.",
					"destination_hint": "Detrás del mostrador",
					"trigger": {"type": "dialogue_choice", "choice_key": "chen_family"}
				}
			],
			"requires_evidence": "firma_f309",
			"on_complete": {
				"clue": "La señora Chen recibe etiquetas EXPORT falsas con código 07-2147-A pagadas por Gestión Comercial 309. El producto se reetiqueta en la ferretería y se reexporta. Ella no sabía nada. Su familia en China depende de este negocio. Es una trampa, no una fachada.",
				"evidence": "etiquetas_falsas",
				"unlock_npc": "sra_chen",
				"extra_invoices": 3
			},
			"unlocks_quest": "semana_11"
		},
		"semana_11": {
			"id": "semana_11",
			"title": "La ruta completa",
			"week": 11,
			"npc_id": "hector_laura",
			"scene_path": "res://scenes/NPCs/Huerta.tscn",
			"entry_excuse": {
				"source": "phone",
				"sender": "Héctor",
				"text": "—Hola, somos Héctor y Natalia. Tenemos la ruta completa. Cada envío desviado, cada fecha, cada código. Esto confirma todo. Ven cuando puedas — pero prepárate. Es la pieza final.",
				"arrival_hint": "Huerta Fresca — Polígono"
			},
			"stages": [
				{
					"id": "enter_huerta",
					"description": "Visita la huerta de Héctor y Natalia.",
					"excuse": "Tienen la ruta completa de cada envío desviado. Más de un año de datos. Saben por dónde pasa la mercancía de Puerto 04.",
					"destination_hint": "Huerta Fresca — Polígono",
					"trigger": {"type": "enter_scene", "scene": "Huerta.tscn"}
				},
				{
					"id": "see_the_route",
					"description": "Héctor muestra el gráfico de rutas. Todos los envíos pasan por la ferretería y Puerto 04.",
					"excuse": "Nodo 1: origen. Nodo 2: desvío a la ferretería. Nodo 3: reetiquetado como M-309-07. Nodo 4: Puerto 04. Nodo 5: reimportación con sello 07-2147-A. El círculo está cerrado.",
					"destination_hint": "Monitor de Héctor",
					"trigger": {"type": "dialogue_choice", "choice_key": "see_route"}
				},
				{
					"id": "abuelo_urgent",
					"description": "Un envío etiquetado 'ABUELO — URGENTE' salió directo a Puerto 04 tres días antes de su desaparición.",
					"excuse": "Ese envío no siguió el patrón. No pasó por la ferretería. Fue directo a Puerto 04. Algo que tu abuelo envió fuera antes de desaparecer.",
					"destination_hint": "Registro de envíos",
					"trigger": {"type": "dialogue_choice", "choice_key": "abuelo_urgent"}
				}
			],
			"requires_evidence": "etiquetas_falsas",
			"on_complete": {
				"clue": "Héctor y Natalia han confirmado la ruta completa. Todos los envíos se redirigen a la ferretería, se reetiquetan como M-309-07, salen por Puerto 04 y vuelven como importación. Además, descubrieron un envío 'ABUELO — URGENTE' que salió directo a Puerto 04 tres días antes de su desaparición.",
				"evidence": "abuelo_envio_urgente",
				"unlock_npc": "hector_laura",
				"extra_invoices": 3
			},
			"unlocks_quest": "semana_12"
		},
		"semana_12": {
			"id": "semana_12",
			"title": "La confrontación",
			"week": 12,
			"npc_id": "",
			"scene_path": "",
			"entry_excuse": {
				"source": "auto",
				"sender": "",
				"text": "Todas las piezas están sobre la mesa. El recibo 2147. El fondo común. La ruta de Puerto 04. Sabes quién está detrás de Gestión Comercial 309 S.L. Es hora de decidir qué haces con lo que has encontrado.",
				"arrival_hint": "El despacho — Pueblo"
			},
			"stages": [
				{
					"id": "revisar_mesa",
					"description": "Abre la Mesa de Investigación desde el botón 🔍. Revisa todas las pistas semana por semana.",
					"excuse": "Antes de decidir, necesito tener todas las piezas delante. Cada semana guarda un testimonio, un documento o un dato que puede inclinar la balanza.",
					"destination_hint": "Mesa de Investigación (🔍)",
					"trigger": {"type": "open_mesa"}
				},
				{
					"id": "cerrar_caso",
					"description": "Si crees que tienes suficientes pruebas, usa el botón 'Cerrar el caso' en la Mesa de Investigación.",
					"excuse": "Sé lo suficiente. Ha llegado el momento. En la Mesa hay un botón para cerrar el caso. Solo una advertencia: si faltan pistas, el cuadro no estará completo.",
					"destination_hint": "Mesa de Investigación (🔍)",
					"trigger": {"type": "mesa_cerrar_caso"}
				}
			],
			"requires_evidence": "confrontacion_lista",
			"on_complete": {}
		}
	}
	return quests.get(quest_id, {})

static func get_entry_excuse(quest_id: String) -> Dictionary:
	var q = get_quest(quest_id)
	return q.get("entry_excuse", {})

static func get_stage(quest_id: String, stage_index: int) -> Dictionary:
	var q = get_quest(quest_id)
	var stages = q.get("stages", [])
	if stage_index >= 0 and stage_index < stages.size():
		return stages[stage_index]
	return {}

static func get_stage_count(quest_id: String) -> int:
	var q = get_quest(quest_id)
	return q.get("stages", []).size()
