extends Node

const DailyEventData = preload("res://scripts/DailyEventData.gd")

static var _titles: Dictionary = {
	1: {
		0: "Bienvenido de nuevo",
		1: "El café del abuelo",
		2: "La salud de Mercedes",
		3: "La caja del almacén",
		4: "Viernes de bollería",
		5: "Confidencias de Don Emilio",
		6: "Investigar la panadería"
	},
	2: {
		0: "Algo se cuece",
		1: "Dos llamadas",
		2: "Una historia que contar",
		3: "La pastelera curiosa",
		4: "El consejo de Don Emilio",
		5: "Luces en la galería",
		6: "Indagar en el museo"
	},
	3: {
		0: "Recomendación de Don Emilio",
		1: "En confianza",
		2: "La propina misteriosa",
		3: "Facturas en la trastienda",
		4: "El pueblo despierta",
		5: "Confidencias de Rosa",
		6: "Investigar la cafetería"
	},
	4: {
		0: "La pastelera necesita ayuda",
		1: "Algo en camino",
		2: "Facturas tras el horno",
		3: "Los lotes de Roberto",
		4: "Tarta de chocolate",
		5: "Sara se organiza",
		6: "Rastrear la pastelería"
	},
	5: {
		0: "Carlos se presenta",
		1: "El albarán 2147",
		2: "La libreta de Puerto 04",
		3: "Cena entre dos",
		4: "El valor de preguntar",
		5: "Confidencias de Carlos",
		6: "Investigar la ferretería"
	},
	6: {
		0: "Señales en la cuenta",
		1: "Alguien que merece más",
		2: "Un gesto generoso",
		3: "El fondo común",
		4: "Todos se organizan",
		5: "Confidencias de Sandra",
		6: "Investigar el gimnasio"
	},
	7: {
		0: "El método de Roberto",
		1: "La IP externa",
		2: "Antonio en el almacén",
		3: "El turno de noche",
		4: "El rastro en el sistema",
		5: "La oficina de Roberto",
		6: "Investigar la granja"
	},
	8: {
		0: "Partituras importadas",
		1: "La llamada en la tienda",
		2: "La llamada que importa",
		3: "El taller de música",
		4: "Diez años de música",
		5: "Confidencias de Julia",
		6: "Investigar la tienda de música"
	},
	9: {
		0: "Impuestos japoneses",
		1: "La asociación Puerto 04",
		2: "Cajas sin pedido",
		3: "Antonio pregunta por Chen",
		4: "Pertenecer al pueblo",
		5: "Confidencias de Laura",
		6: "Investigar el restaurante"
	},
	10: {
		0: "Mercancía no pedida",
		1: "Gestión Comercial 309",
		2: "Un paquete inesperado",
		3: "Etiquetas EXPORT",
		4: "El número de la suerte",
		5: "El bazar de la Sra. Chen",
		6: "Investigar el bazar"
	},
	11: {
		0: "Paquetes redirigidos",
		1: "Huellas en la ferretería",
		2: "Rastreando la IP",
		3: "Puerto 04",
		4: "El dossier final",
		5: "Confidencias de Héctor y Natalia",
		6: "Investigar la huerta"
	},
	12: {
		0: "Un paso adelante",
		1: "Todos te apoyan",
		2: "La reunión en la cafetería",
		3: "Todo está a punto",
		4: "El día antes",
		5: "El día de la verdad",
		6: "Epílogo"
	}
}

static var _npc_display: Dictionary = {
	"don_emilio": "Don Emilio",
	"antonio": "Antonio",
	"rosa": "Rosa",
	"sara": "Sara",
	"carlos": "Carlos",
	"sandra": "Sandra",
	"roberto": "Roberto",
	"julia": "Julia",
	"laura": "Laura",
	"sra_chen": "Sra. Chen",
	"hector_laura": "Héctor y Natalia"
}

static var _day_names: Array = ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"]

static func get_title(week: int, day: int) -> String:
	return _titles.get(week, {}).get(day, "")

static func get_day_name(day: int) -> String:
	return _day_names[day] if day >= 0 and day < _day_names.size() else ""

static func get_npc_display_name(npc_id: String) -> String:
	return _npc_display.get(npc_id, npc_id.capitalize())

static func get_mission_state(gs: Node, week: int, day: int) -> String:
	if not gs:
		return "hidden"
	var tm = gs.get_node_or_null("/root/TimeManager")
	if not tm or not tm.has_method("week_number"):
		return "hidden"
	var current_week = tm.week_number()
	var current_day = tm.day_of_week()
	if week > current_week or (week == current_week and day > current_day):
		return "hidden"
	if day >= 0 and day <= 4:
		var key = "W%s_D%s" % [week, day]
		return "completed" if gs.daily_events_fired.get(key, false) else "pending"
	elif day == 5:
		var key = "week_%s" % week
		return "completed" if gs.narrative_flags.get(key, false) else "pending"
	elif day == 6:
		var key = "week_%s" % week
		if not gs.narrative_flags.get(key, false):
			return "hidden"
		return "completed" if gs.investigation_flags.get(key, false) else "pending"
	return "pending"

static func get_daily_hint(gs: Node) -> String:
	if not gs:
		return ""
	var tm = gs.get_node_or_null("/root/TimeManager")
	if not tm or not tm.has_method("day_of_week"):
		return ""
	var week = tm.week_number()
	var day = tm.day_of_week()
	var day_name = get_day_name(day)
	var title = get_title(week, day)
	var prefix = title
	var pipeline_done = gs.is_pipeline_done_today() if gs.has_method("is_pipeline_done_today") else false
	if day >= 0 and day <= 4:
		var key = "W%s_D%s" % [week, day]
		var ev_fired = gs.daily_events_fired.get(key, false)
		var has_ev = DailyEventData.has_event(week, day)
		if has_ev and not ev_fired:
			var phys = gs.has_physical_event_pending() if gs.has_method("has_physical_event_pending") else false
			var phone = gs.has_daily_event_pending() if gs.has_method("has_daily_event_pending") else false
			if not phys and not phone:
				return prefix + " - Contabilidad (1/3)"
			if phys:
				var ev = DailyEventData.get_event(week, day)
				var npc_id = ev.get("npc_id", "")
				return prefix + " - " + get_npc_display_name(npc_id) + " (2/3)"
			if phone:
				return prefix + " - Teléfono (2/3)"
		if pipeline_done:
			return prefix + " - Dormir (3/3)"
		return prefix + " - Contabilidad (1/3)"
	if day == 5 and not gs.narrative_flags.get("week_%s" % week, false):
		var npc_id = DailyEventData.get_npc_for_week(week)
		return "🎭 Sábado: " + get_npc_display_name(npc_id) + " (1/2)"
	if day == 5:
		return prefix + " - Dormir (2/2)"
	if day == 6 and gs.narrative_flags.get("week_%s" % week, false) and not gs.investigation_flags.get("week_%s" % week, false):
		return "🔍 Investigación pendiente (1/2)"
	if day == 6:
		return prefix + " - Dormir (2/2)"
	return prefix + " - Dormir (3/3)"
