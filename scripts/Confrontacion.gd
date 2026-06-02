extends Control

signal minijuego_completado

var _branch: String = ""
var _phase: int = 0
var _branches: Dictionary = {}
var _in_creditos: bool = false
var _no_evidence: bool = false
var _awaiting_redemption: bool = false
var _after_redemption_continue: bool = false
var _redemption_buttons: Array = []
var _desde_mesa: bool = false
var _showing_intro: bool = false

@onready var title_label: Label = $ConfrontPanel/TitleLabel
@onready var text_label: Label = $ConfrontPanel/TextLabel
@onready var choices_container: VBoxContainer = $ConfrontPanel/ChoicesContainer
@onready var continue_btn: TextureButton = $ConfrontPanel/ContinueBtn
@onready var continue_lbl: Label = $ConfrontPanel/ContinueBtn/Lbl_Continuar

func _ready() -> void:
	var gs = get_node_or_null("/root/GameState")
	var has_evidence = gs and gs.narrative_flags.get("confrontacion_lista", false)
	continue_btn.visible = false
	_setup_branches()
	if gs:
		_desde_mesa = gs.narrative_flags.get("cerrar_caso_desde_mesa", false)
	if not has_evidence:
		_no_evidence = true
		title_label.text = "CONFRONTACIÓN — SIN EVIDENCIAS SUFICIENTES"
		text_label.text = "No documentaste suficientes pruebas. El esquema de Gestión Comercial 309 S.L. sigue operando.\n\nTu abuelo no aparece. No porque no quiera — porque sin un caso sólido, no hay razón para que vuelva. La investigación queda cerrada.\n\nPero alguien, en algún lugar, sigue esperando."
		continue_btn.visible = true
		continue_lbl.text = "Finalizar →"
	elif _desde_mesa:
		_show_intro()
	else:
		var gs = get_node_or_null("/root/GameState")
		var peligro = gs.player_peligro if gs else 0
		if peligro >= 4 and peligro <= 10:
			title_label.text = "CONFRONTACIÓN — SEMANA 12"
			text_label.text = "Tienes el dossier completo. Pero antes de decidir..."
			_show_redemption()
		else:
			title_label.text = "CONFRONTACIÓN — SEMANA 12"
			text_label.text = "Tienes el dossier completo. Gestión Comercial 309 S.L. y sus apoderados están sobre la mesa. Eliges cómo proceder:"
			_show_branch_choices()

func _setup_branches() -> void:
	var gs = get_node_or_null("/root/GameState")
	var peligro = gs.player_peligro if gs else 0
	var abuelo_endoing = ""

	if peligro <= 3:
		abuelo_endoing = "Sabía que vendrías."
	elif peligro <= 6:
		abuelo_endoing = "Siempre fui íntegro. Esperaba lo mismo de ti."
	else:
		abuelo_endoing = "Antonio me usó. Ahora todo el mundo cree que fui yo."

	var envio_clue = ""
	if gs and gs.has_evidence("abuelo_envio_urgente"):
		envio_clue = "\n\nAntes de marcharte, Héctor te alcanza. 'El envío ABUELO — URGENTE. Llegó cifrado. No pudimos abrirlo hasta que cruzamos los accesos intrusivos a la gestoría. Ahí dentro: un código. L-0-0-0-0-N. Es una cuenta madre. La trama sigue.'"

	_branches = {
		"exponer": {
			"title": "Exponer ante el comité",
			"pages": [
				"Convocas una reunión extraordinaria del comité vecinal. Sara preside la mesa. Presentas el dossier completo: albaranes con tinta alterada, facturas del museo y la ferretería, trazas digitales de Puerto 04 y la nota de tu abuelo.\n\nLa sala queda en silencio. Don Emilio rompe la tensión: 'Siempre supe que algo no olía bien.' Sara toma la palabra y propone una votación.",
				"El comité vota por mayoría: remitir el caso a la autoridad fiscal. Antonio y Carlos serán investigados.\n\nAntonio, al escuchar el veredicto, cierra los ojos. No dice nada. Carlos te busca con la mirada. No hay rencor en sus ojos. Hay algo peor: decepción.\n\nTe giras hacia Antonio. 'La nota. «C. — 2147 — 309.» La dejaste a propósito.'\n\nAntonio abre los ojos. Una sonrisa sin alegría.\n\n—Tu abuelo decía que eras listo. Pero también decía que eras orgulloso. Quería ver si eras las dos cosas, o solo una. —Pausa—. Cuando no reaccionaste, supe que aún te faltaba camino. Y tenía razón: aquí estás, haciéndome la pregunta que debiste hacerme el primer día.\n\n—¿Por qué?\n\n—Porque necesitaba saber si el aprendiz estaba a la altura del maestro. —Vuelve a cerrar los ojos—. Y lo estás. Aunque hayas tardado.\n\nTe acercas a Carlos. 'El reloj', dices en voz baja. '¿Por qué?'\n\n—Porque necesitaba que tuvieras miedo. Sin miedo, no investigas. Sin miedo, no llegas hasta aquí.\n\nSu voz es plana. Como si lo hubiera ensayado.",
				"Los guardias se llevan a los dos. Sara se acerca. 'Lo hiciste bien', dice. Sacas el reloj del bolsillo. La correa sigue gastada, el cristal arañado. 'Esto me lo diste para asustarme', piensas. Pero también para que no parara.\n\nEsa noche, vuelves al despacho. La puerta está entreabierta. Dentro, sentado en la silla de siempre, con una taza de café humeante y el sobre 2147 abierto sobre la mesa, está tu abuelo. En su muñeca, la correa vacía del reloj.\n\n—Sabía que vendrías —dice, mirando el hueco—. Y sé que tienes algo mío.\n\nLe devuelves el reloj. Lo pone sobre la mesa entre los dos. No hace falta que diga nada más.",
				"— EP\u00cdLOGO: EXPONER —\n\nHacienda abre diligencias. Llegan dos inspectores de verdad \u2014no como el falso que se col\u00f3 meses atr\u00e1s\u2014. Se instalan en el despacho durante tres d\u00edas. Revisan cada factura, cada apunte, cada correcci\u00f3n en tinta azul. Al final, no hacen preguntas. Lo tienen todo.\n\nAntonio es detenido una semana despu\u00e9s. Malversaci\u00f3n y falsedad documental. No opone resistencia. Cuando se lo llevan, mira al museo por \u00faltima vez. No dice nada.\n\nCarlos es detenido al d\u00eda siguiente. Complicidad y obstrucci\u00f3n. No declara. Cuando le preguntan por Antonio, guarda silencio. Tampoco habla de s\u00ed mismo. No pide perd\u00f3n. Sencillamente, no habla.\n\nLa Asociaci\u00f3n Cultural Puerto 04 se disuelve por orden judicial. Sus cuentas se congelan. Lo que queda del fondo com\u00fan se devuelve a los comercios \u2014no todo, pero algo\u2014. Sara misma reparte los cheques, uno por uno, en la plaza del pueblo.\n\nGestión Comercial 309 S.L. entra en concurso de acreedores. El almac\u00e9n del pol\u00edgono se precinta. Los camiones dejan de entrar.\n\nEl museo cierra. Las vitrinas se vac\u00edan. Los cuadros vuelven a sus propietarios originales. El edificio pasa a manos del ayuntamiento.\n\nDon Emilio es el primero en hablar cuando preguntan si alguien sab\u00eda algo. Dice la verdad. Toda. Sin titubear. Rosa sirve caf\u00e9 gratis esa semana. Sandra guarda los extractos en una caja fuerte. Julia toca la Balada n\u00fam. 1 en el piano de la tienda \u2014esta vez no falta ninguna nota\u2014. Roberto borra la IP de sus servidores; dice que por fin puede dormir. La Sra. Chen manda el primer env\u00edo completo a su familia en tres meses. Sin miedo.\n\nH\u00e9ctor y Natalia env\u00edan un correo: \u00abEl c\u00f3digo L-0-0-0-0-N. No hemos parado. La pista sigue.\u00bb\n\nEsa noche, el pueblo entero se re\u00fane en la cafeter\u00eda de Rosa. Sara levanta una taza. \u00abPor el que empez\u00f3 todo esto.\u00bb Todos beben.\n\nTu abuelo est\u00e1 a tu lado. Lleva una camisa que no es la suya \u2014la suya desapareci\u00f3 con \u00e9l\u2014 y el pelo m\u00e1s largo. Pero est\u00e1 ah\u00ed. Real.\n\n\u2014Has hecho m\u00e1s de lo que yo pude \u2014susurra\u2014. Sab\u00eda que no me equivocaba contigo.\n\nLe devuelves el reloj. Se lo pone en la mu\u00f1eca. La correa le queda justa." + envio_clue
			]
		},
		"negociar": {
			"title": "Negociar con los implicados",
			"pages": [
				"Citas a las dos personas detrás de Gestión Comercial 309 S.L. en la ferretería. Llegas con el dossier bajo el brazo. Te esperan, sentados frente a una caja de albaranes.\n\nAntonio sonríe con tristeza: 'Sabía que llegarías aquí.' Carlos mira al suelo.\n\n—Me lo pusiste fácil. La nota en tu carpeta. «C. — 2147 — 309.»\n\nAntonio asiente. Sin fingir sorpresa.\n\n—No fue un error. Fue una invitación. Tu abuelo te envió el 2147 como un acertijo. Yo quería ver si eras capaz de conectar los puntos sin que te los dieran masticados. —Pausa—. Has tardado, pero has llegado.\n\n—No queríamos hacer daño al pueblo —dice Carlos—. Solo... tapar agujeros.\n\nAntonio no corrige a su hermano. Es la primera vez que los ves sinceros.",
				"Propones el acuerdo: devuelven el dinero, cierran la operación. A cambio, no hay denuncia penal.\n\nAntonio acepta sin dudar. 'El museo cerrará', dice en voz baja. 'Pero al menos... el pueblo sabrá la verdad.'\n\nCarlos no dice nada. Te mira. Tocas el reloj en tu bolsillo. No preguntas. Él no responde. El silencio es su confesión.",
				"Esa noche, alguien llama a la puerta del despacho. Abres. Tu abuelo está en el umbral. Lleva la misma ropa del día en que desapareció. Está delgado. Cansado. En su muñeca, no lleva reloj.\n\n—No te culpo —dice antes de que puedas hablar—. Hiciste lo que pudiste con lo que tenías. —Pausa—. Pero hiciste pactos." + envio_clue,
				"— EP\u00cdLOGO: NEGOCIAR —\n\n" + abuelo_endoing + "\n\nEl acuerdo se firma en la ferreter\u00eda, sobre el mostrador donde empez\u00f3 todo. No hay abogados, no hay papeles oficiales, solo un apret\u00f3n de manos que sabe a derrota, aunque nadie lo diga en voz alta.\n\nAntonio devuelve lo que puede. Vende el museo a un particular que lo convertir\u00e1 en hotel rural \u2014las colecciones se subastan, los cuadros viajan a otras paredes, pero el edificio no muere, y hay algo de justicia en eso, que al menos no muera\u2014. Durante la mudanza, alguien encuentra una caja con papeles de 2018. Antonio la mira, duda, y luego la mete en la hoguera con todo lo dem\u00e1s.\n\nCarlos, en cambio, cierra la ferreter\u00eda sin hacer ruido. Un viernes cualquiera baja la persiana y no la vuelve a subir. Nadie sabe ad\u00f3nde fue. Los vecinos pasan por delante durante semanas mirando el candado, y al final alguien pone un cartel de \u00abSe alquila\u00bb que nadie llama. La ferreter\u00eda se queda vac\u00eda tanto tiempo que la gente empieza a llamarla \u00abel solar de Carlos\u00bb, como si el local hubiera muerto con \u00e9l.\n\nCon los dos fuera del pueblo, la Asociaci\u00f3n Cultural Puerto 04 se disuelve en una junta extraordinaria que dura once minutos. Sus papeles se queman en una chimenea del pol\u00edgono; el humo huele a papel mojado y a final. Gestión Comercial 309 S.L. liquida sus activos, y el dinero que queda vuelve a los comercios en sobres que Sara reparte uno por uno, sin mirar a los ojos. No alcanza para tapar el agujero, pero alcanza para que nadie cierre.\n\nDon Emilio guarda silencio, no porque tenga miedo, sino porque respeta el pacto aunque le pese. Esa noche cierra la panader\u00eda y se queda un rato largo con el horno apagado, como esperando que alguien entre a decirle que se equivoca, pero nadie entra. Rosa deja de servir caf\u00e9 gratis, aunque sonr\u00ede m\u00e1s que antes, como si el pacto le hubiera quitado un peso de encima. Sandra no cierra la caja fuerte donde guarda los extractos; \u00abNunca se sabe\u00bb, dice, y tiene raz\u00f3n.\n\nJulia pierde una alumna \u2014la hija del cliente que se fue por hablar demasiado\u2014, pero gana tres nuevas al mes siguiente, como si el pueblo hubiera decidido perdonarla por saber la verdad. La Sra. Chen recibe su primer env\u00edo sin sobresaltos, y cuando la gestor\u00eda le pregunta si quiere cambiar de banco, dice que no. Prefiere no mover nada. Prefiere no saber.\n\nRoberto duerme, aunque a veces se despierta a las tres de la madrugada, que es la hora del reloj, y se queda mirando el router hasta que la luz del dormitorio le parece azul. La IP sigue muerta. \u00c9l no, pero a veces le cuesta distinguirlo.\n\nNadie va a la c\u00e1rcel. Pero todos perdieron algo. Y todos saben que el que m\u00e1s perdi\u00f3 no estaba en la sala cuando se firm\u00f3 el acuerdo: estaba en la puerta de la pasteler\u00eda, mirando desde lejos, con una taza de t\u00e9 que nunca lleg\u00f3 a beberse.\n\nSara te mira desde all\u00ed. No dice nada. Pero su mirada lo dice todo: hiciste lo correcto. O lo menos malo. Que en este pueblo, a veces, es lo mismo.\n\nH\u00e9ctor y Natalia no escriben. No hace falta. El c\u00f3digo L-0-0-0-0-N sigue esperando."
			]
		},
		"encubrir": {
			"title": "Encubrir y proteger el fondo común",
			"pages": [
				"Decides que la verdad no sirve a nadie. El fondo común sostiene empleos, familias. Destruyes las pruebas que conectan a los apoderados de Gestión Comercial 309 con el desvío.\n\nNo es una decisión fácil. Pero hay veces en que el orden no está en la ley, sino en el equilibrio.",
				"Carlos se entera y te busca. Está desconcertado.\n\n—¿Por qué haces esto?\n\n—Porque a veces el orden no está en la ley —respondes—. Sino en el equilibrio.\n\nCarlos te mira largo rato. Luego asiente. No entiende del todo. Pero acepta.",
				"Antonio es más cauto. Te entrega una llave pequeña, de las de una caja de seguridad.\n\n—Si algún día necesitas la verdad, está en la caja 2147. —Pausa—. Pero no la necesitarás.\n\n—La nota. «C. — 2147 — 309.» También la pusiste tú.\n\nAntonio sonríe. Una sonrisa distinta a las que te ha mostrado hasta ahora. Casi cómplice.\n\n—La puse para ti. Quería que la encontraras. Pero no para que ganaras —para que supieras que yo también juego a este juego. —Pausa—. Y que sé reconocer a un buen jugador cuando lo veo.\n\nNo menciona a tu abuelo.\n\n—¿Y él?\n\nAntonio baja la mirada. \"Aparecerá cuando las aguas se calmen. O no. Depende de lo que quieras que la gente recuerde.\"",
				"— EP\u00cdLOGO: ENCUBRIR —\n\nNadie fue castigado.\n\nLa Asociaci\u00f3n Cultural Puerto 04 sigue funcionando como si nada hubiera pasado. Las transferencias llegan cada trimestre, puntuales, como un latido que no quiere parar, y nadie las detiene porque nadie las mira. El museo sigue abierto, sus salas vac\u00edas huelen a madera y a silencio c\u00f3mplice, y Antonio pasea por los pasillos con las manos en los bolsillos, deteni\u00e9ndose a veces frente a un cuadro como si esperara que la pintura le dijera algo. Los empleados dicen que sonr\u00ede, pero es una sonrisa que no llega a ninguna parte, como si ya no supiera para qui\u00e9n mantenerla.\n\nCarlos no cierra la ferreter\u00eda \u2014al menos no la cierra del todo\u2014, pero ha dejado de sonre\u00edr cuando entra un cliente. Atiende en silencio, cobra sin mirar, y cuando baja la persiana por la noche se queda un rato sentado en la trastienda, a oscuras, mirando la pared. Nadie sabe qu\u00e9 mira. \u00c9l tampoco.\n\nGestión Comercial 309 S.L. se cancela sin ruido, sin investigaci\u00f3n, sin que nadie pregunte por qu\u00e9. Los papeles de la liquidaci\u00f3n desaparecen en una carpeta que alguien guarda en un archivador que nadie abrir\u00e1 nunca. El almac\u00e9n del pol\u00edgono se alquila a una empresa de mudanzas, y los nuevos inquilinos pintan las paredes de blanco sin preguntar qu\u00e9 hab\u00eda antes debajo. Nadie les cuenta. Nadie les dice nada.\n\nEl pueblo prospera. O eso parece.\n\nDon Emilio sigue abriendo la panader\u00eda cada ma\u00f1ana, pero la conversaci\u00f3n se ha vuelto m\u00e1s corta. Ya no habla de los n\u00fameros. Ya no dice \u00abLas cuentas guardan memoria\u00bb. Las cuentas callan, y \u00e9l tambi\u00e9n. Rosa pone caf\u00e9, pero ha dejado de comentar las noticias del pueblo, y si alguien menciona aquel invierno baja la mirada y se limpia las manos en el delantal aunque las tenga secas.\n\nSara ya no organiza reuniones. La pasteler\u00eda sigue abierta, pero hay d\u00edas en que no enciende el letrero, y la gente pasa de largo sin mirar. Sandra guard\u00f3 los extractos en una carpeta azul al fondo del caj\u00f3n y no la ha vuelto a abrir. Julia toca la Balada n\u00fam. 1 a puerta cerrada, y ya no la interpreta para nadie. A veces se queda con las manos sobre las teclas, sin moverlas.\n\nRoberto no borr\u00f3 la IP del servidor. \u00abPor si acaso\u00bb, dice, pero los dos sab\u00e9is que no va a servir de nada, que la IP lleva meses muerta y que lo \u00fanico que hace es recordarle que alguien estuvo all\u00ed y que podr\u00eda volver.\n\nLa Sra. Chen recibe una llamada una noche, sin identificarse. \u00abQu\u00e9 bien que todo haya vuelto a la normalidad, se\u00f1ora Chen\u00bb, dice la voz, tranquila, educada, la misma que us\u00f3 el falso inspector. Cuelgan. Ella se queda con el auricular en la mano un buen rato, y cuando lo deja, mira por la ventana hacia el despacho. Las luces est\u00e1n apagadas. Pero eso ya no la tranquiliza.\n\nUna noche, encuentras el reloj de tu abuelo en el caj\u00f3n de tu mesa. No sabes c\u00f3mo lleg\u00f3 all\u00ed. O s\u00ed. Es un mensaje: \u00abNo preguntes.\u00bb\n\nTu abuelo aparece una semana despu\u00e9s, pero no en tu puerta. Sale en las noticias. Buscado por fraude. Antonio ha usado su nombre para cubrirse, y la historia que se cuenta ya no es la tuya, es la suya, y no puedes cambiarla sin manchar el tuyo con la misma tinta.\n\n" + abuelo_endoing + "\n\nEst\u00e1 libre. Pero manchado. Y lo peor no es que no puedas limpiarlo, sino que una parte de ti, peque\u00f1a y callada, sabe que podr\u00edas haberlo evitado.\n\nEl reloj sigue en el caj\u00f3n. No sabes si devolv\u00e9rselo o guardarlo para siempre, y cada vez que abres ese caj\u00f3n ves su correa vac\u00eda y piensas que hay silencios que pesan m\u00e1s que cualquier confesi\u00f3n.\n\nH\u00e9ctor y Natalia no escriben. Pero el c\u00f3digo L-0-0-0-0-N sigue guardado en un papel, esperando." + envio_clue
			]
		}
	}

func _show_intro() -> void:
	_showing_intro = true
	continue_btn.visible = true
	continue_lbl.text = "Continuar →"
	title_label.text = "EL MOMENTO"
	text_label.text = "Cierro la carpeta. Apago la lámpara. El pueblo está en silencio, pero en el silencio hay una corriente que no sé si es esperanza o miedo.\n\nTodos me esperan en el local de Sara. Caminar hasta allí es el recorrido más largo que he hecho en doce semanas.\n\n—\n\nMi abuelo me enseñó que las cuentas guardan memoria. Que todo suma. Incluso lo que parece no tener sentido. Ahora todas las piezas están sobre la mesa. Y lo que haga con ellas... eso depende de mí."

func _show_redemption() -> void:
	_awaiting_redemption = true
	continue_btn.visible = false
	_clear_redemption_buttons()
	var gs = get_node_or_null("/root/GameState")
	var peligro_alto = gs and gs.player_peligro >= 7
	
	if peligro_alto:
		text_label.text = "Recuerdas la carta del abuelo. «Cada vez que abriste una carpeta, elegiste. Cada vez que callaste... también.»\n\nLas palabras te pesan más de lo que deberían. Tuviste oportunidades. Gente que te habló claro. Y en cada cruce, tomaste un desvío. No por malicia. Por cansancio. Por miedo. Porque era más fácil.\n\nÉl nunca se desvió. Ni siquiera cuando estuvo solo.\n\nAhora estás aquí, con todas las piezas. Y todavía puedes elegir. Pero el margen es más estrecho."
	else:
		text_label.text = "Recuerdas la carta que encontraste aquella noche en la oficina, después de la huerta. Las palabras del abuelo vuelven a ti como si las estuvieras leyendo ahora mismo.\n\n«Cada vez que abriste una carpeta, elegiste. Cada vez que hiciste una pregunta, elegiste. Y cada vez que callaste... también.»\n\nTiene razón. Podría haber mirado más. Podría haber preguntado más. Pero no lo hice. Unas veces por confianza. Otras por miedo. Otras porque era más fácil.\n\nÉl no cerró los ojos. Yo sí. Pero ahora estoy aquí, con todas las piezas. Y sé lo que tengo que hacer."
	
	var options = ["Guardar la carta. Y hacer lo que él habría hecho.", "Guardar la carta. Y seguir el camino que he elegido."]
	if peligro_alto:
		options[0] = "Guardar la carta. Y hacer lo que él habría hecho, aunque sea tarde."
	for i in range(options.size()):
		var btn = TextureButton.new()
		btn.custom_minimum_size = Vector2(320, 48)
		var lbl = Label.new()
		lbl.text = options[i]
		lbl.horizontal_alignment = 1
		lbl.vertical_alignment = 1
		lbl.autowrap_mode = 1
		lbl.add_theme_font_size_override("font_size", 14)
		btn.add_child(lbl)
		choices_container.add_child(btn)
		_redemption_buttons.append(btn)
		btn.pressed.connect(_on_redemption.bind(i == 0))
	choices_container.visible = true

func _clear_redemption_buttons() -> void:
	for btn in _redemption_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	_redemption_buttons.clear()

func _on_redemption(redeemed: bool) -> void:
	_awaiting_redemption = false
	_clear_redemption_buttons()
	choices_container.visible = false
	if redeemed:
		var gs = get_node_or_null("/root/GameState")
		var _original_peligro = gs.player_peligro if gs else 0
		if gs:
			if _original_peligro >= 7:
				if _original_peligro >= 9:
					gs.player_peligro = 6
				else:
					gs.player_peligro = 4
			else:
				gs.player_peligro = 2
		# Actualizar barra de peligro visualmente
		var fr = get_node_or_null("/root/Main/FreeRoamUI")
		if not fr:
			fr = get_node_or_null("/root/Oficina/FreeRoamUI")
		if fr and fr.has_method("_update_peligro"):
			fr._update_peligro()
		_setup_branches()
		_after_redemption_continue = true
		title_label.text = "CONFRONTACIÓN — SEMANA 12"
		if _original_peligro >= 7:
			text_label.text = "Guardas la carta en el bolsillo. Llegas tarde a muchas cosas. Pero no a esta. El camino será más difícil, pero al menos lo recorres con los ojos abiertos."
		else:
			text_label.text = "Guardas la carta en el bolsillo. Cierras los ojos un momento. Cuando los abres, sabes lo que tienes que hacer."
		continue_btn.visible = true
		continue_lbl.text = "Continuar →"
		return
	title_label.text = "CONFRONTACIÓN — SEMANA 12"
	text_label.text = "Tienes el dossier completo. Los apoderados de Gestión Comercial 309 S.L. están sobre la mesa. Eliges cómo proceder:"
	_show_branch_choices()

func _show_branch_choices() -> void:
	choices_container.visible = true
	continue_btn.visible = false
	var options = ["Exponer ante el comité", "Negociar con los implicados", "Encubrir el caso"]
	var keys = ["exponer", "negociar", "encubrir"]
	for i in range(options.size()):
		var btn = TextureButton.new()
		btn.custom_minimum_size = Vector2(260, 48)
		var lbl = Label.new()
		lbl.text = options[i]
		lbl.horizontal_alignment = 1
		lbl.vertical_alignment = 1
		lbl.add_theme_font_size_override("font_size", 15)
		btn.add_child(lbl)
		choices_container.add_child(btn)
		btn.pressed.connect(_on_branch_chosen.bind(keys[i]))

func _on_branch_chosen(branch: String) -> void:
	_branch = branch
	_phase = 0
	for child in choices_container.get_children():
		child.queue_free()
	choices_container.visible = false
	continue_btn.visible = true
	_show_branch_page(0)

func _show_branch_page(index: int) -> void:
	var pages = _branches[_branch]["pages"]
	if index >= pages.size():
		_show_creditos()
		return
	title_label.text = _branches[_branch]["title"]
	var text = pages[index]
	var gs = get_node_or_null("/root/GameState")
	if gs and gs.has_method("get_npc_relation"):
		var carlos_rel = gs.get_npc_relation("carlos")
		var antonio_rel = gs.get_npc_relation("antonio")
		var has_reloj = gs.has_evidence("reloj_tierra_poligono")
		if index == 0:
			if carlos_rel <= -3:
				text += "\n\nCarlos evita tu mirada, visiblemente tenso."
			elif carlos_rel >= 3:
				text += "\n\nCarlos asiente, casi con alivio."
			if antonio_rel <= -3:
				text += "\nAntonio se mantiene en silencio, a la defensiva."
			elif antonio_rel >= 3:
				text += "\nAntonio baja la cabeza, resignado."
		if _branch == "exponer" and index == 1:
			if carlos_rel >= 3 and has_reloj:
				text += "\n\nCarlos baja la mirada. La voz se le quiebra.\n\n—Lo siento. Necesitaba que llegaras hasta aquí. Pero Antonio es mi hermano.\n\nSu voz se apaga. No busca excusas."
			elif carlos_rel <= -3:
				text += "\n\nCarlos no aparta la mirada. Su cara es de piedra.\n\n—El reloj lo dejé en la puerta de la pastelería. Sabía que Sara te lo daría. —Pausa—. Quería que te fueras.\n\n—¿Y la sangre?\n\nCarlos se queda en silencio. Luego suelta, como si confesar no le costara nada:\n\n—Tu abuelo llevaba el reloj encima cuando se fue. La nota ya estaba dentro. Iba a dejarlo en alg\u00fan sitio para que lo encontraras \u2014no s\u00e9 d\u00f3nde, no me lo dijo\u2014. Pero el tipo de la tinta dio con \u00e9l en el motel antes de que pudiera hacerlo. Registr\u00f3 la habitaci\u00f3n. Encontr\u00f3 el reloj. \u2014Pausa\u2014. Me lo dio para que te asustara.\n\n—¿Y t\u00fa lo hiciste?\n\n—S\u00ed. —Te mira—. Y funcion\u00f3.\n\n—¿Qui\u00e9n entraba en la oficina?\n\nCarlos se encoge de hombros, sin inmutarse.\n\n—El encargado de la gestoría. Tenía llaves. Las usaba para entrar cuando quería. «Mantener el orden», decía. —Pausa—. Yo no le pregunté qué orden."
			elif has_reloj:
				text += "\n\n—El reloj estaba a las 3:47. —Tu voz sale firme—. La sangre en la correa... Roberto la confirmó. Y el acceso a Puerto 04 esa noche fue a las 3:47.\n\nCarlos se queda inmóvil. Luego asiente despacio. Una sola vez.\n\n—Sabía que lo averiguarías. —Su voz es casi inaudible—. Por eso lo puse ahí.\n\n—¿Para qué?\n\n—Para que no pararas. —Te mira—. Sin miedo, no investigas. Sin miedo, no llegas hasta aquí. Y necesitaba que llegaras."
		if _branch == "negociar" and index == 1:
			if has_reloj:
				text += "\n\nCarlos se adelanta antes de que termines.\n\n—El reloj... sé que lo sabes. Devuelvo todo lo que está a mi nombre. Cada céntimo. Pero lo de Antonio... eso queda entre nosotros."
			elif carlos_rel >= 3:
				text += "\n\nCarlos asiente. —Has hecho lo correcto."
		if _branch == "encubrir" and index == 1:
			if carlos_rel >= 3:
				text += "\n\nCarlos asiente. Pero hay algo en sus ojos que no es alivio. Se va sin decir palabra."
			elif carlos_rel <= -3:
				text += "\n\n—Buena decisión —dice Carlos."
	text_label.text = text
	_phase = index
	continue_lbl.text = "Finalizar →" if index == pages.size() - 1 else "Continuar →"

func _show_creditos() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs:
		_in_creditos = true
		gs._minigame_chain = "res://scenes/Narrative/Creditos.tscn"
	_complete()

func _on_continue_pressed() -> void:
	if _no_evidence:
		_complete()
		return
	if _in_creditos:
		return
	if _showing_intro:
		_showing_intro = false
		var gs = get_node_or_null("/root/GameState")
		var peligro = gs.player_peligro if gs else 0
		if peligro >= 4 and peligro <= 10:
			title_label.text = "CONFRONTACIÓN — SEMANA 12"
			text_label.text = "Tienes el dossier completo. Pero antes de decidir..."
			_show_redemption()
		else:
			title_label.text = "CONFRONTACIÓN — SEMANA 12"
			text_label.text = "Tienes el dossier completo. Los apoderados de Gestión Comercial 309 S.L. están sobre la mesa. Eliges cómo proceder:"
			_show_branch_choices()
		return
	if _awaiting_redemption:
		return
	if _after_redemption_continue:
		_after_redemption_continue = false
		_show_branch_choices()
		return
	_phase += 1
	_show_branch_page(_phase)

func _complete() -> void:
	var gs = get_node_or_null("/root/GameState")
	var tm = get_node_or_null("/root/TimeManager")
	if gs and tm:
		var week = tm.week_number()
		gs.investigation_flags["week_" + str(week)] = true
		if _branch != "":
			gs.narrative_flags["branch_" + _branch] = true
			if _branch == "exponer":
				gs.abuelo_rescatado = true
			elif _branch == "encubrir":
				gs.abuelo_chivo = true
		if gs.has_method("_save_global"):
			gs._save_global()
	emit_signal("minijuego_completado")
