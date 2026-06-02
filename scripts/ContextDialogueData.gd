extends Node

static func get_dialogue(npc_id: String, current_week: int) -> String:
	var data = _build_data()
	if data.has(npc_id) and data[npc_id].has(current_week):
		return data[npc_id][current_week]
	return ""

static func _build_data() -> Dictionary:
	return {
		"don_emilio": {
			2: "\u00bfSigues con el 2147? Ese n\u00famero aparece mucho \u00faltimamente.",
			3: "Rosa encontr\u00f3 algo raro en sus papeles. N\u00fameros repetidos.",
			4: "Sara est\u00e1 mirando las cuentas de varios comercios.",
			5: "He o\u00eddo que apareci\u00f3 un reloj que era de tu abuelo.",
			6: "Varios negocios tienen las mismas cantidades sin registrar.",
			7: "Roberto dice que le entraron en el sistema desde fuera.",
			8: "Julia encontr\u00f3 una nota escrita por tu abuelo.",
			9: "Hay una asociaci\u00f3n cultural registrada en el pol\u00edgono.",
			10: "La Sra. Chen tuvo visitas de un inspector antes de que todo empezara.",
			11: "Alguien entr\u00f3 en la oficina de tu abuelo anoche.",
			12: "El pueblo est\u00e1 atento. Haz lo que tengas que hacer."
		},
		"antonio": {},
		"rosa": {
			4: "Los mismos n\u00fameros que vi en mi factura aparecen en otros sitios.",
			5: "Apareci\u00f3 un reloj. Eso no estaba ah\u00ed antes.",
			6: "Todos tenemos las mismas cantidades. Trimestre tras trimestre.",
			7: "Roberto vino a tomar caf\u00e9. Habl\u00f3 de conexiones externas en su sistema.",
			8: "Julia encontr\u00f3 un papel de tu abuelo escondido entre las partituras.",
			9: "Hay una asociaci\u00f3n cultural que recibe pagos peri\u00f3dicos.",
			10: "La Sra. Chen recibi\u00f3 la visita de un inspector de Hacienda.",
			11: "Anoche alguien forz\u00f3 la entrada en la gestor\u00eda.",
			12: "Cuando termine todo, el caf\u00e9 sigue servido."
		},
		"sara": {
			5: "Las transferencias de 300\u20ac aparecen en todos los comercios.",
			6: "Sandra confirm\u00f3 el mismo patr\u00f3n en su gimnasio.",
			7: "Roberto detect\u00f3 accesos remotos en su servidor.",
			8: "Julia encontr\u00f3 una nota de tu abuelo con n\u00fameros y referencias.",
			9: "Hay una asociaci\u00f3n cultural que recibe ingresos sin actividad.",
			10: "Un falso inspector de Hacienda estuvo en el pueblo meses atr\u00e1s.",
			11: "Anoche entraron en la oficina y se llevaron el libro de 2019.",
			12: "El pueblo est\u00e1 preparado. Cuando quieras."
		},
		"carlos": {},
		"sandra": {
			7: "He cotejado los extractos. El patr\u00f3n es el mismo en todos.",
			8: "Julia encontr\u00f3 una nota manuscrita de tu abuelo.",
			9: "Hay una asociaci\u00f3n cultural en el pol\u00edgono con movimientos extra\u00f1os.",
			10: "Un inspector de Hacienda estuvo haciendo preguntas meses atr\u00e1s.",
			11: "He o\u00eddo que anoche robaron documentaci\u00f3n de la gestor\u00eda.",
			12: "Los originales est\u00e1n guardados fuera, por si hacen falta."
		},
		"roberto": {
			8: "La IP externa sigue activa. No la he tocado.",
			9: "Los accesos remotos provienen del pol\u00edgono industrial.",
			10: "El falso inspector usaba los mismos servidores que el pol\u00edgono.",
			11: "Anoche alguien accedi\u00f3 al servidor de la gestor\u00eda desde fuera.",
			12: "Tengo copias de seguridad externas. No se van a perder."
		},
		"julia": {
			9: "La Balada n\u00fam. 1 tiene un motivo que se repite en espejo.",
			10: "Tu abuelo no mencionaba a ese inspector cuando ven\u00eda.",
			11: "Anoche so\u00f1\u00e9 con tu abuelo. Parec\u00eda en paz.",
			12: "La m\u00fasica ense\u00f1a que todo llega en su momento."
		},
		"laura": {
			10: "Los pagos de la asociaci\u00f3n se cortaron al desaparecer tu abuelo.",
			11: "He o\u00eddo que anoche hubo movimiento en la gestor\u00eda.",
			12: "El restaurante est\u00e1 abierto cuando termines."
		},
		"sra_chen": {
			11: "Anoche vi a alguien salir del despacho de tu abuelo con un bulto.",
			12: "Treinta a\u00f1os en este pueblo. Esto es lo m\u00e1s grave que he visto."
		},
		"hector_laura": {
			12: "El c\u00f3digo L-0-0-0-0-N apunta a una cuenta fuera del pa\u00eds."
		}
	}
